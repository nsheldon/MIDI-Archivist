import Foundation

/// Rules that choose which files to show. Rules that aren't set match every file.
public struct FileFilter: Sendable, Equatable {
    public enum Standard: String, Sendable, CaseIterable {
        case gm = "GM", gm2 = "GM2", gs = "GS", xg = "XG", unknown = "Unknown"
    }

    public enum Presence: Sendable, CaseIterable {
        case any, required, excluded

        func allows(_ isPresent: Bool) -> Bool {
            switch self {
            case .any: true
            case .required: isPresent
            case .excluded: !isPresent
            }
        }
    }

    public struct Bounds<Value: Comparable & Sendable>: Sendable, Equatable {
        public var minimum: Value?
        public var maximum: Value?

        /// Whether everything from `low` to `high` is inside the bounds.
        func contains(_ low: Value, _ high: Value) -> Bool {
            minimum.map { low >= $0 } ?? true && maximum.map { high <= $0 } ?? true
        }

        /// Whether any of `low` to `high` is inside the bounds.
        func overlaps(_ low: Value, _ high: Value) -> Bool {
            minimum.map { high >= $0 } ?? true && maximum.map { low <= $0 } ?? true
        }

        var isSet: Bool { minimum != nil || maximum != nil }
    }

    /// A file needs one of these.
    public var standards: Set<Standard> = [] {
        didSet {
            if !standards.contains(.gs) { soundCanvases = [] }
            if !standards.contains(.xg) { xgLevels = [] }
        }
    }
    public var assumedStandard = Presence.any
    public var warnings = Presence.any
    public var karaoke = Presence.any

    /// The oldest Sound Canvas that has every sound a GS file uses. Choosing one also chooses GS.
    public var soundCanvases: Set<SoundCanvas> = [] {
        didSet { if !soundCanvases.isEmpty { standards.insert(.gs) } }
    }
    /// The lowest XG level that has every sound an XG file uses. Choosing one also chooses XG.
    public var xgLevels: Set<Int> = [] {
        didSet { if !xgLevels.isEmpty { standards.insert(.xg) } }
    }

    /// In seconds.
    public var duration = Bounds<Double>()
    public var formats: Set<Int> = []
    public var trackCount = Bounds<Int>()
    /// All of a file's notes must be in this range.
    public var pitch = Bounds<Int>()
    /// All of a file's velocities must be in this range.
    public var velocity = Bounds<Int>()
    public var peakPolyphony = Bounds<Int>()
    /// A file needs one of these, anywhere in the song.
    public var keys: Set<String> = []
    /// Nil allows both kinds of timing.
    public var usesSMPTETiming: Bool?
    public var timeSignature: Meter?
    /// In BPM. A file matches if any of its tempos are in this range.
    public var tempo = Bounds<Double>()
    /// A file needs all of these.
    public var controllers: Set<Int> = []
    public var aftertouch = Presence.any
    public var polyAftertouch = Presence.any
    /// Upper and lower case match each other.
    public var text = ""
    /// Bytes that appear in a row in one SysEx message, which starts with F0 and ends with F7.
    public var sysEx: [UInt8] = []

    public struct Meter: Sendable, Equatable {
        public var numerator: Int
        public var denominator: Int
    }

    public init() {}

    public var isActive: Bool { self != FileFilter() }

    /// Whether any rule is set besides the ones in the sidebar: standards, assumed standard, warnings, karaoke and text.
    public var hasAdvancedRules: Bool {
        var basic = FileFilter()
        basic.standards = standards
        basic.assumedStandard = assumedStandard
        basic.warnings = warnings
        basic.karaoke = karaoke
        basic.text = text
        return self != basic
    }

    // MARK: Matching

    /// The text rule looks in the file name too.
    public func matches(_ analysis: FileAnalysis, fileName: String = "") -> Bool {
        matchesSounds(analysis.sounds)
            && warnings.allows(!analysis.warnings.isEmpty)
            && karaoke.allows(analysis.karaoke != nil)
            && matchesFile(analysis)
            && matchesTiming(analysis.details)
            && matchesEvents(analysis.statistics)
            && matchesSysEx(analysis.details)
            && matchesText(analysis, fileName)
    }

    private func matchesSounds(_ sounds: SoundAnalysis) -> Bool {
        let standard = sounds.standard.flatMap { Standard(rawValue: $0.rawValue) } ?? .unknown
        if !standards.isEmpty && !standards.contains(standard) { return false }
        switch sounds.requirement?.module {
        case .soundCanvas(let module) where !soundCanvases.isEmpty && !soundCanvases.contains(module): return false
        case .xg(let module) where !xgLevels.isEmpty && !xgLevels.contains(module.level): return false
        default: return assumedStandard.allows(sounds.basis.isAssumed)
        }
    }

    private func matchesFile(_ analysis: FileAnalysis) -> Bool {
        let isSMPTE = if case .smpte = analysis.timing { true } else { false }
        let tracks = analysis.details.tracks.count
        return duration.contains(analysis.duration, analysis.duration)
            && (formats.isEmpty || formats.contains(analysis.format))
            && trackCount.contains(tracks, tracks)
            && (usesSMPTETiming ?? isSMPTE) == isSMPTE
    }

    private func matchesTiming(_ details: SongDetails) -> Bool {
        if let timeSignature, !details.timeSignatures.contains(where: {
            $0.value.numerator == timeSignature.numerator && $0.value.denominator == timeSignature.denominator
        }) { return false }
        if !keys.isEmpty && !details.keySignatures.contains(where: { keys.contains($0.value.name) }) { return false }
        guard tempo.isSet else { return true }
        // Compare the tempos that the app shows, which have two decimal places.
        let tempos = details.tempos.filter { $0.value > 0 }.map { (6_000_000_000 / Double($0.value)).rounded() / 100 }
        return tempo.overlaps(tempos.min() ?? 120, tempos.max() ?? 120)
    }

    private func matchesEvents(_ statistics: EventStatistics) -> Bool {
        func contains(_ bounds: Bounds<Int>, _ spread: KeyPath<EventStatistics.Channel, EventStatistics.Spread>) -> Bool {
            guard bounds.isSet else { return true }
            let spreads = statistics.channels.map { $0[keyPath: spread] }.filter { $0.count > 0 }
            guard let low = spreads.map(\.minimum).min(), let high = spreads.map(\.maximum).max() else { return false }
            return bounds.contains(low, high)
        }
        return contains(pitch, \.pitch) && contains(velocity, \.velocity)
            && peakPolyphony.contains(statistics.peakPolyphony, statistics.peakPolyphony)
            && controllers.allSatisfy { number in statistics.channels.contains { $0.controllers[number] != nil } }
            && aftertouch.allows(statistics.totals.aftertouch > 0)
            && polyAftertouch.allows(statistics.totals.polyAftertouch > 0)
    }

    private func matchesSysEx(_ details: SongDetails) -> Bool {
        guard let first = sysEx.first else { return true }
        return details.sysEx.contains { event in
            let message = [0xF0] + event.value + [0xF7]
            return message.indices.dropLast(sysEx.count - 1).contains {
                message[$0] == first && message[$0...].starts(with: sysEx)
            }
        }
    }

    private func matchesText(_ analysis: FileAnalysis, _ fileName: String) -> Bool {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        func isFound(in string: String?) -> Bool { string?.range(of: text, options: .caseInsensitive) != nil }
        let details = analysis.details
        // Without a dot, leave out the extension, or "mid" would find every file.
        let name = text.contains(".") ? fileName : (fileName as NSString).deletingPathExtension
        return text.isEmpty
            || isFound(in: name)
            || isFound(in: details.copyright)
            || details.tracks.contains { track in
                isFound(in: track.name) || (track.instruments + track.programNames + track.devices).contains(where: isFound)
            }
            || details.texts.contains { isFound(in: $0.value.text) }
            // Words can be split between events, so search the assembled lyrics too.
            || details.lyrics.contains { isFound(in: $0.value) }
            || isFound(in: analysis.lyrics?.text)
            || Set(analysis.sounds.programs.compactMap(\.name?.text)).contains(where: isFound)
    }

    // MARK: Reading typed values

    /// Reads a note number (0-127) or a name such as C4, D#3 or Bb2. Middle C is C4.
    public static func note(_ text: String) -> Int? {
        if let number = Int(text) { return 0...127 ~= number ? number : nil }
        guard let match = text.wholeMatch(of: /([A-Ga-g])([#b]?)(-?[0-9]{1,2})/), let octave = Int(match.3) else { return nil }
        let steps = ["C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11]
        let accidental = match.2 == "#" ? 1 : match.2 == "b" ? -1 : 0
        let number = (octave + 1) * 12 + steps[match.1.uppercased()]! + accidental
        return 0...127 ~= number ? number : nil
    }

    /// Reads seconds, M:SS or H:MM:SS.
    public static func duration(_ text: String) -> Double? {
        let parts = text.split(separator: ":", omittingEmptySubsequences: false)
        guard parts.count <= 3, let seconds = number(String(parts.last!)) else { return nil }
        var total = 0.0
        for part in parts.dropLast() {
            guard let value = Int(part), 0...999_999 ~= value else { return nil }
            total = (total + Double(value)) * 60
        }
        return total + seconds
    }

    /// Reads a number that isn't negative.
    public static func number(_ text: String) -> Double? {
        text.wholeMatch(of: /[0-9]+(\.[0-9]*)?|\.[0-9]+/) == nil ? nil : Double(text)
    }

    /// Reads a time signature such as 6/8.
    public static func meter(_ text: String) -> Meter? {
        let parts = text.split(separator: "/", omittingEmptySubsequences: false)
            .map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count == 2, let numerator = parts[0], let denominator = parts[1], 1...255 ~= numerator,
              [1, 2, 4, 8, 16, 32, 64, 128].contains(denominator) else { return nil }
        return Meter(numerator: numerator, denominator: denominator)
    }

    /// Reads controller numbers (0-127) separated by commas or spaces.
    public static func controllers(_ text: String) -> Set<Int>? {
        let numbers = text.split { $0 == "," || $0.isWhitespace }.map { Int($0) }
        guard !numbers.isEmpty, numbers.allSatisfy({ $0.map { 0...127 ~= $0 } ?? false }) else { return nil }
        return Set(numbers.compactMap(\.self))
    }

    /// Reads hexadecimal bytes, with or without spaces between them.
    public static func bytes(_ text: String) -> [UInt8]? {
        let digits = text.filter { !$0.isWhitespace }.map { $0.isASCII ? $0.hexDigitValue : nil }
        guard !digits.isEmpty, digits.count.isMultiple(of: 2), !digits.contains(nil) else { return nil }
        return stride(from: 0, to: digits.count, by: 2).map { UInt8(digits[$0]! * 16 + digits[$0 + 1]!) }
    }
}

extension KeySignature {
    /// The names of every key, from most flats to most sharps.
    public static func names(isMinor: Bool) -> [String] {
        (-7...7).map { KeySignature(sharps: $0, isMinor: isMinor)!.name }
    }
}
