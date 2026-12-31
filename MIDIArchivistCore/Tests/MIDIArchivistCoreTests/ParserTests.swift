import Foundation
import Testing
import MIDIArchivistCore

/// Builds a file from raw track bodies.
private func smf(format: Int = 1, division: [UInt8] = [0x01, 0xE0], trackCount: Int? = nil,
                 tracks: [[UInt8]]) -> Data {
    var bytes = Array("MThd".utf8) + [0, 0, 0, 6, 0, UInt8(format), 0, UInt8(trackCount ?? tracks.count)] + division
    for track in tracks { bytes += chunk(track) }
    return Data(bytes)
}

private func chunk(_ body: [UInt8], declaredLength: Int? = nil) -> [UInt8] {
    let length = declaredLength ?? body.count
    return Array("MTrk".utf8) + [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: length >> $0) } + body
}

private let endOfTrack: [UInt8] = [0x00, 0xFF, 0x2F, 0x00]

private func kinds(_ track: [UInt8]) throws -> [MIDIEvent.Kind] {
    try MIDIFile(data: smf(tracks: [track + endOfTrack])).tracks[0].events.dropLast().map(\.kind)
}

@Suite struct EventParsing {
    @Test func channelMessages() throws {
        #expect(try kinds([
            0, 0x90, 60, 100, 0, 0x81, 61, 1, 0, 0xA2, 62, 2, 0, 0xB3, 7, 127,
            0, 0xC4, 5, 0, 0xD5, 6, 0, 0xE6, 0, 0x40, 0, 0xE6, 0, 0, 0, 0xE6, 0x7F, 0x7F,
        ]) == [
            .channel(0, .noteOn(note: 60, velocity: 100)),
            .channel(1, .noteOff(note: 61, velocity: 1)),
            .channel(2, .polyAftertouch(note: 62, value: 2)),
            .channel(3, .controlChange(controller: 7, value: 127)),
            .channel(4, .programChange(5)),
            .channel(5, .channelAftertouch(6)),
            .channel(6, .pitchBend(0)),
            .channel(6, .pitchBend(-8192)),
            .channel(6, .pitchBend(8191)),
        ])
    }

    @Test func runningStatusSurvivesMetaEvents() throws {
        #expect(try kinds([0, 0x90, 60, 1, 0, 61, 2, 0, 0xFF, 0x01, 1, 0x41, 0, 62, 3]) == [
            .channel(0, .noteOn(note: 60, velocity: 1)),
            .channel(0, .noteOn(note: 61, velocity: 2)),
            .meta(.text(.text, [0x41])),
            .channel(0, .noteOn(note: 62, velocity: 3)),
        ])
    }

    @Test func sysExIsStrippedOfFraming() throws {
        #expect(try kinds([0, 0xF0, 5, 0x7E, 0x7F, 0x09, 0x01, 0xF7]) == [.sysEx([0x7E, 0x7F, 0x09, 0x01])])
    }

    @Test func metaEvents() throws {
        #expect(try kinds([
            0, 0xFF, 0x51, 3, 0x07, 0xA1, 0x20,
            0, 0xFF, 0x58, 4, 6, 3, 24, 8,
            0, 0xFF, 0x59, 2, 0xFD, 1,
            0, 0xFF, 0x54, 5, 0x61, 2, 3, 4, 5,
            0, 0xFF, 0x08, 2, 0x48, 0x69,
            0, 0xFF, 0x21, 1, 2,
            0, 0xFF, 0x60, 1, 9,
        ]) == [
            .meta(.tempo(microsecondsPerQuarter: 500_000)),
            .meta(.timeSignature(TimeSignature(numerator: 6, denominator: 8, clocksPerClick: 24, notated32ndsPerQuarter: 8))),
            .meta(.keySignature(KeySignature(sharps: -3, isMinor: true)!)),
            .meta(.smpteOffset(SMPTEOffset(frameRate: 30, hours: 1, minutes: 2, seconds: 3, frames: 4, subframes: 5))),
            .meta(.text(.programName, [0x48, 0x69])),
            .meta(.port(2)),
            .meta(.unknown(type: 0x60, data: [9])),
        ])
    }

    @Test func keyNames() {
        #expect(KeySignature(sharps: -7, isMinor: false)?.name == "Cb")
        #expect(KeySignature(sharps: 7, isMinor: true)?.name == "A#m")
        #expect(KeySignature.cMajor.name == "C")
        #expect(KeySignature(sharps: 8, isMinor: false) == nil)
    }
}

@Suite struct Repairs {
    @Test func outOfRangeDataIsClamped() throws {
        let file = try MIDIFile(data: smf(tracks: [[0, 0x90, 60, 200] + endOfTrack]))
        #expect(file.tracks[0].events[0].kind == .channel(0, .noteOn(note: 60, velocity: 127)))
        #expect(file.repairs == [.clampedDataBytes])
    }

    @Test func invalidKeySignatureAndFrameRate() throws {
        let file = try MIDIFile(data: smf(tracks: [
            [0, 0xFF, 0x59, 2, 1, 0xFF, 0, 0xFF, 0x54, 5, 0xE0, 0, 0, 0, 0] + endOfTrack,
        ]))
        #expect(file.tracks[0].events[0].kind == .meta(.keySignature(KeySignature(sharps: 1, isMinor: false)!)))
        #expect(file.repairs == [.replacedKeySignature, .defaultedSMPTEFrameRate])
    }

    @Test func trailingBytesAfterEndOfTrack() throws {
        let note: [UInt8] = [0, 0x90, 60, 100]
        let file = try MIDIFile(data: smf(tracks: [note + endOfTrack + [0x00], note + endOfTrack]))
        #expect(file.tracks.map(\.events.count) == [2, 2])
        #expect(file.repairs == [.trimmedTrackChunks])
    }

    @Test func truncatedLastTrack() throws {
        let good: [UInt8] = [0, 0x90, 60, 100] + endOfTrack
        // Cut after an End of Track marker: the track is kept.
        let kept = smf(trackCount: 2, tracks: [good]) + chunk(good, declaredLength: 500)
        #expect(try MIDIFile(data: kept).tracks.count == 2)
        // Cut with no marker: the track is dropped.
        let dropped = smf(trackCount: 2, tracks: [good]) + chunk([0, 0x90, 60], declaredLength: 500)
        let file = try MIDIFile(data: dropped)
        #expect(file.tracks.count == 1)
        #expect(file.repairs == [.trimmedTrackChunks])
    }
}

@Suite struct Failures {
    @Test func rejectsInvalidInput() {
        #expect(throws: MIDIFileError.missingHeader) { try MIDIFile(data: Data("RIFF....".utf8)) }
        #expect(throws: MIDIFileError.missingHeader) { try MIDIFile(data: Data()) }
        #expect(throws: MIDIFileError.unexpectedEndOfFile) { try MIDIFile(data: Data("MThd".utf8)) }
        #expect(throws: MIDIFileError.tooLarge(bytes: MIDIFile.maximumFileSize + 1)) {
            try MIDIFile(data: Data(count: MIDIFile.maximumFileSize + 1))
        }
        #expect(throws: MIDIFileError.runningStatusWithoutStatus) {
            try MIDIFile(data: smf(tracks: [[0, 60, 100] + endOfTrack]))
        }
        #expect(throws: MIDIFileError.undefinedStatus(0xF4)) {
            try MIDIFile(data: smf(tracks: [[0, 0xF4] + endOfTrack]))
        }
        #expect(throws: MIDIFileError.malformedMetaEvent(type: 0x51)) {
            try MIDIFile(data: smf(tracks: [[0, 0xFF, 0x51, 1, 0] + endOfTrack]))
        }
    }

    /// Damaged input may be rejected but must never crash.
    @Test func survivesRandomDamage() {
        var generator = SplitMix(state: 42)
        let base = [UInt8](smf(tracks: [
            [0, 0x90, 60, 100, 0x83, 0x60, 60, 0, 0, 0xF0, 3, 1, 2, 0xF7, 0, 0xFF, 0x58, 4, 4, 2, 24, 8] + endOfTrack,
            [0, 0xFF, 0x51, 3, 7, 0xA1, 0x20, 0, 0xE0, 1, 2] + endOfTrack,
        ]))
        for _ in 0..<50_000 {
            var bytes = base
            for _ in 0..<Int.random(in: 1...4, using: &generator) {
                bytes[Int.random(in: 4..<bytes.count, using: &generator)] = .random(in: 0...255, using: &generator)
            }
            if Bool.random(using: &generator) { bytes.removeLast(Int.random(in: 0..<bytes.count, using: &generator)) }
            _ = try? MIDIFile(data: Data(bytes)).duration
        }
    }
}

@Suite struct Durations {
    private let tempo250: [UInt8] = [0xFF, 0x51, 3, 0x03, 0xD0, 0x90]  // 250,000 us per quarter

    @Test func defaultTempo() throws {
        // 960 ticks at 480 per quarter and 120 BPM
        #expect(try MIDIFile(data: smf(tracks: [[0x87, 0x40, 0x90, 60, 0] + endOfTrack])).duration == 1)
    }

    @Test func tempoChangeInAnotherTrack() throws {
        let file = try MIDIFile(data: smf(tracks: [
            [0x83, 0x60] + tempo250 + endOfTrack,
            [0x87, 0x40, 0x90, 60, 0] + endOfTrack,
        ]))
        #expect(file.duration == 0.75)
    }

    @Test func smpteTimingIgnoresTempo() throws {
        // 25 fps x 40 ticks per frame = 1000 ticks per second
        let file = try MIDIFile(data: smf(division: [0xE7, 40], tracks: [[0] + tempo250 + [0x8F, 0x50, 0x80, 60, 0] + endOfTrack]))
        #expect(file.timing == .smpte(framesPerSecond: 25, ticksPerFrame: 40))
        #expect(file.duration == 2)
    }

    @Test func unknownMetaEventsKeepTheirDelta() throws {
        #expect(try MIDIFile(data: smf(tracks: [[0x87, 0x40, 0xFF, 0x60, 0] + endOfTrack])).duration == 1)
    }

    @Test func oversizedDeltaDoesNotSetTheLength() throws {
        let file = try MIDIFile(data: smf(tracks: [
            [0x87, 0x40, 0x90, 60, 0] + endOfTrack,
            [0x90, 0x80, 0x80, 0x80, 0x00, 0x90, 60, 0] + endOfTrack,
        ]))
        #expect(file.hasOversizedDeltas)
        #expect(file.duration == 1)
    }

    @Test func degenerateFiles() throws {
        #expect(try MIDIFile(data: smf(tracks: [])).duration == 0)
        #expect(try MIDIFile(data: smf(division: [0, 0], tracks: [[0x87, 0x40, 0x90, 60, 0] + endOfTrack])).duration == 0)
    }
}

/// Repeatable random numbers.
struct SplitMix: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
