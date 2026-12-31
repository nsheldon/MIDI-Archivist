/// The SysEx messages that show which standard a file is for. Payloads exclude F0 and F7.
public enum SysExMessage: Sendable, Equatable {
    case gmOn, gm2On, gs, xg
    case unknown

    public init(_ data: [UInt8]) {
        func has(_ bytes: [UInt8], at index: Int) -> Bool {
            data.count >= index + bytes.count && data[index..<index + bytes.count].elementsEqual(bytes)
        }
        // The byte after the maker is a device ID, which can be anything.
        self = switch data.first {
        case 0x7E where has([0x09, 0x01], at: 2): .gmOn
        case 0x7E where has([0x09, 0x03], at: 2): .gm2On
        case 0x41 where has([0x42], at: 2): .gs
        case 0x43 where has([0x4C], at: 2): .xg
        default: .unknown
        }
    }

    /// The standard that a file with this message is written for.
    public var standard: MIDIStandard? {
        switch self {
        case .gmOn: .gm
        case .gm2On: .gm2
        case .gs: .gs
        case .xg: .xg
        case .unknown: nil
        }
    }

    /// Switches a part between melodic and drums: the GS "Use for Rhythm Part" setting
    /// or the XG "Part Mode" setting. `channel` is the part's default channel, from 1.
    static func drumPart(_ data: [UInt8]) -> (channel: Int, isDrums: Bool)? {
        // 41 dev 42 12 40 1x 15 vv: part 10 is block 0, and parts 1-9 are blocks 1-9.
        if data.count >= 8, data[0] == 0x41, data[2] == 0x42, data[3] == 0x12,
           data[4] == 0x40, data[5] & 0xF0 == 0x10, data[6] == 0x15 {
            return (SysExDescription.gsPart(block: Int(data[5] & 0x0F)), data[7] != 0)
        }
        // 43 1n 4C 08 pp 07 vv
        if data.count >= 7, data[0] == 0x43, data[1] & 0xF0 == 0x10, data[2] == 0x4C,
           data[3] == 0x08, data[4] < 16, data[5] == 0x07 {
            return (Int(data[4]) + 1, data[6] != 0)
        }
        return nil
    }
}
