/// Everything the app shows about a file. It doesn't keep the file's events, which take a lot of memory.
public struct FileAnalysis: Sendable {
    public enum Warning: Sendable, Hashable {
        case repaired(MIDIFile.Repair)
        /// A delta time is longer than MIDI allows.
        case oversizedDelta
        /// A time signature says there are no 32nd notes in a quarter note.
        case invalidTimeSignature
    }

    public let format: Int
    public let timing: MIDIFile.Timing
    /// In seconds.
    public let duration: Double
    public let details: SongDetails
    public let sounds: SoundAnalysis
    public let karaoke: Karaoke?
    public let lyrics: Lyrics?
    public let statistics: EventStatistics
    /// RPN and NRPN changes.
    public let parameters: [Timed<ParameterChange>]
    public let warnings: [Warning]

    public init(_ file: MIDIFile) {
        format = file.format
        timing = file.timing
        duration = file.duration
        details = SongDetails(file)
        sounds = SoundAnalysis(file)
        karaoke = Karaoke(details)
        lyrics = Lyrics(details, isKaraoke: karaoke != nil)
        statistics = EventStatistics(file)
        parameters = ParameterChange.all(in: file)

        var warnings = MIDIFile.Repair.allCases.filter(file.repairs.contains).map(Warning.repaired)
        if file.hasOversizedDeltas { warnings.append(.oversizedDelta) }
        if details.timeSignatures.contains(where: { $0.value.notated32ndsPerQuarter == 0 }) {
            warnings.append(.invalidTimeSignature)
        }
        self.warnings = warnings
    }
}

extension MIDIFile {
    struct TimedEvent {
        var tick: Int
        var track: Int
        var port: Int
        var kind: MIDIEvent.Kind
    }

    /// Channel and SysEx events from all tracks. Events on the same tick stay in file order.
    func eventsInPlayingOrder() -> [TimedEvent] {
        var events: [TimedEvent] = []
        for (track, content) in tracks.enumerated() {
            var tick = 0, port = 0
            for event in content.events {
                tick += event.delta
                switch event.kind {
                case .meta(.port(let number)): port = number
                case .channel, .sysEx: events.append(TimedEvent(tick: tick, track: track, port: port, kind: event.kind))
                default: break
                }
            }
        }
        return events.enumerated().sorted { ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset) }.map(\.element)
    }
}
