/// Where the scheduler sends its messages. Times are in seconds on the output's clock.
public protocol PlaybackOutput: AnyObject {
    var now: Double { get }
    /// `output` is 0 for the main output or 1 for the second. Messages at the same time keep their order.
    func send(_ bytes: [UInt8], to output: Int, at time: Double)
}

/// Whether a song is playing, and where.
public struct PlaybackState: Sendable, Equatable {
    public internal(set) var isPlaying = false
    /// While playing, the clock time at which the song's position is `position`.
    var clockTime = 0.0
    var position = 0.0

    public init() {}

    /// The position in seconds at a clock time.
    public func position(at now: Double) -> Double {
        isPlaying ? position + max(0, now - clockTime) : position
    }
}

/// Decides what to send and when. It isn't thread-safe.
final class PlaybackScheduler {
    private struct Note: Hashable {
        var part: Part
        var track: Int
        var note: Int
    }

    /// A setting that is waiting for its turn.
    private struct Waiting {
        var bytes: [UInt8]
        var output: Int
        var time: Double
        /// The event it comes from, if it is SysEx.
        var sysEx: Int?
    }

    /// Messages are sent this many seconds early, with the time to play them. It has to be longer
    /// than the time between calls to `advance`, but Pause and Mute take this long to be heard.
    ///
    /// Core MIDI can cancel messages that were sent early, but it also sends the synth a System
    /// Reset when it does. So nothing is sent earlier than this, and nothing is canceled.
    static let lookahead = 0.05
    /// Bytes per second on a MIDI cable, to pace settings that are sent all at once.
    private static let cableSpeed = 3125.0
    /// How long a synth needs after a reset.
    private static let resetPause = 0.05

    private let output: any PlaybackOutput
    private(set) var state = PlaybackState()
    private(set) var sequence: PlaybackSequence?
    private(set) var mix = PlaybackMix()

    /// The next event to send.
    private var index = 0
    /// How many times each note was started and not stopped yet.
    private var notes: [Note: Int] = [:]
    /// In playing order.
    private var waiting: [Waiting] = []
    /// The controllers that have been sent on each channel since the song started.
    private var changed: [Part: Set<Int>] = [:]
    /// The SysEx events that have been sent, by index.
    private var sentSysEx: Set<Int> = []

    init(output: any PlaybackOutput) { self.output = output }

    var now: Double { output.now }

    /// Everything sent so far is for this time or earlier.
    private var horizon: Double { output.now + Self.lookahead }

    // MARK: Commands

    func load(_ sequence: PlaybackSequence?) {
        stop()
        self.sequence = sequence
    }

    func play() {
        guard !state.isPlaying, sequence != nil else { return }
        start()
    }

    func pause() {
        guard state.isPlaying else { return }
        // Send what is due up to the point where the sound stops, so that Play goes on exactly from there.
        advance()
        guard state.isPlaying, let sequence else { return }
        state.position = min(state.position(at: horizon), sequence.duration)
        state.isPlaying = false
        silence()
    }

    func stop() {
        if state.isPlaying { silence() }
        state.isPlaying = false
        rewind()
    }

    func seek(to position: Double) {
        guard let sequence else { return }
        let wasPlaying = state.isPlaying
        if wasPlaying { silence() }
        state.isPlaying = false
        state.position = min(max(position, 0), sequence.duration)
        index = sequence.index(at: state.position)
        if wasPlaying { start() }
    }

    func setMix(_ mix: PlaybackMix) {
        let old = self.mix
        self.mix = mix
        guard let sequence, state.isPlaying, mix != old else { return }
        let time = horizon
        release(notes.keys.filter { !mix.playsNotes(track: $0.track, channel: $0.part.channel) }, at: time)
        // The sustain pedal can still hold notes on a channel that has gone quiet.
        func isHeard(_ part: Part, _ mix: PlaybackMix) -> Bool {
            sequence.tracks.contains {
                $0.noteChannels.contains(part.channel + 1) && mix.playsNotes(track: $0.id, channel: part.channel)
            }
        }
        for part in changed.keys where isHeard(part, old) && !isHeard(part, mix) {
            send(.controlChange(controller: 120, value: 0), to: part, at: time)
        }
        // Channels that missed some settings need to catch up. Settings that are still waiting come first.
        var parts: Set<Part> = []
        for event in sequence.events[..<index] {
            guard case .channel(let channel, _) = event.message, mix.sends(track: event.track, channel: channel),
                  !old.sends(track: event.track, channel: channel) else { continue }
            parts.insert(Part(port: event.output, channel: channel))
        }
        if !parts.isEmpty { _ = restoreChannels(parts, at: max(time, waiting.last?.time ?? 0)) }
    }

    // MARK: Playing

    /// Sends the events that are due soon. Call it often while playing.
    func advance() {
        guard state.isPlaying, let sequence else { return }
        let horizon = horizon
        let due = waiting.prefix { $0.time <= horizon }
        for message in due { output.send(message.bytes, to: message.output, at: message.time) }
        waiting.removeFirst(due.count)
        while index < sequence.events.count, clockTime(of: sequence.events[index].time) <= horizon {
            send(sequence.events[index], index: index)
            index += 1
        }
        if index == sequence.events.count, state.position(at: output.now) >= sequence.duration {
            state.isPlaying = false
            // Let the last notes fade out, but don't leave any held.
            release(Array(notes.keys), at: horizon)
            for part in changed.keys { send(.controlChange(controller: 64, value: 0), to: part, at: horizon) }
            // Other settings are undone later, because a change of volume could be heard now.
            sentSysEx = []
            state.position = 0
            index = 0
        }
    }

    private func clockTime(of position: Double) -> Double { state.clockTime + position - state.position }

    private func start() {
        guard let sequence else { return }
        if state.position >= sequence.duration { (state.position, index) = (0, 0) }
        var time = horizon
        time = restoreSysEx(at: time)
        time = restoreChannels(nil, at: time)
        state.clockTime = time
        state.isPlaying = true
        advance()
    }

    private func send(_ event: PlaybackSequence.Event, index: Int) {
        let time = clockTime(of: event.time)
        switch event.message {
        case .sysEx(let data):
            guard mix.sendsSysEx(track: event.track) else { return }
            output.send([0xF0] + data + [0xF7], to: event.output, at: time)
            sentSysEx.insert(index)
        case .channel(let channel, let message):
            guard mix.sends(track: event.track, channel: channel) else { return }
            let part = Part(port: event.output, channel: channel)
            switch message {
            case .noteOn(let number, let velocity) where velocity > 0:
                guard mix.playsNotes(track: event.track, channel: channel) else { return }
                notes[Note(part: part, track: event.track, note: number), default: 0] += 1
            case .noteOn(let number, _), .noteOff(let number, _):
                let note = Note(part: part, track: event.track, note: number)
                if let count = notes[note] { notes[note] = count > 1 ? count - 1 : nil }
            default: break
            }
            send(message, to: part, at: time)
        }
    }

    private func send(_ message: ChannelMessage, to part: Part, at time: Double) {
        output.send(message.bytes(channel: part.channel), to: part.port, at: time)
        noteChange(message, on: part)
    }

    private func noteChange(_ message: ChannelMessage, on part: Part) {
        if case .controlChange(let controller, _) = message {
            changed[part, default: []].insert(controller)
        } else {
            changed[part, default: []] = changed[part, default: []]
        }
    }

    // MARK: Silence

    private func release(_ released: [Note], at time: Double) {
        for note in released {
            for _ in 0..<(notes[note] ?? 0) { send(.noteOff(note: note.note, velocity: 64), to: note.part, at: time) }
            notes[note] = nil
        }
    }

    /// Stops all sound.
    private func silence() {
        let time = horizon
        for message in waiting { if let index = message.sysEx { sentSysEx.remove(index) } }
        waiting = []
        release(Array(notes.keys), at: time)
        for part in changed.keys.sorted() {
            for controller in [64, 123, 120] { send(.controlChange(controller: controller, value: 0), to: part, at: time) }
        }
    }

    /// Goes back to the start and undoes the settings that would affect the next song.
    private func rewind() {
        let time = horizon
        for (part, controllers) in changed.sorted(by: { $0.key < $1.key }) {
            for message in reset + ChannelState().messages(changed: controllers) { send(message, to: part, at: time) }
        }
        changed = [:]
        sentSysEx = []
        state.position = 0
        index = 0
    }

    private var reset: [ChannelMessage] { [.controlChange(controller: 121, value: 0), .pitchBend(0)] }

    // MARK: Starting in the middle

    /// Sends the SysEx messages before the current position that the synth hasn't had yet. Returns when they are done.
    private func restoreSysEx(at start: Double) -> Double {
        guard let sequence else { return start }
        let earlier = sequence.events[..<index].indices.filter { index in
            guard case .sysEx = sequence.events[index].message else { return false }
            return mix.sendsSysEx(track: sequence.events[index].track)
        }
        // Messages depend on the ones before them, so send all that follow a missing one.
        guard let first = earlier.firstIndex(where: { !sentSysEx.contains($0) }) else { return start }
        var time = start, previous: Double?
        for index in earlier[first...] {
            let event = sequence.events[index]
            guard case .sysEx(let data) = event.message else { continue }
            // Keep the file's own pauses, unless they are long.
            if let previous { time += min(event.time - previous, Self.resetPause) }
            waiting.append(Waiting(bytes: [0xF0] + data + [0xF7], output: event.output, time: time, sysEx: index))
            sentSysEx.insert(index)
            time += Double(data.count + 2) / Self.cableSpeed
            if SysExMessage.isReset(data) { time += Self.resetPause }
            previous = event.time
        }
        return time + Self.resetPause
    }

    /// Sends the settings that channels have at the current position. Returns when they are done.
    private func restoreChannels(_ parts: Set<Part>?, at start: Double) -> Double {
        guard let sequence else { return start }
        var states: [Part: ChannelState] = [:]
        for event in sequence.events[..<index] {
            switch event.message {
            case .sysEx(let data):
                if SysExMessage.isReset(data), mix.sendsSysEx(track: event.track) {
                    states = states.filter { $0.key.port != event.output }
                }
            case .channel(let channel, let message):
                let part = Part(port: event.output, channel: channel)
                if parts?.contains(part) ?? true, mix.sends(track: event.track, channel: channel) {
                    states[part, default: ChannelState()].apply(message)
                }
            }
        }
        var time = start
        for part in (parts ?? Set(states.keys).union(changed.keys)).sorted() where !mix.disabledChannels.contains(part.channel + 1) {
            for message in reset + (states[part] ?? ChannelState()).messages(changed: changed[part] ?? []) {
                waiting.append(Waiting(bytes: message.bytes(channel: part.channel), output: part.port, time: time))
                noteChange(message, on: part)
                time += 3 / Self.cableSpeed
            }
        }
        return time
    }
}

extension SysExMessage {
    /// Whether the message sets the whole synth back to its defaults.
    static func isReset(_ data: [UInt8]) -> Bool {
        switch SysExMessage(data) {
        case .gmOn, .gm2On: true
        // GS Reset and System Mode Set.
        case .gs: data.count > 6 && data[3] == 0x12 && [[0x40, 0, 0x7F], [0, 0, 0x7F]].contains(Array(data[4...6]))
        // XG System On and All Parameter Reset.
        case .xg: data.count > 5 && data[1] >> 4 == 1 && [[0, 0, 0x7E], [0, 0, 0x7F]].contains(Array(data[3...5]))
        case .unknown: false
        }
    }
}
