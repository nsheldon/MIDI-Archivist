import Foundation

/// Rules that choose which songs to show. Rules that aren't set match every file.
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

    /// When something happened.
    public enum Age: Sendable, Hashable {
        case any, never
        case withinDays(Int)
        /// Never counts too.
        case notWithinDays(Int)

        func allows(_ date: Date?, now: Date) -> Bool {
            func isWithin(_ days: Int) -> Bool { date.map { $0 >= now.addingTimeInterval(Double(-days) * 86_400) } ?? false }
            return switch self {
            case .any: true
            case .never: date == nil
            case .withinDays(let days): isWithin(days)
            case .notWithinDays(let days): !isWithin(days)
            }
        }
    }

    public struct Bounds<Value: Comparable & Hashable & Sendable>: Sendable, Hashable {
        public var minimum: Value?
        public var maximum: Value?

        public init(minimum: Value? = nil, maximum: Value? = nil) { (self.minimum, self.maximum) = (minimum, maximum) }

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
    public var needsReview = Presence.any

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
    /// Found in file names, in texts from the file, and in details and notes. Upper and lower case match each other.
    public var text = ""
    /// Bytes that appear in a row in one SysEx message, which starts with F0 and ends with F7.
    public var sysEx: [UInt8] = []

    /// A song must match all of these.
    public var details: [DetailRule] = []
    /// A song matches if any year in its text is in this range.
    public var years = Bounds<Int>()
    /// 0 means that there is no rating.
    public var rating = Bounds<Int>()
    public var dateAdded = Age.any
    public var lastPlayed = Age.any
    /// When the original file was created and last modified. One exact copy of it has to match both.
    public var created = Bounds<PartialDate>()
    public var modified = Bounds<PartialDate>()
    public enum Duplicates: Sendable, CaseIterable {
        /// The same file was found in more than one place.
        case exactCopies
        case probablySame, related, derivative
        case none
    }
    /// A song matches if it has one of these. Matches that the user dismissed don't count.
    public var duplicates: Set<Duplicates> = []

    public struct Meter: Sendable, Equatable {
        public var numerator: Int
        public var denominator: Int
    }

    public init() {}

    public var isActive: Bool { self != FileFilter() }

    /// Whether any rule is set besides the ones in the sidebar: standards, assumed standard, warnings, karaoke,
    /// the review mark and text.
    public var hasAdvancedRules: Bool {
        var basic = FileFilter()
        basic.standards = standards
        basic.assumedStandard = assumedStandard
        basic.warnings = warnings
        basic.karaoke = karaoke
        basic.needsReview = needsReview
        basic.text = text
        return self != basic
    }

    // MARK: Matching

    public func matches(_ song: Song, now: Date = .now) -> Bool {
        matchesFacts(song.facts)
            && needsReview.allows(song.details.needsReview)
            && rating.contains(song.details.rating, song.details.rating)
            && dateAdded.allows(song.dateAdded, now: now)
            && lastPlayed.allows(song.lastPlayed, now: now)
            && matchesDuplicates(song)
            && matchesDates(song)
            && matchesYears(song)
            && details.allSatisfy { $0.matches(song) }
            && matchesText(song)
    }

    /// Every rule about the file itself, except the text.
    func matchesFacts(_ facts: SongFacts) -> Bool {
        matchesSounds(facts)
            && warnings.allows(facts.hasWarnings)
            && karaoke.allows(facts.isKaraoke)
            && matchesFile(facts)
            && matchesTiming(facts)
            && matchesEvents(facts)
            && matchesSysEx(facts)
    }

    private func matchesSounds(_ facts: SongFacts) -> Bool {
        let standard = facts.standard.flatMap { Standard(rawValue: $0.rawValue) } ?? .unknown
        if !standards.isEmpty && !standards.contains(standard) { return false }
        if let module = facts.soundCanvas, !soundCanvases.isEmpty, !soundCanvases.contains(module) { return false }
        if let level = facts.xgLevel, !xgLevels.isEmpty, !xgLevels.contains(level) { return false }
        return assumedStandard.allows(facts.isStandardAssumed)
    }

    private func matchesFile(_ facts: SongFacts) -> Bool {
        duration.contains(facts.duration, facts.duration)
            && (formats.isEmpty || formats.contains(facts.format))
            && trackCount.contains(facts.trackCount, facts.trackCount)
            && (usesSMPTETiming ?? facts.isSMPTE) == facts.isSMPTE
    }

    private func matchesTiming(_ facts: SongFacts) -> Bool {
        if let timeSignature, !facts.meters.contains(where: {
            $0.numerator == timeSignature.numerator && $0.denominator == timeSignature.denominator
        }) { return false }
        if !keys.isEmpty && keys.isDisjoint(with: facts.keys) { return false }
        // A file that doesn't set a tempo plays at 120 BPM.
        return tempo.overlaps(facts.tempo?.low ?? 120, facts.tempo?.high ?? 120)
    }

    private func matchesEvents(_ facts: SongFacts) -> Bool {
        func contains(_ bounds: Bounds<Int>, _ range: SongFacts.Range<Int>?) -> Bool {
            guard bounds.isSet else { return true }
            return range.map { bounds.contains($0.low, $0.high) } ?? false
        }
        return contains(pitch, facts.pitch) && contains(velocity, facts.velocity)
            && peakPolyphony.contains(facts.peakPolyphony, facts.peakPolyphony)
            && controllers.isSubset(of: facts.controllers)
            && aftertouch.allows(facts.hasAftertouch)
            && polyAftertouch.allows(facts.hasPolyAftertouch)
    }

    private func matchesSysEx(_ facts: SongFacts) -> Bool {
        guard let first = sysEx.first else { return true }
        return facts.sysEx.contains { data in
            let message = [0xF0] + data + [0xF7]
            return message.indices.dropLast(sysEx.count - 1).contains {
                message[$0] == first && message[$0...].starts(with: sysEx)
            }
        }
    }

    private func matchesDuplicates(_ song: Song) -> Bool {
        if duplicates.isEmpty { return true }
        var found: Set<Duplicates> = song.locations.count > 1 ? [.exactCopies] : []
        for match in song.matches where !match.isDismissed {
            switch match.kind {
            case .probablySame: found.insert(.probablySame)
            case .related: found.insert(.related)
            case .derivative: found.insert(.derivative)
            }
        }
        return !duplicates.isDisjoint(with: found.isEmpty ? [.none] : found)
    }

    private func matchesDates(_ song: Song) -> Bool {
        guard created.isSet || modified.isSet else { return true }
        let calendar = Calendar(identifier: .gregorian)
        return song.locations.contains { created.contains($0.created, in: calendar) && modified.contains($0.modified, in: calendar) }
    }

    private func matchesYears(_ song: Song) -> Bool {
        guard years.isSet else { return true }
        // The text can be "1985-1989" or "about 1890".
        let found = (song.details.year ?? "").matches(of: /[0-9]+/).filter { $0.output.count == 4 }.compactMap { Int($0.output) }
        guard let first = found.min(), let last = found.max() else { return false }
        return years.overlaps(first, last)
    }

    private func matchesText(_ song: Song) -> Bool {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty { return true }
        // Without a dot, leave out the extension, or "mid" would find every file.
        let name = text.contains(".") ? song.fileName : (song.fileName as NSString).deletingPathExtension
        // One search in a long text is faster than many in short ones.
        return ([name, song.notes, song.facts.device ?? ""] + song.details.texts).joined(separator: "\n").hasText(text)
            || song.facts.texts.contains { $0.hasText(text) }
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
