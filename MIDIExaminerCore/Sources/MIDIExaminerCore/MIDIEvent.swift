/// One event in a track, with the delta time (in ticks) that precedes it.
public struct MIDIEvent: Sendable, Equatable {
    public enum Kind: Sendable, Equatable {
        /// A channel voice message. `channel` is zero-based (0-15).
        case channel(Int, ChannelMessage)
        case system(SystemMessage)
        /// SysEx payload without the leading F0 or trailing F7.
        case sysEx([UInt8])
        case meta(MetaEvent)
    }

    public var delta: Int
    public var kind: Kind

    public init(delta: Int, kind: Kind) {
        self.delta = delta
        self.kind = kind
    }
}

public enum ChannelMessage: Sendable, Equatable {
    case noteOff(note: Int, velocity: Int)
    case noteOn(note: Int, velocity: Int)
    case polyAftertouch(note: Int, value: Int)
    case controlChange(controller: Int, value: Int)
    case programChange(Int)
    case channelAftertouch(Int)
    /// Signed bend amount, -8192...8191.
    case pitchBend(Int)
}

public enum SystemMessage: Sendable, Equatable {
    case quarterFrame(type: Int, value: Int)
    case songPosition(Int)
    case songSelect(Int)
    case tuneRequest
    case clock
    case start
    case `continue`
    case stop
    case activeSensing
}

public enum MetaEvent: Sendable, Equatable {
    /// Meta events whose payload is text. The raw value is the meta type byte.
    public enum TextKind: UInt8, Sendable, CaseIterable {
        case text = 0x01
        case copyright = 0x02
        case trackName = 0x03
        case instrumentName = 0x04
        case lyric = 0x05
        case marker = 0x06
        case cuePoint = 0x07
        case programName = 0x08
        case deviceName = 0x09
    }

    case sequenceNumber(Int)
    /// Text is kept as raw bytes because MIDI files do not declare an encoding.
    case text(TextKind, [UInt8])
    case channelPrefix(Int)
    case port(Int)
    case endOfTrack
    case tempo(microsecondsPerQuarter: Int)
    case smpteOffset(SMPTEOffset)
    case timeSignature(TimeSignature)
    case keySignature(KeySignature)
    case sequencerSpecific([UInt8])
    case unknown(type: UInt8, data: [UInt8])
}

public struct SMPTEOffset: Sendable, Equatable {
    public var frameRate: Double
    public var hours: Int
    public var minutes: Int
    public var seconds: Int
    public var frames: Int
    public var subframes: Int

    public init(frameRate: Double, hours: Int, minutes: Int, seconds: Int, frames: Int, subframes: Int) {
        self.frameRate = frameRate
        self.hours = hours
        self.minutes = minutes
        self.seconds = seconds
        self.frames = frames
        self.subframes = subframes
    }
}

public struct TimeSignature: Sendable, Equatable {
    public var numerator: Int
    public var denominator: Int
    public var clocksPerClick: Int
    public var notated32ndsPerQuarter: Int

    public init(numerator: Int, denominator: Int, clocksPerClick: Int, notated32ndsPerQuarter: Int) {
        self.numerator = numerator
        self.denominator = denominator
        self.clocksPerClick = clocksPerClick
        self.notated32ndsPerQuarter = notated32ndsPerQuarter
    }
}

public struct KeySignature: Sendable, Equatable {
    /// Number of sharps (positive) or flats (negative), -7...7.
    public let sharps: Int
    public let isMinor: Bool

    /// Returns nil when the key is outside the range the MIDI spec defines.
    public init?(sharps: Int, isMinor: Bool) {
        guard (-7...7).contains(sharps) else { return nil }
        self.sharps = sharps
        self.isMinor = isMinor
    }

    public static let cMajor = KeySignature(sharps: 0, isMinor: false)!

    private static let majorNames = [
        "Cb", "Gb", "Db", "Ab", "Eb", "Bb", "F", "C", "G", "D", "A", "E", "B", "F#", "C#",
    ]
    private static let minorNames = [
        "Abm", "Ebm", "Bbm", "Fm", "Cm", "Gm", "Dm", "Am", "Em", "Bm", "F#m", "C#m", "G#m", "D#m", "A#m",
    ]

    /// Short name such as "C", "F#m" or "Bb".
    public var name: String {
        (isMinor ? Self.minorNames : Self.majorNames)[sharps + 7]
    }
}
