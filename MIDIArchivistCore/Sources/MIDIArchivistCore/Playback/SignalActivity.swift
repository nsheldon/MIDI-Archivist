import Foundation

/// How busy each track and channel is at any time in a song, for signal lights and level bars.
public struct SignalActivity: Sendable {
    /// The events of one track on one channel.
    fileprivate struct Source {
        var times: [Double] = []
        var notes: [(time: Double, velocity: Int)] = []
        /// When at least one note is held.
        var held: [(start: Double, end: Double)] = []
        var heldNotes: [Int: Int] = [:]
    }

    /// How long a light takes to go out.
    fileprivate static let flash = 0.25

    /// By track, then by channel from 0. Channels of the second output start at 16, and SysEx is -1.
    private var sources: [Int: [Int: Source]] = [:]

    public init(_ sequence: PlaybackSequence) {
        for event in sequence.events {
            switch event.message {
            case .sysEx: sources[event.track, default: [:]][-1, default: Source()].times.append(event.time)
            case .channel(let channel, let message):
                sources[event.track, default: [:]][event.output * 16 + channel, default: Source()].add(message, at: event.time)
            }
        }
        for (track, channels) in sources {
            for (channel, source) in channels where !source.heldNotes.isEmpty {
                sources[track]![channel]!.held[source.held.count - 1].end = sequence.duration
            }
        }
    }

    /// The brightness of a track's light, from 0 to 1, and whether what it shows is sent to the synth.
    public func signal(track: Int, at position: Double, mix: PlaybackMix) -> (level: Double, isSent: Bool) {
        signal((sources[track] ?? [:]).map { (track, $0.key, $0.value) }, at: position, mix: mix)
    }

    /// The same for a channel in all tracks. `channel` counts from 1, and nil means SysEx.
    public func signal(channel: Int?, at position: Double, mix: PlaybackMix) -> (level: Double, isSent: Bool) {
        let keys = channel.map { [$0 - 1, $0 + 15] } ?? [-1]
        let sources = sources.flatMap { track, channels in keys.compactMap { key in channels[key].map { (track, key, $0) } } }
        return signal(sources, at: position, mix: mix)
    }

    private func signal(_ sources: [(track: Int, channel: Int, source: Source)], at position: Double,
                        mix: PlaybackMix) -> (level: Double, isSent: Bool) {
        var sent = 0.0, unsent = 0.0
        for (track, channel, source) in sources {
            let level = source.light(at: position)
            let isSent = channel < 0 ? mix.sendsSysEx(track: track) : mix.playsNotes(track: track, channel: channel % 16)
            if isSent { sent = max(sent, level) } else { unsent = max(unsent, level) }
        }
        return sent > 0 ? (sent, true) : (unsent, false)
    }

    /// The height of a channel's level bar, from 0 to 1. `channel` counts from 1, and without `output` it is for both.
    public func level(channel: Int, output: Int? = nil, at position: Double, mix: PlaybackMix) -> Double {
        let outputs = output.map { [$0] } ?? [0, 1]
        return sources.reduce(0) { level, track in
            guard mix.playsNotes(track: track.key, channel: channel - 1) else { return level }
            return outputs.compactMap { track.value[$0 * 16 + channel - 1]?.loudness(at: position) }.reduce(level, max)
        }
    }

    /// The last item at or before a time.
    static func last<T>(_ items: [T], at position: Double, _ time: (T) -> Double) -> T? {
        var low = 0, high = items.count
        while low < high {
            let middle = (low + high) / 2
            if time(items[middle]) <= position { low = middle + 1 } else { high = middle }
        }
        return low > 0 ? items[low - 1] : nil
    }
}

private extension SignalActivity.Source {
    mutating func add(_ message: ChannelMessage, at time: Double) {
        times.append(time)
        switch message {
        case .noteOn(let note, let velocity) where velocity > 0:
            notes.append((time, velocity))
            if heldNotes.isEmpty { held.append((time, time)) }
            heldNotes[note, default: 0] += 1
        case .noteOn(let note, _), .noteOff(let note, _):
            guard let count = heldNotes[note] else { return }
            heldNotes[note] = count > 1 ? count - 1 : nil
            if heldNotes.isEmpty { held[held.count - 1].end = time }
        default: break
        }
    }

    func isHeld(at position: Double) -> Bool {
        SignalActivity.last(held, at: position, \.start).map { position < $0.end } ?? false
    }

    /// Flashes for every event, and stays half lit while a note is held.
    func light(at position: Double) -> Double {
        let age = SignalActivity.last(times, at: position, { $0 }).map { position - $0 } ?? .infinity
        return max(1 - age / SignalActivity.flash, isHeld(at: position) ? 0.5 : 0)
    }

    /// Falls slowly while a note is held, then quickly.
    func loudness(at position: Double) -> Double {
        guard let note = SignalActivity.last(notes, at: position, \.time) else { return 0 }
        return Double(note.velocity) / 127 * exp((note.time - position) * (isHeld(at: position) ? 0.8 : 6))
    }
}
