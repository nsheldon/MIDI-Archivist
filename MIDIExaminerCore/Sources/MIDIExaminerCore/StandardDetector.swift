/// Works out which standard a file is written for.
struct StandardDetector {
    let setup: SoundSetup

    func detect() -> (MIDIStandard?, SoundAnalysis.Basis) {
        // A file can reset several kinds of module. The most capable one wins.
        for standard in [MIDIStandard.xg, .gs, .gm2] where setup.standards.contains(standard) {
            return (standard, .sysEx)
        }
        let kits = Set(setup.programs.filter { $0.channel == 10 && $0.program != 0 }.map(\.program)).sorted()
        let kitList = "\(kits.count == 1 ? "program" : "programs") on channel 10: \(list(kits))"
        if setup.standards.contains(.gm) {
            return kits.isEmpty ? (.gm, .sysEx) : (.gm2, .upgradedFromGM(reason: "GM2-only percussion \(kitList)"))
        }

        if setup.bankSelects.isEmpty && setup.programs.isEmpty {
            return (nil, .unknown(reason: "no SysEx, bank select, or program change messages detected"))
        }
        if setup.bankSelects.allSatisfy({ $0.value == 0 }) {
            if !kits.isEmpty {
                return (.gm2, .assumed(reason: "no reset SysEx found; non-GM percussion \(kitList)"))
            }
            return (.gm, .assumed(reason: "no reset SysEx found; " + (setup.bankSelects.isEmpty
                ? "no bank selects detected" : "all bank selects use GM values")))
        }
        return detectFromBanks()
    }

    private struct Evidence: Hashable, Comparable {
        var channel: Int
        var value: Int
        static func < (a: Self, b: Self) -> Bool { (a.channel, a.value) < (b.channel, b.value) }
    }

    private func detectFromBanks() -> (MIDIStandard?, SoundAnalysis.Basis) {
        let msbs = selects(isMSB: true), lsbs = selects(isMSB: false)

        // XG only: MSB 64-69, and LSB 64-96 in the melodic bank. Other makers use those LSBs with other MSBs.
        let xgVoices = evidence { $0.bank.msb == 0 && 64...96 ~= $0.bank.lsb ? $0.bank.lsb : nil }
        let xg = msbs.filter { 64...69 ~= $0.value }.map { describe("Bank MSB", $0) }
            + xgVoices.map { describe("Bank LSB", $0) }
        if !xg.isEmpty { return assumed(.xg, xg) }

        // GS: MSB is the variation, LSB 1-4 is the sound map, and MSB 126 and 127 are CM-64 sounds.
        let maps = evidence { 1...4 ~= $0.bank.lsb && $0.bank.msb <= 48 ? $0.bank.lsb : nil }
        let cm64 = evidence { $0.channel != 10 && $0.bank.msb >= 126 ? $0.bank.msb : nil }
        let gs = msbs.filter { 1...48 ~= $0.value }.map { describe("Bank MSB", $0) }
            + maps.map { describe("Bank LSB", $0, note: SoundCanvas(rawValue: $0.value)!.name) }
            + cm64.map { describe("Bank MSB", $0, note: $0.value == 126 ? "CM-64 PCM" : "CM-64 LA") }
        let conflicts = nonGSPercussion()
        if !gs.isEmpty && conflicts.isEmpty { return assumed(.gs, gs) }

        if let gm2 = gm2Evidence(msbs) { return assumed(.gm2, gm2) }
        if let xg = xgVoiceEvidence(msbs) { return assumed(.xg, xg) }

        if !gs.isEmpty {
            return (nil, .unknown(reason: "GS bank patterns present but non-GS percussion \(values(conflicts))"))
        }
        if !msbs.isEmpty {
            return (nil, .unknown(reason: "no SysEx detected; unrecognized bank \(values(msbs.map { describe("MSB", $0) }))"))
        }
        return (nil, .unknown(reason: "no SysEx detected; non-standard bank \(values(lsbs.map { describe("LSB", $0) }))"))
    }

    /// GM2 uses MSB 120 for drums and 121 for everything else.
    private func gm2Evidence(_ msbs: [Evidence]) -> [String]? {
        guard !msbs.isEmpty, msbs.allSatisfy({ 120...121 ~= $0.value }) else { return nil }
        return msbs.map { describe("Bank MSB", $0) }
    }

    /// Matches banks that need the voice list to recognize: every bank must hold a real XG voice.
    private func xgVoiceEvidence(_ msbs: [Evidence]) -> [String]? {
        guard msbs.allSatisfy({ 126...127 ~= $0.value }) else { return nil }
        let isXG = setup.programs.allSatisfy { program in
            let isDrumKit = program.channel == 10 || program.bank.msb >= 126
            return (isDrumKit && program.bank.msb == 0)
                || PatchCatalog.shared.xgModule(for: program.program, bank: program.bank, isDrumKit: isDrumKit) != nil
        }
        let kits = evidence { $0.channel == 10 && $0.bank.msb >= 126 ? $0.bank.msb : nil }
        let voices = evidence { $0.channel != 10 && $0.bank.msb == 0 && $0.bank.lsb > 4 ? $0.bank.lsb : nil }
        guard isXG, !(kits.isEmpty && voices.isEmpty) else { return nil }
        return kits.map { describe("Bank MSB", $0) } + voices.map { describe("Bank LSB", $0) }
    }

    /// Channel 10 settings that a GS file wouldn't have.
    private func nonGSPercussion() -> [String] {
        var found: [String] = []
        for program in setup.programs where program.channel == 10 {
            let problem: String
            if program.bank.msb != 0 {
                problem = "Bank MSB \(program.bank.msb)"
            } else if program.bank.lsb > 4 {
                problem = "Bank LSB \(program.bank.lsb)"
            } else if PatchCatalog.shared.soundCanvas(for: program.program, msb: 0, isDrumKit: true) == nil {
                problem = "PC \(program.program)"
            } else {
                continue
            }
            if !found.contains(problem + " on channel 10") { found.append(problem + " on channel 10") }
        }
        return found
    }

    private func selects(isMSB: Bool) -> [Evidence] {
        Set(setup.bankSelects.filter { $0.isMSB == isMSB && $0.value != 0 }
            .map { Evidence(channel: $0.channel, value: $0.value) }).sorted()
    }

    private func evidence(_ value: (ProgramChange) -> Int?) -> [Evidence] {
        Set(setup.programs.compactMap { program in
            value(program).map { Evidence(channel: program.channel, value: $0) }
        }).sorted()
    }

    private func describe(_ label: String, _ evidence: Evidence, note: String? = nil) -> String {
        "\(label) \(evidence.value)\(note.map { " (\($0))" } ?? "") on channel \(evidence.channel)"
    }

    private func assumed(_ standard: MIDIStandard, _ parts: [String]) -> (MIDIStandard?, SoundAnalysis.Basis) {
        (standard, .assumed(reason: "no reset SysEx found; \(standard.rawValue)-specific bank \(values(parts))"))
    }

    private func values(_ parts: [String]) -> String {
        (parts.count == 1 ? "value: " : "values: ") + list(parts)
    }

    private func list(_ items: [some CustomStringConvertible]) -> String {
        items.map(\.description).joined(separator: ", ")
    }
}
