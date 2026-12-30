import Foundation


/// A value sent to a registered (RPN) or non-registered (NRPN) parameter. A file does this with
/// control changes: one pair chooses the parameter, and data entry then sets it.
public struct ParameterChange: Sendable, Equatable {
    public enum Parameter: Sendable, Hashable {
        case registered(msb: UInt8, lsb: UInt8)
        case nonRegistered(msb: UInt8, lsb: UInt8)
        /// There is a value, but the file hasn't chosen a parameter for it.
        case none
    }

    public enum Value: Sendable, Equatable {
        /// Either half can be missing.
        case data(msb: UInt8?, lsb: UInt8?)
        /// Data increment or decrement.
        case step(Int)
    }

    public var port: Int
    /// 1-16.
    public var channel: Int
    public var parameter: Parameter
    public var value: Value

    /// All changes in playing order. Both halves of a value count as one change.
    static func all(in file: MIDIFile) -> [Timed<ParameterChange>] {
        struct Selection {
            var registered: (msb: UInt8?, lsb: UInt8?) = (nil, nil)
            var nonRegistered: (msb: UInt8?, lsb: UInt8?) = (nil, nil)
            var isRegistered = true
            /// Index of the change that the other half of a value would complete.
            var latest: Int?

            var parameter: Parameter {
                guard case (let msb?, let lsb?) = isRegistered ? registered : nonRegistered,
                      (msb, lsb) != (127, 127) else { return .none }
                return isRegistered ? .registered(msb: msb, lsb: lsb) : .nonRegistered(msb: msb, lsb: lsb)
            }
        }
        var selections: [Part: Selection] = [:]
        var changes: [Timed<ParameterChange>] = []

        for event in file.eventsInPlayingOrder() {
            guard case .channel(let channel, .controlChange(let controller, let value)) = event.kind,
                  [6, 38].contains(controller) || (96...101).contains(controller) || controller == 121 else { continue }
            let part = Part(port: event.port, channel: channel + 1), byte = UInt8(value & 0x7F)
            var selection = selections[part, default: Selection()]
            defer { selections[part] = selection }

            func add(_ value: Value) {
                selection.latest = changes.count
                changes.append(Timed(track: event.track, tick: event.tick, value: ParameterChange(
                    port: part.port, channel: part.channel, parameter: selection.parameter, value: value)))
            }
            switch controller {
            case 6, 38:
                if let latest = selection.latest, case .data(let msb, let lsb) = changes[latest].value.value,
                   (controller == 6 ? msb : lsb) == nil {
                    changes[latest].value.value = controller == 6 ? .data(msb: byte, lsb: lsb) : .data(msb: msb, lsb: byte)
                } else {
                    add(controller == 6 ? .data(msb: byte, lsb: nil) : .data(msb: nil, lsb: byte))
                }
            case 96: add(.step(1))
            case 97: add(.step(-1))
            case 98: selection.nonRegistered.lsb = byte
            case 99: selection.nonRegistered.msb = byte
            case 100: selection.registered.lsb = byte
            case 101: selection.registered.msb = byte
            // Reset All Controllers also clears the choice of parameter.
            default: selection = Selection()
            }
            if controller >= 98 {
                selection.latest = nil
                if controller < 121 { selection.isRegistered = controller >= 100 }
            }
        }
        return changes
    }
}

// MARK: - Descriptions

extension ParameterChange {
    public var category: String {
        switch parameter {
        case .registered: "RPN"
        case .nonRegistered: "NRPN"
        case .none: "Data Entry"
        }
    }

    /// What the change does, such as "Pitch Bend Sensitivity = 12 semitones". The meaning
    /// of an NRPN depends on the standard.
    public func meaning(standard: MIDIStandard?) -> String {
        switch parameter {
        case .none: return "No parameter is selected"
        case .registered(let msb, let lsb):
            guard let name = SysExCatalog.shared.name(.rpn, [msb, lsb]) else {
                return "Unknown parameter \(msb):\(lsb) = \(rawValue)"
            }
            return "\(name) = \(registeredValue(msb, lsb) ?? rawValue)"
        case .nonRegistered(let msb, let lsb):
            guard let name = nonRegisteredName(msb, lsb, standard) else {
                return "Unknown parameter \(msb):\(lsb) = \(rawValue)"
            }
            guard case .data(let value?, _) = value else { return "\(name) = \(rawValue)" }
            // Drum levels and sends are plain amounts. The other settings are offsets from 64.
            return "\(name) = " + (msb == 0x1C ? Self.pan(value) : [0x1A, 0x1D, 0x1E, 0x1F].contains(msb) ? "\(value)"
                : name.hasSuffix("Frequency") ? "\(value)" : Self.signed(Int(value) - 64))
        }
    }

    /// The control changes that make this change.
    public var controlChanges: String {
        var parts: [String] = switch parameter {
        case .registered(let msb, let lsb): ["CC101=\(msb)", "CC100=\(lsb)"]
        case .nonRegistered(let msb, let lsb): ["CC99=\(msb)", "CC98=\(lsb)"]
        case .none: []
        }
        switch value {
        case .data(let msb, let lsb): parts += [msb.map { "CC6=\($0)" }, lsb.map { "CC38=\($0)" }].compactMap(\.self)
        case .step(let step): parts.append(step > 0 ? "CC96" : "CC97")
        }
        return parts.joined(separator: " ")
    }

    private func nonRegisteredName(_ msb: UInt8, _ lsb: UInt8, _ standard: MIDIStandard?) -> String? {
        let gs = SysExCatalog.shared.name(.nrpnGS, [msb, lsb]), xg = SysExCatalog.shared.name(.nrpnXG, [msb, lsb])
        // GS and XG agree on most numbers. Without either standard, use only those.
        guard let name = standard == .gs ? gs : standard == .xg ? xg : gs == xg ? gs : nil else { return nil }
        return msb >= 0x14 ? "\(name), \(MIDINames.note(Int(lsb)))" : name
    }

    private var rawValue: String {
        switch value {
        case .data(let msb?, let lsb?): "\(msb):\(lsb)"
        case .data(let msb, let lsb): msb.map { "\($0)" } ?? lsb.map { "fine \($0)" } ?? ""
        case .step(let step): step > 0 ? "up 1" : "down 1"
        }
    }

    private func registeredValue(_ msb: UInt8, _ lsb: UInt8) -> String? {
        guard msb == 0, case .data(let high?, let low) = value else { return nil }
        switch lsb {
        case 0:
            return "\(high) semitone\(high == 1 ? "" : "s")" + (low ?? 0 == 0 ? "" : " and \(low!) cents")
        case 1:
            return Self.cents(Double(Int(high) << 7 + Int(low ?? 0) - 8192) * 100 / 8192)
        case 2: return "\(Self.signed(Int(high) - 64)) semitones"
        case 6: return high == 0 ? "Off" : "\(high) member channel\(high == 1 ? "" : "s")"
        default: return nil
        }
    }

    static func signed(_ value: Int) -> String { value > 0 ? "+\(value)" : "\(value)" }

    static func cents(_ value: Double) -> String {
        "\(value > 0 ? "+" : "")\(value.formatted(.number.precision(.fractionLength(0...1)))) cents"
    }

    private static func pan(_ value: UInt8) -> String {
        switch value {
        case 0: "Random"
        case 64: "Center"
        case ..<64: "Left \(64 - value)"
        default: "Right \(value - 64)"
        }
    }
}
