/// Reads the bytes of a Standard MIDI File.
///
/// Acceptance rules follow the mido library, which the original Python app,
/// MIDI File Examiner, uses, so that the same files open with the same contents.
struct MIDIFileParser {
    private static let maximumEventLength = 1_000_000
    /// Variable-length values are capped here. This is far above the spec
    /// maximum but low enough that summing a whole file cannot overflow.
    static let variableLengthCap = 1 << 40

    private let bytes: [UInt8]
    private var position = 0
    private var repairs: Set<MIDIFile.Repair> = []

    private init(_ bytes: [UInt8]) {
        self.bytes = bytes
    }

    static func parse(_ bytes: [UInt8]) throws -> MIDIFile {
        var parser = MIDIFileParser(bytes)
        return try parser.parseFile()
    }

    // MARK: Chunks

    private mutating func parseFile() throws -> MIDIFile {
        let (name, size) = try readChunkHeader()
        guard name == Array("MThd".utf8) else { throw MIDIFileError.missingHeader }
        guard size >= 6, bytes.count - position >= 6 else { throw MIDIFileError.unexpectedEndOfFile }

        let format = int16(at: position)
        let trackCount = int16(at: position + 2)
        let division = int16(at: position + 4)
        position = min(position + size, bytes.count)

        let timing: MIDIFile.Timing = division < 0
            ? .smpte(framesPerSecond: -(division >> 8), ticksPerFrame: division & 0xFF)
            : .ticksPerQuarter(division)

        var tracks: [MIDITrack] = []
        for _ in 0..<max(trackCount, 0) {
            tracks.append(try readTrack())
        }
        return MIDIFile(format: format, timing: timing, tracks: tracks, repairs: repairs)
    }

    private mutating func readTrack() throws -> MIDITrack {
        let (name, size) = try readChunkHeader()
        guard name == Array("MTrk".utf8) else { throw MIDIFileError.missingTrackHeader }

        let end = position + size
        var events: [MIDIEvent] = []
        var lastStatus: UInt8?

        // An event that runs past `end` keeps reading to the end of the file
        // and fails there, which is what triggers TrackChunkRepair.
        while position != end {
            let delta = try readVariableLength()
            var status = try readByte()
            var firstDataByte: UInt8?

            if status < 0x80 {
                guard let last = lastStatus else { throw MIDIFileError.runningStatusWithoutStatus }
                firstDataByte = status
                status = last
            } else if status != 0xFF {
                lastStatus = status
            }

            let kind: MIDIEvent.Kind
            switch status {
            case 0xFF:
                kind = .meta(try readMetaEvent())
            case 0xF0, 0xF7:
                kind = .sysEx(try readSysEx())
            default:
                kind = try readMessage(status: status, firstDataByte: firstDataByte)
            }
            events.append(MIDIEvent(delta: delta, kind: kind))
        }
        return MIDITrack(events: events)
    }

    // MARK: Events

    private mutating func readSysEx() throws -> [UInt8] {
        var data = try readBytes(try readVariableLength())[...]
        if data.first == 0xF0 { data = data.dropFirst() }
        if data.last == 0xF7 { data = data.dropLast() }
        return data.map { clamp($0) }
    }

    private mutating func readMessage(status: UInt8, firstDataByte: UInt8?) throws -> MIDIEvent.Kind {
        let dataLength: Int
        switch status {
        case 0x80...0xBF, 0xE0...0xEF, 0xF2: dataLength = 2
        case 0xC0...0xDF, 0xF1, 0xF3: dataLength = 1
        case 0xF6, 0xF8, 0xFA, 0xFB, 0xFC, 0xFE: dataLength = 0
        default: throw MIDIFileError.undefinedStatus(status)
        }

        var data = firstDataByte.map { [$0] } ?? []
        // Running status after a message that takes no data is not meaningful.
        guard data.count <= dataLength else { throw MIDIFileError.runningStatusWithoutStatus }
        data += try readBytes(dataLength - data.count)

        let first = data.count > 0 ? Int(clamp(data[0])) : 0
        let second = data.count > 1 ? Int(clamp(data[1])) : 0
        let channel = Int(status & 0x0F)

        switch status {
        case 0x80...0x8F: return .channel(channel, .noteOff(note: first, velocity: second))
        case 0x90...0x9F: return .channel(channel, .noteOn(note: first, velocity: second))
        case 0xA0...0xAF: return .channel(channel, .polyAftertouch(note: first, value: second))
        case 0xB0...0xBF: return .channel(channel, .controlChange(controller: first, value: second))
        case 0xC0...0xCF: return .channel(channel, .programChange(first))
        case 0xD0...0xDF: return .channel(channel, .channelAftertouch(first))
        case 0xE0...0xEF: return .channel(channel, .pitchBend((first | second << 7) - 8192))
        case 0xF1: return .system(.quarterFrame(type: first >> 4, value: first & 0x0F))
        case 0xF2: return .system(.songPosition(first | second << 7))
        case 0xF3: return .system(.songSelect(first))
        case 0xF6: return .system(.tuneRequest)
        case 0xF8: return .system(.clock)
        case 0xFA: return .system(.start)
        case 0xFB: return .system(.continue)
        case 0xFC: return .system(.stop)
        default: return .system(.activeSensing)
        }
    }

    private mutating func readMetaEvent() throws -> MetaEvent {
        let type = try readByte()
        let data = try readBytes(try readVariableLength())

        func require(_ condition: Bool) throws {
            if !condition { throw MIDIFileError.malformedMetaEvent(type: type) }
        }

        if let kind = MetaEvent.TextKind(rawValue: type) { return .text(kind, data) }

        switch type {
        case 0x00:
            if data.isEmpty { return .sequenceNumber(0) }
            try require(data.count >= 2)
            return .sequenceNumber(Int(data[0]) << 8 | Int(data[1]))
        case 0x20:
            try require(data.count >= 1)
            return .channelPrefix(Int(data[0]))
        case 0x21:
            return .port(data.first.map { Int($0) } ?? 0)
        case 0x2F:
            return .endOfTrack
        case 0x51:
            try require(data.count >= 3)
            return .tempo(microsecondsPerQuarter: Int(data[0]) << 16 | Int(data[1]) << 8 | Int(data[2]))
        case 0x54:
            try require(data.count >= 5 && data[1] < 60 && data[2] < 60 && data[4] < 100)
            let rates = [24, 25, 29.97, 30]
            let code = Int(data[0] >> 5)
            if code >= rates.count { repairs.insert(.defaultedSMPTEFrameRate) }
            return .smpteOffset(SMPTEOffset(
                frameRate: code < rates.count ? rates[code] : 24,
                hours: Int(data[0] & 0x1F), minutes: Int(data[1]), seconds: Int(data[2]),
                frames: Int(data[3]), subframes: Int(data[4])))
        case 0x58:
            try require(data.count >= 4 && data[1] < 32)
            return .timeSignature(TimeSignature(
                numerator: Int(data[0]), denominator: 1 << Int(data[1]),
                clocksPerClick: Int(data[2]), notated32ndsPerQuarter: Int(data[3])))
        case 0x59:
            try require(data.count >= 2)
            let sharps = Int(Int8(bitPattern: data[0]))
            if data[1] <= 1, let key = KeySignature(sharps: sharps, isMinor: data[1] == 1) {
                return .keySignature(key)
            }
            repairs.insert(.replacedKeySignature)
            return .keySignature(KeySignature(sharps: sharps, isMinor: false) ?? .cMajor)
        case 0x7F:
            return .sequencerSpecific(data)
        default:
            return .unknown(type: type, data: data)
        }
    }

    // MARK: Primitives

    private mutating func clamp(_ byte: UInt8) -> UInt8 {
        if byte > 127 {
            repairs.insert(.clampedDataBytes)
            return 127
        }
        return byte
    }

    private func int16(at offset: Int) -> Int {
        Int(Int16(bitPattern: UInt16(bytes[offset]) << 8 | UInt16(bytes[offset + 1])))
    }

    private mutating func readChunkHeader() throws -> (name: [UInt8], size: Int) {
        let header = try readBytes(8)
        return (Array(header[0..<4]), header[4..<8].reduce(0) { $0 << 8 | Int($1) })
    }

    private mutating func readByte() throws -> UInt8 {
        guard position < bytes.count else { throw MIDIFileError.unexpectedEndOfFile }
        defer { position += 1 }
        return bytes[position]
    }

    private mutating func readBytes(_ count: Int) throws -> [UInt8] {
        guard count <= Self.maximumEventLength else { throw MIDIFileError.eventTooLong(count) }
        guard count <= bytes.count - position else { throw MIDIFileError.unexpectedEndOfFile }
        defer { position += count }
        return Array(bytes[position..<position + count])
    }

    private mutating func readVariableLength() throws -> Int {
        var value = 0
        while true {
            let byte = try readByte()
            value = min(value << 7 | Int(byte & 0x7F), Self.variableLengthCap)
            if byte < 0x80 { return value }
        }
    }
}
