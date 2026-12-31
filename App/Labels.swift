import Foundation
import MIDIArchivistCore

// How core values read in the interface.

extension MIDIFile.Timing {
    var label: String {
        switch self {
        case .ticksPerQuarter(let ticks): "\(ticks) ticks per quarter note"
        case .smpte(let fps, let ticks): "SMPTE, \(fps) fps, \(ticks) ticks per frame"
        }
    }
}

extension FileAnalysis.Warning {
    var label: String {
        switch self {
        case .repaired(.clampedDataBytes): "Out-of-range data bytes were clipped to the valid range."
        case .repaired(.defaultedSMPTEFrameRate): "An unrecognized SMPTE frame rate was read as 24 fps."
        case .repaired(.trimmedTrackChunks): "Malformed track data was trimmed or dropped."
        case .repaired(.replacedKeySignature): "An invalid key signature was replaced."
        case .oversizedDelta: "A delta time is longer than MIDI allows, so it was shortened when working out the length."
        case .invalidTimeSignature: "A time signature has no 32nd notes per quarter note, so 8 is assumed."
        }
    }
}

extension Int {
    /// Reads microseconds per quarter note as a tempo.
    var tempoLabel: String {
        guard self > 0 else { return "0 \u{00B5}s per beat" }
        return (60_000_000 / Double(self)).formatted(.number.precision(.fractionLength(0...2))) + " BPM"
    }
}

extension TimeSignature {
    var label: String { "\(numerator)/\(denominator)" }
}

extension KeySignature {
    var label: String { isMinor ? "\(name.dropLast()) minor" : "\(name) major" }
}

extension SMPTEOffset {
    var label: String {
        String(format: "%02d:%02d:%02d:%02d.%02d", hours, minutes, seconds, frames, subframes)
            + " at \(frameRate.formatted()) fps"
    }
}

extension ProgramChange {
    /// Adds the port for files that use more than one.
    func channelLabel(showsPort: Bool) -> String { showsPort ? "\(channel) (port \(port))" : "\(channel)" }
}
