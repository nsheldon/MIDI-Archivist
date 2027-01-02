import Foundation

public struct MIDITrack: Sendable, Equatable {
    public var events: [MIDIEvent]

    public init(events: [MIDIEvent]) {
        self.events = events
    }

    /// Track name from the last track-name meta event, as raw bytes.
    public var nameBytes: [UInt8]? {
        for event in events.reversed() {
            if case .meta(.text(.trackName, let bytes)) = event.kind { return bytes }
        }
        return nil
    }
}

/// A parsed Standard MIDI File.
public struct MIDIFile: Sendable, Equatable {
    public enum Timing: Sendable, Equatable {
        case ticksPerQuarter(Int)
        case smpte(framesPerSecond: Int, ticksPerFrame: Int)
    }

    /// Problems that were worked around so that a damaged file could be read.
    public enum Repair: Sendable, Hashable, CaseIterable {
        /// Data bytes above 127 were clamped to 127.
        case clampedDataBytes
        /// An unrecognized SMPTE frame-rate code was read as 24 fps.
        case defaultedSMPTEFrameRate
        /// Track chunks with trailing bytes or missing data were trimmed or dropped.
        case trimmedTrackChunks
        /// A key signature with an invalid mode or key was replaced.
        case replacedKeySignature
    }

    /// Files larger than this are refused.
    public static let maximumFileSize = 5 * 1024 * 1024

    /// Largest delta time the MIDI specification allows.
    public static let maximumDelta = 0x0FFF_FFFF

    public let format: Int
    public let timing: Timing
    public let tracks: [MIDITrack]
    public let repairs: Set<Repair>

    init(format: Int, timing: Timing, tracks: [MIDITrack], repairs: Set<Repair>) {
        self.format = format
        self.timing = timing
        self.tracks = tracks
        self.repairs = repairs
    }

    public init(contentsOf url: URL) throws { try self.init(data: Self.contents(of: url)) }

    public static func contents(of url: URL) throws -> Data {
        // Check the size first so an oversized file is never read into memory.
        if let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize { try checkSize(size) }
        return try Data(contentsOf: url)
    }

    public init(data: Data) throws {
        try Self.checkSize(data.count)
        let bytes = [UInt8](data)
        guard bytes.starts(with: Array("MThd".utf8)) else { throw MIDIFileError.missingHeader }

        do {
            self = try MIDIFileParser.parse(bytes)
        } catch {
            // Damaged track chunks are the most common reason a file cannot be
            // read. Patch them and retry; if that does not help, report the
            // original problem.
            guard let patched = TrackChunkRepair.patch(bytes),
                  let file = try? MIDIFileParser.parse(patched) else { throw error }
            self.init(format: file.format, timing: file.timing, tracks: file.tracks,
                      repairs: file.repairs.union([.trimmedTrackChunks]))
        }
    }

    static func checkSize(_ size: Int) throws {
        if size > maximumFileSize { throw MIDIFileError.tooLarge(bytes: size) }
    }
}

public enum MIDIFileError: Error, Equatable, LocalizedError {
    case tooLarge(bytes: Int)
    case missingHeader
    case unexpectedEndOfFile
    case missingTrackHeader
    case runningStatusWithoutStatus
    case undefinedStatus(UInt8)
    case eventTooLong(Int)
    case malformedMetaEvent(type: UInt8)

    public var errorDescription: String? {
        switch self {
        case .tooLarge(let bytes):
            let megabytes = String(format: "%.1f", Double(bytes) / (1024 * 1024))
            let limit = MIDIFile.maximumFileSize / (1024 * 1024)
            return "File is too large to analyze (\(megabytes) MB). Maximum supported size is \(limit) MB."
        case .missingHeader:
            return "File does not appear to be a valid MIDI file (missing 'MThd' header)."
        case .unexpectedEndOfFile:
            return "Cannot open MIDI file: the file ends before its data is complete."
        case .missingTrackHeader:
            return "Cannot open MIDI file: no MTrk header at start of track."
        case .runningStatusWithoutStatus:
            return "Cannot open MIDI file: a track uses running status before any status byte."
        case .undefinedStatus(let status):
            return "Cannot open MIDI file: invalid status byte 0x\(String(format: "%02X", status))."
        case .eventTooLong(let length):
            return "Cannot open MIDI file: event length \(length) is too large."
        case .malformedMetaEvent(let type):
            return "Cannot open MIDI file: malformed meta event 0xFF 0x\(String(format: "%02X", type))."
        }
    }
}
