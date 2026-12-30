/// Something that happens at one time in one track.
public struct Timed<Value: Sendable>: Sendable {
    public var track: Int
    public var tick: Int
    public var value: Value

    public init(track: Int, tick: Int, value: Value) {
        self.track = track
        self.tick = tick
        self.value = value
    }
}

extension Timed: Equatable where Value: Equatable {}

/// What a file says about itself: names, tempo, signatures, text and SysEx.
public struct SongDetails: Sendable {
    public struct Track: Sendable {
        public var name: String?
        public var eventCount: Int
        public var instruments: [String] = []
        public var programNames: [String] = []
        public var devices: [String] = []
        public var ports: [Int] = []
    }

    public struct Text: Sendable, Equatable {
        public var kind: MetaEvent.TextKind
        /// May contain line breaks.
        public var text: String
    }

    public private(set) var title: String?
    public private(set) var copyright: String?
    public private(set) var smpteOffset: SMPTEOffset?
    public private(set) var tracks: [Track] = []
    // These are in playing order.
    /// Microseconds per quarter note.
    public private(set) var tempos: [Timed<Int>] = []
    public private(set) var timeSignatures: [Timed<TimeSignature>] = []
    public private(set) var keySignatures: [Timed<KeySignature>] = []
    /// Text events, markers and cue points.
    public private(set) var texts: [Timed<Text>] = []
    public private(set) var sysEx: [Timed<[UInt8]>] = []
    public private(set) var sequencerSpecific: [Timed<[UInt8]>] = []
    /// In track order, so that each track's lyrics stay together.
    public private(set) var lyrics: [Timed<String>] = []
    public let measures: MeasureMap?

    init(_ file: MIDIFile) {
        for (index, content) in file.tracks.enumerated() {
            var track = Track(eventCount: content.events.count)
            var tick = 0
            for event in content.events {
                tick += event.delta
                func timed<T>(_ value: T) -> Timed<T> { Timed(track: index, tick: tick, value: value) }
                switch event.kind {
                case .sysEx(let data): sysEx.append(timed(data))
                case .meta(.tempo(let tempo)): tempos.append(timed(tempo))
                case .meta(.timeSignature(let signature)): timeSignatures.append(timed(signature))
                case .meta(.keySignature(let signature)): keySignatures.append(timed(signature))
                case .meta(.smpteOffset(let offset)): smpteOffset = offset
                case .meta(.sequencerSpecific(let data)): sequencerSpecific.append(timed(data))
                case .meta(.port(let port)): if !track.ports.contains(port) { track.ports.append(port) }
                case .meta(.text(let kind, let bytes)):
                    let text = MIDIText.decode(bytes)
                    switch kind {
                    case .trackName: track.name = text.singleLine
                    case .copyright: copyright = text.singleLine
                    case .instrumentName: track.instruments.append(text.singleLine)
                    case .programName: track.programNames.append(text.singleLine)
                    case .deviceName: track.devices.append(text.singleLine)
                    case .lyric: lyrics.append(timed(text))
                    case .text, .marker, .cuePoint: texts.append(timed(Text(kind: kind, text: text)))
                    }
                default: break
                }
            }
            tracks.append(track)
        }
        title = tracks.first?.name.flatMap { $0.isEmpty ? nil : $0 }
        tempos = Self.inPlayingOrder(tempos)
        timeSignatures = Self.inPlayingOrder(timeSignatures)
        keySignatures = Self.inPlayingOrder(keySignatures)
        texts = Self.inPlayingOrder(texts)
        sysEx = Self.inPlayingOrder(sysEx)
        sequencerSpecific = Self.inPlayingOrder(sequencerSpecific)
        measures = MeasureMap(timing: file.timing, timeSignatures: timeSignatures)
    }

    /// Sorts by time. Events on the same tick stay in file order.
    private static func inPlayingOrder<T>(_ events: [Timed<T>]) -> [Timed<T>] {
        events.enumerated().sorted { ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset) }.map(\.element)
    }
}
