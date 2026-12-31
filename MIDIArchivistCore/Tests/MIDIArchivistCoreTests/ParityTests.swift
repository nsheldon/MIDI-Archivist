import CryptoKit
import Foundation
import Testing
import MIDIArchivistCore

private let referencePath = ProcessInfo.processInfo.environment["MIDI_PARITY_REFERENCE"]

/// Compares the parser with output exported by Tools/export_mido_reference.py.
/// Skipped unless MIDI_PARITY_REFERENCE names that file.
@Suite struct ParityTests {
    private struct Reference: Decodable, Sendable {
        struct Track: Decodable, Sendable { let events: Int; let sha256: String }
        let path: String
        let error: String?
        let format, division: Int?
        let clipped, smpte, trimmed, key, capped: Bool?
        let duration: Double?
        let tracks: [Track]?
    }

    @Test(.enabled(if: referencePath != nil)) func matchesMido() async throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: referencePath!))
        let references = try JSONDecoder().decode([Reference].self, from: data)
        #expect(!references.isEmpty)

        let differences = await withTaskGroup(of: [String].self) { group in
            for reference in references {
                group.addTask { Self.compare(reference).map { "\(reference.path): \($0)" } }
            }
            return await group.reduce(into: []) { $0 += $1 }
        }
        print("Compared \(references.count) files, \(differences.count) differences")
        for difference in differences.sorted() { Issue.record("\(difference)") }
    }

    private static func compare(_ reference: Reference) -> [String] {
        let file: MIDIFile
        do {
            file = try MIDIFile(contentsOf: URL(fileURLWithPath: reference.path))
        } catch {
            return reference.error == nil ? ["Swift could not open it: \(error)"] : []
        }
        if let error = reference.error { return ["only Swift opened it; Python said: \(error)"] }

        var result: [String] = []
        func check<T: Equatable>(_ name: String, _ swift: T, _ python: T?) {
            if swift != python { result.append("\(name): Swift \(swift), Python \(String(describing: python))") }
        }
        let division = switch file.timing {
        case .ticksPerQuarter(let ticks): ticks
        case .smpte(let fps, let ticks): -fps * 256 + ticks
        }
        check("format", file.format, reference.format)
        check("division", division, reference.division)
        check("clipped", file.repairs.contains(.clampedDataBytes), reference.clipped)
        check("smpte", file.repairs.contains(.defaultedSMPTEFrameRate), reference.smpte)
        check("trimmed", file.repairs.contains(.trimmedTrackChunks), reference.trimmed)
        check("key", file.repairs.contains(.replacedKeySignature), reference.key)
        if let duration = reference.duration {
            check("capped", file.hasOversizedDeltas, reference.capped)
            if abs(file.duration - duration) > 1e-6 { check("duration", file.duration, duration) }
        }

        let tracks = reference.tracks ?? []
        check("track count", file.tracks.count, tracks.count)
        for (index, (track, expected)) in zip(file.tracks, tracks).enumerated() {
            check("track \(index) events", track.events.count, expected.events)
            var hasher = SHA256()
            for event in track.events { hasher.update(data: Data(canonicalLine(event).utf8)) }
            let digest = hasher.finalize().map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined()
            if digest != expected.sha256 { result.append("track \(index) contents differ") }
        }
        return result
    }
}

/// Must match `describe` in Tools/export_mido_reference.py.
private func canonicalLine(_ event: MIDIEvent) -> String {
    func hex(_ bytes: [UInt8]) -> String {
        bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined()
    }
    let body: String
    switch event.kind {
    case .channel(let channel, let message):
        switch message {
        case .noteOff(let note, let velocity): body = "note_off \(channel) \(note) \(velocity)"
        case .noteOn(let note, let velocity): body = "note_on \(channel) \(note) \(velocity)"
        case .polyAftertouch(let note, let value): body = "polytouch \(channel) \(note) \(value)"
        case .controlChange(let controller, let value): body = "control_change \(channel) \(controller) \(value)"
        case .programChange(let program): body = "program_change \(channel) \(program)"
        case .channelAftertouch(let value): body = "aftertouch \(channel) \(value)"
        case .pitchBend(let value): body = "pitchwheel \(channel) \(value)"
        }
    case .system(let message):
        switch message {
        case .quarterFrame(let type, let value): body = "quarter_frame \(type) \(value)"
        case .songPosition(let position): body = "songpos \(position)"
        case .songSelect(let song): body = "song_select \(song)"
        case .tuneRequest: body = "tune_request"
        case .clock: body = "clock"
        case .start: body = "start"
        case .continue: body = "continue"
        case .stop: body = "stop"
        case .activeSensing: body = "active_sensing"
        }
    case .sysEx(let data): body = "sysex \(hex(data))"
    case .meta(let meta):
        switch meta {
        case .sequenceNumber(let number): body = "sequence_number \(number)"
        case .text(let kind, let bytes): body = "text \(kind.rawValue) \(hex(bytes))"
        case .channelPrefix(let channel): body = "channel_prefix \(channel)"
        case .port(let port): body = "midi_port \(port)"
        case .endOfTrack: body = "end_of_track"
        case .tempo(let tempo): body = "set_tempo \(tempo)"
        case .smpteOffset(let o):
            body = "smpte_offset \(Int((o.frameRate * 100).rounded())) \(o.hours) \(o.minutes) \(o.seconds) \(o.frames) \(o.subframes)"
        case .timeSignature(let t):
            body = "time_signature \(t.numerator) \(t.denominator) \(t.clocksPerClick) \(t.notated32ndsPerQuarter)"
        case .keySignature(let key): body = "key_signature \(key.name)"
        case .sequencerSpecific(let data): body = "sequencer_specific \(hex(data))"
        case .unknown(let type, let data): body = "unknown \(type) \(hex(data))"
        }
    }
    return "\(event.delta) \(body)\n"
}
