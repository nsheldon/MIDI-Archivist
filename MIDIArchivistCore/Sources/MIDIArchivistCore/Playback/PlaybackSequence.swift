/// A file's playable events, with their times in seconds.
public struct PlaybackSequence: Sendable {
    struct Event: Sendable {
        enum Message: Sendable, Equatable {
            /// `channel` is zero-based.
            case channel(Int, ChannelMessage)
            /// Excludes F0 and F7.
            case sysEx([UInt8])
        }

        var time: Double
        var track: Int
        /// 0 for the main output, or 1 for the second output.
        var output: Int
        var message: Message
    }

    /// A track that sends something to the synth.
    public struct Track: Sendable, Identifiable {
        /// The track's index in the file.
        public let id: Int
        /// From 1.
        public fileprivate(set) var channels: Set<Int> = []
        fileprivate(set) var noteChannels: Set<Int> = []
        public fileprivate(set) var hasSysEx = false
    }

    let events: [Event]
    public let tracks: [Track]
    /// In seconds.
    public let duration: Double
    public let usesSecondOutput: Bool
    private let tempoMaps: [(map: TempoMap, start: Double)]

    /// Returns nil if the file has nothing to play.
    public init?(_ file: MIDIFile) {
        // The tracks of a type 2 file are separate songs, so play one after another.
        var maps: [(map: TempoMap, start: Double)] = [], ends: [Double] = []
        if file.format == 2 {
            var start = 0.0
            for track in file.tracks {
                let (map, duration) = MIDIFile.playingTime(of: [track], timing: file.timing)
                maps.append((map, start))
                start += duration
                ends.append(start)
            }
        } else {
            let (map, duration) = MIDIFile.playingTime(of: file.tracks, timing: file.timing)
            maps = file.tracks.map { _ in (map, 0) }
            ends = file.tracks.map { _ in duration }
        }

        var events: [Event] = [], channelPorts: Set<Int> = [], tracks: [Track] = []
        for (index, content) in file.tracks.enumerated() {
            var tick = 0, port = 0, track = Track(id: index)
            for event in content.events {
                tick += min(event.delta, MIDIFile.maximumDelta)
                let message: Event.Message
                switch event.kind {
                case .meta(.port(let number)):
                    port = number
                    continue
                case .channel(let channel, let content):
                    message = .channel(channel, content)
                    track.channels.insert(channel + 1)
                    if case .noteOn = content { track.noteChannels.insert(channel + 1) }
                    channelPorts.insert(port)
                case .sysEx(let data) where !data.isEmpty:
                    message = .sysEx(data)
                    track.hasSysEx = true
                default: continue
                }
                let time = maps[index].start + maps[index].map.seconds(at: tick)
                // Only a damaged track goes on after the end of the song.
                if time > ends[index] { break }
                events.append(Event(time: time, track: index, output: port, message: message))
            }
            if !track.channels.isEmpty || track.hasSysEx { tracks.append(track) }
        }
        duration = ends.last ?? 0
        guard duration > 0, !events.isEmpty else { return nil }

        // Files count ports from 0 or 1, so the first one with notes or settings is the main output.
        let first = channelPorts.min() ?? .max
        for index in events.indices { events[index].output = events[index].output <= first ? 0 : 1 }
        // Events at the same time stay in file order.
        self.events = events.enumerated()
            .sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }.map(\.element)
        self.tracks = tracks
        usesSecondOutput = self.events.contains { $0.output == 1 }
        tempoMaps = maps
    }

    /// When a syllable is sung, in seconds.
    public func time(of syllable: Lyrics.Syllable) -> Double {
        tempoMaps[syllable.track].start + tempoMaps[syllable.track].map.seconds(at: syllable.tick)
    }

    /// The first event at or after a time.
    func index(at time: Double) -> Int {
        var low = 0, high = events.count
        while low < high {
            let middle = (low + high) / 2
            if events[middle].time < time { low = middle + 1 } else { high = middle }
        }
        return low
    }
}

/// Which parts of a song are heard.
public struct PlaybackMix: Sendable, Equatable {
    /// Nothing from these tracks is sent.
    public var mutedTracks: Set<Int> = []
    /// If there are any, only these tracks play notes. Other tracks still send their settings,
    /// because the soloed ones may depend on them.
    public var soloedTracks: Set<Int> = []
    /// Nothing is sent on these channels, which count from 1.
    public var disabledChannels: Set<Int> = []
    /// If set, only this channel plays notes. The others still get their settings.
    public var soloedChannel: Int?
    public var sendsSysEx = true

    public init() {}

    func sends(track: Int, channel: Int) -> Bool {
        !mutedTracks.contains(track) && !disabledChannels.contains(channel + 1)
    }

    func playsNotes(track: Int, channel: Int) -> Bool {
        sends(track: track, channel: channel) && (soloedTracks.isEmpty || soloedTracks.contains(track))
            && (soloedChannel == nil || soloedChannel == channel + 1)
    }

    func sendsSysEx(track: Int) -> Bool { sendsSysEx && !mutedTracks.contains(track) }
}

extension ChannelMessage {
    /// The message as sent to a synth. `channel` is zero-based.
    func bytes(channel: Int) -> [UInt8] {
        let (status, data): (UInt8, [Int]) = switch self {
        case .noteOff(let note, let velocity): (0x80, [note, velocity])
        case .noteOn(let note, let velocity): (0x90, [note, velocity])
        case .polyAftertouch(let note, let value): (0xA0, [note, value])
        case .controlChange(let controller, let value): (0xB0, [controller, value])
        case .programChange(let program): (0xC0, [program])
        case .channelAftertouch(let value): (0xD0, [value])
        case .pitchBend(let bend): (0xE0, [(bend + 8192) & 0x7F, (bend + 8192) >> 7])
        }
        return [status | UInt8(channel & 0x0F)] + data.map { UInt8($0 & 0x7F) }
    }
}
