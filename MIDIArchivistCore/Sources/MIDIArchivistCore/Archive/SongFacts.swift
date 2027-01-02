/// What the filters and the search use about a file. The library stores it, so that files don't have to be read again.
public struct SongFacts: Sendable, Equatable {
    /// Raise this when the analysis finds something new, so that the library reads its files again.
    public static let currentVersion = 2

    public struct Range<Value: Sendable & Equatable>: Sendable, Equatable {
        public var low: Value
        public var high: Value
    }

    public struct Meter: Sendable, Hashable, Codable {
        public var numerator: Int
        public var denominator: Int
    }

    public var version = SongFacts.currentVersion
    public var format: Int
    public var isSMPTE: Bool
    /// In seconds.
    public var duration: Double
    public var trackCount: Int

    public var standard: MIDIStandard?
    public var isStandardAssumed: Bool
    public var soundCanvas: SoundCanvas?
    public var xgLevel: Int?
    /// The oldest module that has every sound in the file.
    public var device: String?

    public var title: String?
    public var copyright: String?
    /// From karaoke files.
    public var languages: [String]
    public var keywords: [String]
    public var hasWarnings: Bool
    public var isKaraoke: Bool

    /// In BPM, with the two decimal places that the app shows. Nil if the file doesn't set a tempo.
    public var tempo: Range<Double>?
    public var keys: [String]
    public var meters: [Meter]

    public var pitch: Range<Int>?
    public var velocity: Range<Int>?
    public var peakPolyphony: Int
    public var controllers: [Int]
    public var hasAftertouch: Bool
    public var hasPolyAftertouch: Bool

    /// Each different message, without F0 and F7.
    public var sysEx: [[UInt8]]
    /// Each different text that a search can find: names, credits, lyrics, patch names and so on.
    public var texts: [String]
}

extension SongFacts {
    public init(_ analysis: FileAnalysis) {
        let details = analysis.details, sounds = analysis.sounds, statistics = analysis.statistics
        format = analysis.format
        isSMPTE = if case .smpte = analysis.timing { true } else { false }
        duration = analysis.duration
        trackCount = details.tracks.count

        standard = sounds.standard
        isStandardAssumed = sounds.basis.isAssumed
        switch sounds.requirement?.module {
        case .soundCanvas(let module): soundCanvas = module
        case .xg(let module): xgLevel = module.level
        case nil: break
        }
        device = sounds.requirement?.device

        title = analysis.karaoke?.titles.first ?? details.title
        copyright = details.copyright
        languages = analysis.karaoke?.languages ?? []
        keywords = analysis.karaoke?.keywords ?? []
        hasWarnings = !analysis.warnings.isEmpty
        isKaraoke = analysis.karaoke != nil

        let tempos = details.tempos.filter { $0.value > 0 }.map { (6_000_000_000 / Double($0.value)).rounded() / 100 }
        tempo = Self.range(tempos)
        keys = Set(details.keySignatures.map(\.value.name)).sorted()
        meters = Set(details.timeSignatures.map { Meter(numerator: $0.value.numerator, denominator: $0.value.denominator) })
            .sorted { ($0.denominator, $0.numerator) < ($1.denominator, $1.numerator) }

        func range(_ spread: KeyPath<EventStatistics.Channel, EventStatistics.Spread>) -> Range<Int>? {
            Self.range(statistics.channels.map { $0[keyPath: spread] }.filter { $0.count > 0 }.flatMap { [$0.minimum, $0.maximum] })
        }
        pitch = range(\.pitch)
        velocity = range(\.velocity)
        peakPolyphony = statistics.peakPolyphony
        controllers = Set(statistics.channels.flatMap(\.controllers.keys)).sorted()
        hasAftertouch = statistics.totals.aftertouch > 0
        hasPolyAftertouch = statistics.totals.polyAftertouch > 0

        sysEx = Set(details.sysEx.map(\.value)).sorted { $0.lexicographicallyPrecedes($1) }
        var texts = Set(details.texts.map(\.value.text))
        for track in details.tracks {
            texts.formUnion([track.name ?? ""] + track.instruments + track.programNames + track.devices)
        }
        // Words can be split between events, so include the assembled lyrics too.
        texts.formUnion(details.lyrics.map(\.value) + [details.copyright ?? "", analysis.lyrics?.text ?? ""])
        texts.formUnion(sounds.programs.compactMap(\.name?.text))
        texts.remove("")
        self.texts = texts.sorted()
    }

    private static func range<Value: Comparable>(_ values: [Value]) -> Range<Value>? {
        guard let low = values.min(), let high = values.max() else { return nil }
        return Range(low: low, high: high)
    }
}
