/// Event counts and ranges for a file, its channels and its tracks.
public struct EventStatistics: Sendable, Equatable {
    public struct Spread: Sendable, Equatable {
        public private(set) var count = 0
        public private(set) var minimum = 0
        public private(set) var maximum = 0
        private var sum = 0

        public var average: Double { count == 0 ? 0 : Double(sum) / Double(count) }

        mutating func add(_ value: Int) {
            minimum = count == 0 ? value : min(minimum, value)
            maximum = count == 0 ? value : max(maximum, value)
            count += 1
            sum += value
        }
    }

    public struct Channel: Sendable, Equatable {
        public var port: Int
        /// 1-16.
        public var channel: Int
        public var pitch = Spread()
        public var velocity = Spread()
        /// Note lengths in ticks. Notes that never end aren't counted.
        public var length = Spread()
        public var peakPolyphony = 0
        /// Number of events by controller.
        public var controllers: [Int: Int] = [:]
        public var pitchBend = Spread()
        public var aftertouch = Spread()
        public var polyAftertouch = Spread()

        public var noteCount: Int { pitch.count }
    }

    public struct Counts: Sendable, Equatable {
        public var notes = 0
        public var noteOffs = 0
        public var controlChanges = 0
        public var programChanges = 0
        public var pitchBends = 0
        public var aftertouch = 0
        public var polyAftertouch = 0
        public var sysEx = 0

        public var total: Int {
            notes + noteOffs + controlChanges + programChanges + pitchBends + aftertouch + polyAftertouch + sysEx
        }
    }

    /// Channels that have events, by port and channel.
    public let channels: [Channel]
    public let tracks: [Counts]
    public let totals: Counts
    /// The most notes that sound at once.
    public let peakPolyphony: Int

    init(_ file: MIDIFile) {
        struct Note: Hashable {
            var part: Part
            var pitch: Int
        }
        var channels: [Part: Channel] = [:]
        var tracks = Array(repeating: Counts(), count: file.tracks.count)
        var totals = Counts()
        var starts: [Note: Int] = [:]
        var sounding: [Part: Int] = [:]
        var peak = 0, currentTick = 0

        // Notes that only touch on the same tick don't overlap, so count between ticks.
        func measurePolyphony() {
            peak = max(peak, starts.count)
            for (part, count) in sounding { channels[part]!.peakPolyphony = max(channels[part]!.peakPolyphony, count) }
            sounding.removeAll(keepingCapacity: true)
        }
        func count(_ field: WritableKeyPath<Counts, Int>, in track: Int) {
            tracks[track][keyPath: field] += 1
            totals[keyPath: field] += 1
        }
        var active: [Part: Int] = [:]

        for event in file.eventsInPlayingOrder() {
            if event.tick != currentTick {
                measurePolyphony()
                currentTick = event.tick
            }
            guard case .channel(let channel, let message) = event.kind else {
                if case .sysEx = event.kind { count(\.sysEx, in: event.track) }
                continue
            }
            let part = Part(port: event.port, channel: channel + 1)
            func update(_ change: (inout Channel) -> Void) {
                change(&channels[part, default: Channel(port: part.port, channel: part.channel)])
            }
            switch message {
            case .noteOn(let pitch, let velocity) where velocity > 0:
                count(\.notes, in: event.track)
                update {
                    $0.pitch.add(pitch)
                    $0.velocity.add(velocity)
                }
                if starts.updateValue(event.tick, forKey: Note(part: part, pitch: pitch)) == nil {
                    active[part, default: 0] += 1
                }
                sounding[part] = active[part]
            case .noteOn(let pitch, _), .noteOff(let pitch, _):
                count(\.noteOffs, in: event.track)
                update { _ in }
                if let start = starts.removeValue(forKey: Note(part: part, pitch: pitch)) {
                    update { $0.length.add(event.tick - start) }
                    active[part]! -= 1
                    sounding[part] = active[part]
                }
            case .controlChange(let controller, _):
                count(\.controlChanges, in: event.track)
                update { $0.controllers[controller, default: 0] += 1 }
            case .programChange:
                count(\.programChanges, in: event.track)
            case .pitchBend(let value):
                count(\.pitchBends, in: event.track)
                update { $0.pitchBend.add(value) }
            case .channelAftertouch(let value):
                count(\.aftertouch, in: event.track)
                update { $0.aftertouch.add(value) }
            case .polyAftertouch(_, let value):
                count(\.polyAftertouch, in: event.track)
                update { $0.polyAftertouch.add(value) }
            }
        }
        measurePolyphony()

        self.channels = channels.sorted { $0.key < $1.key }.map(\.value)
        self.tracks = tracks
        self.totals = totals
        peakPolyphony = peak
    }
}

/// Names for notes and controllers.
public enum MIDINames {
    /// For example, 60 is "C4".
    public static func note(_ number: Int) -> String {
        ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"][number % 12] + "\(number / 12 - 1)"
    }

    public static func controller(_ number: Int) -> String? { controllers[number] }

    private static let controllers = [
        0: "Bank Select MSB", 1: "Modulation", 2: "Breath", 4: "Foot Controller", 5: "Portamento Time",
        6: "Data Entry MSB", 7: "Volume", 8: "Balance", 10: "Pan", 11: "Expression", 12: "Effect 1", 13: "Effect 2",
        32: "Bank Select LSB", 38: "Data Entry LSB", 64: "Sustain", 65: "Portamento", 66: "Sostenuto",
        67: "Soft Pedal", 68: "Legato", 71: "Resonance", 72: "Release Time", 73: "Attack Time", 74: "Brightness",
        84: "Portamento Control", 91: "Reverb", 92: "Tremolo", 93: "Chorus", 94: "Celeste", 95: "Phaser",
        96: "Data Increment", 97: "Data Decrement", 98: "NRPN LSB", 99: "NRPN MSB", 100: "RPN LSB", 101: "RPN MSB",
        120: "All Sound Off", 121: "Reset All Controllers", 123: "All Notes Off",
    ]
}
