import Foundation
import Testing
@testable import MIDIArchivistCore

private func file(_ tracks: [MIDIEvent.Kind]...) -> MIDIFile {
    timed(tracks.map { $0.map { (0, $0) } })
}

private func timed(_ tracks: [[(Int, MIDIEvent.Kind)]]) -> MIDIFile {
    MIDIFile(format: 1, timing: .ticksPerQuarter(480),
             tracks: tracks.map { MIDITrack(events: $0.map { MIDIEvent(delta: $0.0, kind: $0.1) }) }, repairs: [])
}

private func program(_ channel: Int, _ number: Int) -> MIDIEvent.Kind { .channel(channel - 1, .programChange(number)) }
private func msb(_ channel: Int, _ value: Int) -> MIDIEvent.Kind {
    .channel(channel - 1, .controlChange(controller: 0, value: value))
}
private func lsb(_ channel: Int, _ value: Int) -> MIDIEvent.Kind {
    .channel(channel - 1, .controlChange(controller: 32, value: value))
}
private func note(_ channel: Int) -> MIDIEvent.Kind { .channel(channel - 1, .noteOn(note: 60, velocity: 100)) }

private let gmOn = MIDIEvent.Kind.sysEx([0x7E, 0x7F, 0x09, 0x01])
private let gm2On = MIDIEvent.Kind.sysEx([0x7E, 0x7F, 0x09, 0x03])
private let gsReset = MIDIEvent.Kind.sysEx([0x41, 0x10, 0x42, 0x12, 0x40, 0x00, 0x7F, 0x00, 0x41])
private let xgOn = MIDIEvent.Kind.sysEx([0x43, 0x10, 0x4C, 0x00, 0x00, 0x7E, 0x00])

private func names(_ file: MIDIFile) -> [String?] { SoundAnalysis(file).programs.map(\.name?.text) }

@Suite struct PatchCatalogTests {
    private func name(_ standard: MIDIStandard, _ msb: Int, _ lsb: Int, _ program: Int, kit: Bool = false) -> PatchName? {
        PatchCatalog.shared.name(for: program, bank: Bank(msb: msb, lsb: lsb), isDrumKit: kit, standard: standard)
    }

    /// Totals printed in the manuals, or counted from their tables.
    @Test func hasEveryListedSound() {
        func count(_ standard: MIDIStandard, kit: Bool, where isIncluded: (Bank) -> Bool = { _ in true }) -> Int {
            PatchCatalog.shared.entries.keys.count { $0.standard == standard && $0.isDrumKit == kit && isIncluded($0.bank) }
        }
        #expect(count(.gm, kit: false) == 128)
        #expect(count(.gm2, kit: false) == 256)
        #expect(count(.gm2, kit: true) == 9)
        #expect((1...4).map { map in count(.gs, kit: false) { $0.lsb == map && $0.msb < 126 } } == [226, 418, 774, 1262])
        #expect(count(.gs, kit: false) { $0.msb >= 126 } == 192)
        #expect((1...4).map { map in count(.gs, kit: true) { $0.lsb == map } } == [10, 14, 25, 37])
        #expect(count(.xg, kit: false) == 1224)
        #expect(count(.xg, kit: true) == 40)
        for program in 0..<128 {
            #expect(name(.gm, 0, 0, program) != nil && name(.gm2, 121, 0, program) != nil)
            #expect(name(.gs, 0, 1, program) != nil && name(.xg, 0, 0, program) != nil)
        }
    }

    @Test func gsVariationsAndMaps() {
        #expect(name(.gs, 8, 0, 61) == PatchName(text: "Brass 2", isSubstitute: false))
        #expect(name(.gs, 13, 4, 118) == PatchName(text: "606 Dist.Tom", isSubstitute: false))
        // No such variation, so the basic sound plays.
        #expect(name(.gs, 99, 0, 0) == PatchName(text: "Piano 1", isSubstitute: true))
        #expect(name(.gs, 127, 0, 0) == PatchName(text: "Acou Piano1", isSubstitute: false))
        #expect(name(.gs, 126, 0, 100) == nil)
        #expect(name(.gs, 64, 0, 3)?.text == "User Instrument")
    }

    @Test func gsKits() {
        #expect(name(.gs, 0, 1, 25, kit: true)?.text == "TR-808")
        #expect(name(.gs, 0, 2, 25, kit: true)?.text == "TR-808/909")
        #expect(name(.gs, 0, 0, 1, kit: true) == PatchName(text: "STANDARD 2", isSubstitute: false))
        #expect(name(.gs, 0, 4, 61, kit: true)?.text == "VOICE")
        #expect(name(.gs, 0, 0, 127, kit: true)?.text == "CM-64/32L")
        #expect(name(.gs, 0, 0, 64, kit: true)?.text == "User Drum Set 65")
        #expect(name(.gs, 0, 0, 100, kit: true) == nil)
        // An SC-55 ignores the LSB, so a value that isn't a map changes nothing.
        #expect(name(.gs, 4, 125, 0, kit: true) == PatchName(text: "STANDARD", isSubstitute: false))
    }

    @Test func xgVoicesAndKits() {
        #expect(name(.xg, 0, 65, 42)?.text == "Hrd Vcs")
        #expect(name(.xg, 0, 126, 0)?.text == "GrandP #")
        #expect(name(.xg, 64, 0, 32)?.text == "Shower")
        #expect(name(.xg, 0, 69, 0)?.text == "OldestAP")
        #expect(name(.xg, 0, 2, 0) == PatchName(text: "GrandPno", isSubstitute: true))
        #expect(name(.xg, 87, 64, 0) == nil)
        #expect(name(.xg, 127, 5, 56, kit: true) == PatchName(text: "Natural Kit", isSubstitute: false))
        #expect(name(.xg, 126, 0, 34, kit: true)?.text == "China Kit")
        #expect(name(.xg, 0, 0, 25, kit: true)?.text == "Analog Kit")
    }

    @Test func gm2UsesItsOwnBanks() {
        #expect(name(.gm2, 121, 1, 0)?.text == "Wide Acoustic Grand Piano")
        #expect(name(.gm2, 121, 9, 125)?.text == "Burst Noise")
        #expect(name(.gm2, 120, 0, 25, kit: true)?.text == "Analog Kit")
        #expect(name(.gm2, 121, 9, 0) == PatchName(text: "Acoustic Grand Piano", isSubstitute: true))
    }
}

@Suite struct StandardDetection {
    private func detect(_ events: MIDIEvent.Kind...) -> (MIDIStandard?, SoundAnalysis.Basis) {
        let analysis = SoundAnalysis(file(events))
        return (analysis.standard, analysis.basis)
    }

    @Test func resetMessages() {
        #expect(detect(gmOn) == (.gm, .sysEx))
        #expect(detect(gm2On) == (.gm2, .sysEx))
        #expect(detect(gmOn, gsReset) == (.gs, .sysEx))
        #expect(detect(xgOn, gsReset) == (.xg, .sysEx))
        // The device ID can be anything.
        #expect(SysExMessage([0x7E, 0x00, 0x09, 0x01]) == .gmOn)
        #expect(SysExMessage([]) == .unknown)
    }

    @Test func gm2Kits() {
        #expect(detect(gmOn, program(10, 25))
            == (.gm2, .upgradedFromGM(reason: "GM2-only percussion program on channel 10: 25")))
        #expect(detect(program(10, 40), program(10, 25))
            == (.gm2, .assumed(reason: "no reset SysEx found; non-GM percussion programs on channel 10: 25, 40")))
    }

    @Test func assumedFromBanks() {
        #expect(detect(program(1, 5)) == (.gm, .assumed(reason: "no reset SysEx found; no bank selects detected")))
        #expect(detect(msb(1, 0), program(1, 5))
            == (.gm, .assumed(reason: "no reset SysEx found; all bank selects use GM values")))
        #expect(detect(msb(4, 8), program(4, 5))
            == (.gs, .assumed(reason: "no reset SysEx found; GS-specific bank value: Bank MSB 8 on channel 4")))
        #expect(detect(lsb(1, 2), program(1, 5), msb(2, 127), program(2, 0)) == (.gs, .assumed(reason:
            "no reset SysEx found; GS-specific bank values: Bank LSB 2 (SC-88) on channel 1, Bank MSB 127 (CM-64 LA) on channel 2")))
        #expect(detect(lsb(3, 64), program(3, 10))
            == (.xg, .assumed(reason: "no reset SysEx found; XG-specific bank value: Bank LSB 64 on channel 3")))
        #expect(detect(msb(1, 121), lsb(1, 1), program(1, 0)).0 == .gm2)
        // Recognized from the voice list.
        #expect(detect(msb(10, 127), program(10, 25)).0 == .xg)
        #expect(detect(lsb(1, 41), program(1, 0)).0 == .xg)
        #expect(detect(lsb(1, 3), program(1, 1), msb(10, 127), program(10, 0)).0 == .xg)
    }

    @Test func unknown() {
        #expect(detect() == (nil, .unknown(reason: "no SysEx, bank select, or program change messages detected")))
        #expect(detect(msb(1, 8), program(1, 0), program(10, 100)) == (nil, .unknown(reason:
            "GS bank patterns present but non-GS percussion value: PC 100 on channel 10")))
        #expect(detect(msb(1, 81), lsb(1, 2), program(1, 0))
            == (nil, .unknown(reason: "no SysEx detected; unrecognized bank value: MSB 81 on channel 1")))
        #expect(detect(msb(1, 87), lsb(1, 64), program(1, 0)).0 == nil)
        #expect(detect(lsb(1, 5), program(1, 0))
            == (nil, .unknown(reason: "no SysEx detected; non-standard bank value: LSB 5 on channel 1")))
        #expect(names(file([msb(1, 81), program(1, 0)])) == [nil])
    }
}

@Suite struct ProgramChanges {
    @Test func banksFollowPlayingOrderAcrossTracks() {
        // The bank change in the first track comes after the program change in the second.
        let analysis = SoundAnalysis(timed([
            [(0, gsReset), (960, msb(1, 8)), (0, program(1, 61))],
            [(0, program(1, 0)), (1, note(1))],
        ]))
        #expect(analysis.programs.map(\.bank.msb) == [0, 8])
        #expect(analysis.programs.map(\.name?.text) == ["Piano 1", "Brass 2"])
    }

    @Test func portsHaveSeparateBanks() {
        let analysis = SoundAnalysis(file([xgOn, msb(1, 64)], [.meta(.port(1)), program(1, 32)], [program(1, 32)]))
        #expect(analysis.programs.map(\.name?.text) == ["Aco.Bass", "Shower"])
    }

    @Test func bankSelectAfterProgramChange() {
        #expect(names(file([xgOn, program(1, 0), msb(1, 0), lsb(1, 1), note(1)])) == ["GrndPnoK"])
        // Both halves count when neither is zero.
        #expect(SoundAnalysis(file([gsReset, program(1, 61), msb(1, 8), lsb(1, 3), note(1)])).programs[0].bank
            == Bank(msb: 8, lsb: 3))
        // This bank belongs to the second program change.
        #expect(names(file([gsReset, program(1, 0), msb(1, 8), program(1, 61), note(1)])) == ["Piano 1", "Brass 2"])
    }

    @Test func bankSelectInMidSong() {
        let analysis = SoundAnalysis(timed([[(0, gsReset), (0, program(1, 61)), (0, note(1)), (480, msb(1, 8))]]))
        #expect(analysis.programs.map(\.origin) == [.event, .bankChange])
        #expect(analysis.programs.last?.name?.text == "Brass 2")
    }

    @Test func channelsWithoutProgramChange() {
        let analysis = SoundAnalysis(file([gmOn, program(1, 5), note(1), note(2), note(10)]))
        #expect(analysis.programs.map(\.origin) == [.event, .assumed, .assumed])
        #expect(analysis.programs.map(\.name?.text) == ["Electric Piano 2", "Acoustic Grand Piano", "Standard Kit"])
    }

    @Test func drumsOnOtherChannels() {
        func gsRhythm(_ block: UInt8, _ map: UInt8) -> MIDIEvent.Kind {
            .sysEx([0x41, 0x10, 0x42, 0x12, 0x40, 0x10 | block, 0x15, map, 0])
        }
        // Part 11 is block 10, and part 10 is block 0.
        #expect(names(file([gsReset, gsRhythm(0x0A, 2), program(11, 25), note(11)])) == ["TR-808"])
        #expect(names(file([gsReset, gsRhythm(0, 0), program(10, 25), note(10)])) == ["Steel Gt."])
        #expect(names(file([gsReset, program(9, 40), gsRhythm(9, 1), note(9)])) == ["BRUSH"])
        #expect(names(file([xgOn, msb(3, 127), program(3, 25)])) == ["Analog Kit"])
        #expect(names(file([xgOn, .sysEx([0x43, 0x10, 0x4C, 0x08, 0x02, 0x07, 0x01]), program(3, 25)])) == ["Analog Kit"])
        #expect(names(file([gm2On, msb(11, 120), program(11, 25)])) == ["Analog Kit"])
    }
}

@Suite struct Requirements {
    private func requirement(_ events: MIDIEvent.Kind...) -> SoundAnalysis.Requirement? {
        SoundAnalysis(file(events)).requirement
    }

    @Test func soundCanvas() {
        #expect(requirement(gsReset, program(1, 0)) == .init(module: .soundCanvas(.sc55), sounds: []))
        #expect(requirement(gsReset, program(10, 61)) == .init(module: .soundCanvas(.sc8850), sounds: ["VOICE"]))
        #expect(SoundAnalysis(file([gsReset, msb(1, 127), program(1, 0)])).cm64Banks == ["LA"])
        #expect(requirement(gmOn, program(1, 0)) == nil)
    }

    @Test func xgModule() {
        // A Level 1 voice, even though its bank is above 63.
        #expect(requirement(xgOn, lsb(1, 64), program(1, 50))?.device == "MU50 (XG Level 1)")
        #expect(requirement(xgOn, msb(1, 48), program(1, 0))?.device == "MU100 (XG Level 2)")
        #expect(requirement(xgOn, lsb(1, 65), program(1, 42))
            == .init(module: .xg(.mu128), sounds: ["Hrd Vcs"]))
        #expect(requirement(xgOn, msb(10, 127), program(10, 57))
            == .init(module: .xg(.mu1000), sounds: ["Natural Funk Kit"]))
    }
}

@Suite struct AssumedPrograms {
    @Test(arguments: [(gmOn, "Standard Kit"), (gsReset, "STANDARD"), (xgOn, "Standard Kit")])
    func channelsStartOnProgramZero(reset: MIDIEvent.Kind, kit: String) {
        let programs = SoundAnalysis(file([reset, program(1, 5), note(1), note(10)])).programs
        #expect(programs.map(\.channel) == [1, 10])
        #expect(programs.last?.origin == .assumed)
        #expect(programs.last?.isDrums == true)
        #expect(programs.last?.name?.text == kit)
    }
}
