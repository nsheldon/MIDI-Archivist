import AppKit
import MIDIArchivistCore
import Observation

/// The song in the player window. It stays the same while the user looks at other files.
@MainActor @Observable
final class Player {
    struct Song {
        struct Track: Identifiable {
            let id: Int
            let name: String
            let channels: String
        }

        let url: URL
        let sequence: PlaybackSequence
        let tracks: [Track]
        /// Channels that the song uses, from 1.
        let channels: Set<Int>
        let hasSysEx: Bool
        /// The names of the sounds on each channel.
        let sounds: [Int: String]
        let karaoke: KaraokeTimeline?
        let activity: SignalActivity
        /// Nil if the song has nothing for a Sound Canvas to show.
        let display: SoundCanvasDisplay?
        /// Nil if the song has nothing for a Yamaha MU module to show.
        let muDisplay: MUDisplay?

        var name: String { url.lastPathComponent }
    }

    /// Why some or all of a song can't be heard.
    enum OutputProblem: Equatable {
        case notChosen
        case notConnected(String)
        case notSending(String)
        case secondNotConnected(String)
    }

    let devices = MIDIDevices()
    private(set) var song: Song?
    private(set) var state = PlaybackState()
    /// Whether Core MIDI refuses the messages.
    private var isSendFailing = false
    /// Why the last file can't be played.
    private(set) var problem: String?
    var mix = PlaybackMix() {
        didSet { if mix != oldValue { engine.setMix(mix) } }
    }

    private let output: MIDIOutput
    private let engine: PlaybackEngine
    private var connection: [Int32?] = [nil, nil]
    private var loadTask: Task<Void, Never>?
    /// Keeps the Mac awake and the timing steady while playing.
    @ObservationIgnored private var activity: (any NSObjectProtocol)?

    init() {
        let (deviceChanges, deviceChanged) = AsyncStream.makeStream(of: Void.self)
        let (states, stateChanged) = AsyncStream.makeStream(of: PlaybackState.self)
        let (failures, failureChanged) = AsyncStream.makeStream(of: Bool.self)
        output = MIDIOutput(onDevicesChange: { deviceChanged.yield() }, onFailure: { failureChanged.yield($0) })
        engine = PlaybackEngine(output: output) { stateChanged.yield($0) }
        connect()
        devices.onChoice = { [weak self] in self?.connect() }
        Task { [weak self] in
            for await _ in deviceChanges {
                self?.devices.refresh()
                self?.connect()
            }
        }
        Task { [weak self] in
            for await state in states { self?.update(state) }
        }
        Task { [weak self] in
            for await isFailing in failures { self?.isSendFailing = isFailing }
        }
        NotificationCenter.default.addObserver(forName: NSApplication.willTerminateNotification, object: nil,
                                               queue: .main) { [engine] _ in engine.shutDown() }
    }

    /// The position in seconds, right now.
    var position: Double { state.position(at: MIDIOutput.now) }
    var outputName: String? { devices.device(for: devices.main)?.name }

    var outputProblem: OutputProblem? {
        guard let outputName else { return devices.main.map { .notConnected($0.name) } ?? .notChosen }
        if isSendFailing { return .notSending(outputName) }
        if let second = devices.second, song?.sequence.usesSecondOutput == true, devices.device(for: second) == nil {
            return .secondNotConnected(second.name)
        }
        return nil
    }

    /// Loads a file and plays it from the start.
    func play(_ url: URL, _ analysis: FileAnalysis) {
        problem = nil
        engine.stop()
        loadTask?.cancel()
        loadTask = Task {
            let sequence = await Task.detached { Self.read(url) }.value
            guard !Task.isCancelled else { return }
            guard let sequence else {
                song = nil
                engine.load(nil)
                problem = "\u{201C}\(url.lastPathComponent)\u{201D} has nothing to play."
                return
            }
            if song?.url != url {
                // The channels depend on the synth, so those settings stay for the next song.
                mix.mutedTracks = []
                mix.soloedTracks = []
                mix.soloedChannel = nil
            }
            song = Song(url: url, analysis: analysis, sequence: sequence)
            engine.load(sequence)
            if outputName != nil { engine.play() }
        }
    }

    func playOrPause() { state.isPlaying ? engine.pause() : engine.play() }
    func stop() {
        // A file that is still loading would start to play.
        loadTask?.cancel()
        engine.stop()
    }

    func seek(to position: Double) { engine.seek(to: position) }

    /// Plays only this channel, or all of them again if it is already soloed.
    func solo(channel: Int) {
        var mix = mix
        mix.soloedChannel = mix.soloedChannel == channel ? nil : channel
        mix.disabledChannels.remove(channel)
        self.mix = mix
    }

    /// Uses the outputs that are chosen in Settings, if they are connected.
    func connect() {
        let main = devices.device(for: devices.main)
        let second = devices.second == nil ? main : devices.device(for: devices.second)
        let new = [main?.id, second?.id]
        guard new != connection else { return }
        connection = new
        // Without an output, wait for the user instead of playing to nobody.
        if main == nil { engine.pause() }
        engine.changeOutput { [output] in output.connect(main: main?.id, second: second?.id) }
    }

    private func update(_ state: PlaybackState) {
        self.state = state
        if state.isPlaying, activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical],
                                                             reason: "Playing MIDI")
        } else if !state.isPlaying, let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }
    }

    private nonisolated static func read(_ url: URL) -> PlaybackSequence? {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        return (try? MIDIFile(contentsOf: url)).flatMap(PlaybackSequence.init)
    }
}

private extension Player.Song {
    init(url: URL, analysis: FileAnalysis, sequence: PlaybackSequence) {
        self.url = url
        self.sequence = sequence
        tracks = sequence.tracks.map { track in
            var name = analysis.details.tracks[track.id].name ?? ""
            if name.isEmpty {
                // Name the track after its sounds.
                var sounds: [String] = []
                for program in analysis.sounds.programs where program.track == track.id {
                    if let sound = program.name?.text, !sounds.contains(sound) { sounds.append(sound) }
                }
                name = sounds.isEmpty ? "Track \(track.id)" : sounds.joined(separator: ", ")
            }
            return Track(id: track.id, name: name, channels: Self.label(track))
        }
        channels = sequence.tracks.reduce(into: []) { $0.formUnion($1.channels) }
        hasSysEx = sequence.tracks.contains(where: \.hasSysEx)
        sounds = Dictionary(grouping: analysis.sounds.programs, by: \.channel).compactMapValues { programs in
            var names: [String] = []
            for program in programs { if let name = program.name?.text, !names.contains(name) { names.append(name) } }
            return names.isEmpty ? nil : names.joined(separator: ", ")
        }
        karaoke = analysis.lyrics.map { KaraokeTimeline($0, sequence) }
        activity = SignalActivity(sequence)
        display = SoundCanvasDisplay(sequence)
        muDisplay = MUDisplay(sequence)
    }

    private static func label(_ track: PlaybackSequence.Track) -> String {
        let channels = track.channels.sorted()
        switch channels.count {
        case 0: return "SysEx"
        case 1: return "Channel \(channels[0])"
        case 2...4: return "Channels " + channels.map(String.init).joined(separator: ", ")
        default: return "\(channels.count) channels"
        }
    }
}
