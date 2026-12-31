import Testing
@testable import MIDIArchivistCore

private func describe(_ data: [UInt8]) -> [String] {
    let description = SysExDescription(data)
    return [description.category, description.meaning]
}

@Suite struct SysExCatalogTests {
    @Test(arguments: [
        ([0x7E, 0x7F, 0x09, 0x01], "Universal", "GM System On"),
        ([0x7E, 0x7F, 0x09, 0x03], "Universal", "GM2 System On"),
        ([0x7E, 0x10, 0x06, 0x01], "Universal", "Identity Request"),
        ([0x7F, 0x7F, 0x04, 0x01, 0x7F, 0x7F], "Universal", "Master Volume = 100%"),
        ([0x7F, 0x7F, 0x04, 0x01, 0x00, 0x40], "Universal", "Master Volume = 50%"),
        ([0x7F, 0x7F, 0x04, 0x01], "Universal", "Master Volume"),
        ([0x7F, 0x7F, 0x06, 0x02], "Universal", "MIDI Machine Control Command"),
        ([0x7E, 0x7F, 0x55], "Universal", ""),
        ([], "Empty", ""),
    ] as [([UInt8], String, String)])
    func universal(data: [UInt8], category: String, meaning: String) {
        #expect(describe(data) == [category, meaning])
    }

    @Test(arguments: [
        ([0x00, 0x7F, 0x00], "GS Reset"),
        ([0x01, 0x30, 0x04], "Reverb Macro = Hall 2"),
        ([0x01, 0x30, 0x04, 0x03, 0x00, 0x65, 0x4C], "Reverb Macro = Hall 2, Level 101, Time 76"),
        // Roland's examples for A4 = 445, 440 and 438 Hz.
        ([0x00, 0x00, 0x00, 0x04, 0x0C, 0x04], "Master Tune = +\(19.6.formatted()) cents"),
        ([0x00, 0x00, 0x00, 0x04, 0x00, 0x00], "Master Tune = 0 cents"),
        ([0x00, 0x00, 0x00, 0x03, 0x0B, 0x01], "Master Tune = \((-7.9).formatted()) cents"),
        ([0x00, 0x00, 0x00, 0x04, 0x40, 0x00], "Master Tune = 0, 4, 64, 0"),
        ([0x03, 0x00, 0x01, 0x73], "EFX Type = Lo-Fi 2"),
        ([0x03, 0x00, 0x11, 0x08], "EFX Type = Phaser, Auto Wah"),
        ([0x03, 0x00, 0x7F, 0x00], "EFX Type = 127, 0"),
        ([0x01, 0x30, 0x04, 0x03], "Reverb Macro = Hall 2"),
        ([0x01, 0x38, 0x00, 0x00, 0x4A, 0x08, 0x50, 0x03, 0x13, 0x00],
         "Chorus Macro = Chorus 1, Level 74, Depth 19"),
        ([0x14, 0x40] + [UInt8](repeating: 64, count: 12), "Part 4 Scale Tuning = Equal Temperament"),
        ([0x12, 0x40, 78, 64, 64, 64, 14, 64, 64, 64, 64, 64, 64, 52],
         "Part 2 Scale Tuning (cents) = C +14, E -50, B -12"),
        ([0x01, 0x00] + Array("ROCK AROUND CLOK".utf8), "Patch Name \u{201C}ROCK AROUND CLOK\u{201D}"),
        ([0x01, 0x00] + [UInt8](repeating: 0x20, count: 16), "Patch Name"),
        // Part 10 comes first in the message.
        ([0x01, 0x10, 10, 1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 12, 13, 14, 15, 16],
         "Voice Reserve by Part = 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16"),
        ([0x01, 0x10, 2, 6], "Voice Reserve = 2, 6"),
        ([0x10, 0x15, 0x02], "Part 10 Use for Rhythm Part = Drum Map 2"),
        ([0x11, 0x22, 0x28], "Part 1 Reverb Send Level = 40"),
        ([0x1A, 0x03, 0x00], "Part 11 Receive Pitch Bend = Off"),
        ([0x11, 0x02, 0x03], "Part 1 Receive Channel = 4"),
        ([0x11, 0x02, 0x10], "Part 1 Receive Channel = Off"),
        ([0x41, 0x22, 0x01], "Part 1 EFX Assign = On"),
        ([0x11, 0x16, 0x34], "Part 1 Pitch Key Shift = -12 semitones"),
        ([0x7F, 0x00, 0x00], "Data"),
    ] as [([UInt8], String)])
    func gsSettings(address: [UInt8], meaning: String) {
        #expect(describe([0x41, 0x10, 0x42, 0x12, 0x40] + address + [0x00]) == ["GS", meaning])
    }

    @Test func otherRolandMessages() {
        #expect(describe([0x41, 0x10, 0x42, 0x12, 0x41, 0x02, 0x24, 0x64, 0x00]) == ["GS", "Drum Map 1 C2 Level = 100"])
        #expect(describe([0x41, 0x10, 0x42, 0x12, 0x41, 0x00, 0x00, 0x48, 0x69, 0x21, 0x20, 0x00])
            == ["GS", "Drum Map Name \u{201C}Hi!\u{201D}"])
        #expect(describe([0x41, 0x10, 0x42, 0x12, 0x50, 0x12, 0x22, 0x28, 0x00])
            == ["GS", "Port B Part 2 Reverb Send Level = 40"])
        #expect(describe([0x41, 0x10, 0x42, 0x11, 0x40, 0x00, 0x04, 0x00, 0x00, 0x01, 0x00])
            == ["GS", "Data request: Master Volume"])
        #expect(describe([0x41, 0x10, 0x45, 0x12, 0x10, 0x00, 0x00, 0x48, 0x69, 0x20, 0x00])
            == ["Roland Sound Canvas", "Display Text \u{201C}Hi\u{201D}"])
        #expect(describe([0x41, 0x10, 0x16, 0x12, 0x20, 0x00, 0x00, 0x48, 0x69, 0x00])
            == ["Roland MT-32 family", "Display Text \u{201C}Hi\u{201D}"])
        #expect(describe([0x41, 0x10, 0x6A, 0x12, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00]) == ["Roland JV-1080 family", "Data"])
        #expect(describe([0x41, 0x10, 0x00, 0x10, 0x12, 0x30, 0x00, 0x00, 0x00, 0x01, 0x00]) == ["Roland XV series", "Data"])
        #expect(describe([0x41, 0x10, 0x00, 0x00, 0x64, 0x12, 0x18, 0x00, 0x00, 0x00, 0x01, 0x00]) == ["Roland INTEGRA-7", "Data"])
    }

    @Test(arguments: [
        ([0x10, 0x4C, 0x00, 0x00, 0x7E, 0x00], "XG", "XG System On"),
        ([0x10, 0x4C, 0x08, 0x09, 0x07, 0x02], "XG", "Part 10 Part Mode = Drum Setup 1"),
        ([0x10, 0x4C, 0x08, 0x00, 0x04, 0x11], "XG", "Part 1 Receive Channel = B2"),
        ([0x10, 0x4C, 0x08, 0x00, 0x04, 0x7F], "XG", "Part 1 Receive Channel = Off"),
        ([0x10, 0x4C, 0x02, 0x01, 0x00, 0x01, 0x00], "XG", "Reverb Type = 1, 0"),
        ([0x10, 0x4C, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00, 0x00], "XG", "Master Tune = +\(25.6.formatted()) cents"),
        ([0x10, 0x4C, 0x08, 0x00, 0x45, 0x0E], "XG", "Part 1 Scale Tuning E = -50 cents"),
        ([0x10, 0x4C, 0x30, 0x24, 0x02, 0x64], "XG", "Drum Setup 1 C2 Level = 100"),
        ([0x10, 0x4C, 0x03, 0x01, 0x00, 0x05, 0x00], "XG", "Insertion 2 Effect Type = 5, 0"),
        ([0x10, 0x4C, 0x06, 0x00, 0x00, 0x48, 0x69], "XG", "Display Text \u{201C}Hi\u{201D}"),
        ([0x00, 0x4C, 0x00, 0x07, 0x00, 0x00, 0x00, 0x00, 0x00], "XG", "Bulk dump: Master Tune"),
        ([0x30, 0x4C, 0x00, 0x00, 0x04], "XG", "Data request: Master Volume"),
        ([0x10, 0x49, 0x00, 0x00, 0x02, 0x00], "Yamaha MU series", "Data"),
        ([0x00, 0x09, 0x20, 0x00], "Yamaha DX7", ""),
        ([0x10, 0x4C], "XG", "Data"),
    ] as [([UInt8], String, String)])
    func yamaha(data: [UInt8], category: String, meaning: String) {
        #expect(describe([0x43] + data) == [category, meaning])
    }

    @Test func makersAndModels() {
        #expect(describe([0x42, 0x30, 0x19, 0x40]) == ["Korg M1", ""])
        #expect(describe([0x42, 0x30, 0x7A, 0x40]) == ["Korg", ""])
        #expect(describe([0x41, 0x10, 0x56, 0x12, 0x01, 0x01, 0x00]) == ["Roland model 56", ""])
        // Not the usual Roland layout, so the model isn't known.
        #expect(describe([0x41, 0x36, 0x00, 0x21, 0x20]) == ["Roland", ""])
        #expect(describe([0x00, 0x20, 0x29, 0x02]) == ["Focusrite/Novation", ""])
        #expect(describe([0x00, 0x7F, 0x7F, 0x01]) == ["Unknown maker 00 7F 7F", ""])
        #expect(describe([0x10, 0x41, 0x42, 0x12, 0x40])[0] == "Damaged")
        #expect(describe([0x10, 0x06, 0x01])[0] == "Oberheim")
    }

    @Test func privateUse() {
        #expect(describe([0x7D, 0x40, 0x00, 0x01]) == ["Private Use", "Probably LucasArts iMUSE: marker"])
        #expect(describe([0x7D, 0x7E, 0x00, 0x01]) == ["Private Use", ""])
        #expect(describe([0x7D]) == ["Private Use", ""])
    }

    /// Damaged files can have a message that stops anywhere, or bytes that aren't MIDI data.
    @Test func damagedMessagesAreSafe() {
        let messages: [[UInt8]] = [
            [0x41, 0x10, 0x42, 0x12, 0x40, 0x11, 0x22, 0x28, 0x00], [0x41, 0x10, 0x00, 0x00, 0x64, 0x12, 0x18, 0x00],
            [0x43, 0x10, 0x4C, 0x30, 0x24, 0x02, 0x64], [0x43, 0x00, 0x4C, 0x00, 0x07, 0x08, 0x00, 0x00, 0x00],
            [0x41, 0x10, 0x45, 0x12, 0x10, 0x00, 0x00, 0x48, 0x00],
            [0x41, 0x10, 0x42, 0x12, 0x40, 0x01, 0x10] + [UInt8](repeating: 2, count: 17), [0x7F, 0x7F, 0x04, 0x01, 0x00, 0x40], [0x7D, 0x40, 0x00],
        ]
        for message in messages {
            for length in 0...message.count {
                _ = SysExDescription(Array(message.prefix(length)))
                for index in 0..<length {
                    for byte: UInt8 in [0x00, 0x7F, 0x80, 0xFF] {
                        var changed = Array(message.prefix(length))
                        changed[index] = byte
                        _ = SysExDescription(changed)
                    }
                }
            }
        }
    }
}

@Suite struct ParameterChangeTests {
    private typealias Change = (controller: Int, value: Int)

    private func changes(_ controls: [Change], standard: MIDIStandard? = nil) -> [String] {
        let events = controls.map { MIDIEvent(delta: 1, kind: .channel(2, .controlChange(controller: $0.controller, value: $0.value))) }
        let file = MIDIFile(format: 1, timing: .ticksPerQuarter(480), tracks: [MIDITrack(events: events)], repairs: [])
        return ParameterChange.all(in: file).map { "\($0.value.category): \($0.value.meaning(standard: standard))" }
    }

    @Test func registered() {
        #expect(changes([(101, 0), (100, 0), (6, 12), (38, 0)]) == ["RPN: Pitch Bend Sensitivity = 12 semitones"])
        #expect(changes([(101, 0), (100, 0), (6, 1)]) == ["RPN: Pitch Bend Sensitivity = 1 semitone"])
        #expect(changes([(100, 1), (101, 0), (38, 0), (6, 64)]) == ["RPN: Fine Tuning = 0 cents"])
        #expect(changes([(101, 0), (100, 1), (6, 0)]) == ["RPN: Fine Tuning = -100 cents"])
        #expect(changes([(101, 0), (100, 2), (6, 52)]) == ["RPN: Coarse Tuning = -12 semitones"])
        #expect(changes([(101, 5), (100, 6), (6, 1), (38, 2)]) == ["RPN: Unknown parameter 5:6 = 1:2"])
        #expect(changes([(101, 0), (100, 0), (96, 0)]) == ["RPN: Pitch Bend Sensitivity = up 1"])
    }

    @Test func nonRegisteredDependsOnStandard() {
        let cutoff: [Change] = [(99, 1), (98, 32), (6, 74)], drumFilter: [Change] = [(99, 20), (98, 36), (6, 54)]
        for standard in [nil, .gm, .gs, .xg] as [MIDIStandard?] {
            #expect(changes(cutoff, standard: standard) == ["NRPN: Filter Cutoff = +10"])
        }
        #expect(changes(drumFilter, standard: .xg) == ["NRPN: Drum Filter Cutoff, C2 = -10"])
        #expect(changes(drumFilter, standard: .gs) == ["NRPN: Unknown parameter 20:36 = 54"])
        #expect(changes(drumFilter) == ["NRPN: Unknown parameter 20:36 = 54"])
        #expect(changes([(99, 28), (98, 38), (6, 0), (6, 64), (6, 100)], standard: .gs)
            == ["Random", "Center", "Right 36"].map { "NRPN: Drum Pan, D2 = \($0)" })
        #expect(changes([(99, 26), (98, 38), (6, 100)], standard: .gs) == ["NRPN: Drum Level, D2 = 100"])
    }

    @Test func selection() {
        // The latest pair wins, and it stays selected.
        #expect(changes([(101, 0), (100, 0), (99, 1), (98, 8), (6, 64), (6, 65)])
            == ["NRPN: Vibrato Rate = 0", "NRPN: Vibrato Rate = +1"])
        let none = "Data Entry: No parameter is selected"
        #expect(changes([(6, 2)]) == [none])
        #expect(changes([(100, 0), (6, 2)]) == [none])
        #expect(changes([(101, 0), (100, 0), (101, 127), (100, 127), (6, 2)]) == [none])
        #expect(changes([(101, 0), (100, 0), (121, 0), (6, 2)]) == [none])
        #expect(changes([(101, 0), (100, 0), (101, 127), (100, 127)]).isEmpty)
    }

    @Test func channelsAreSeparate() {
        let events = [(0, 101, 0), (1, 101, 0), (0, 100, 0), (1, 100, 2), (0, 6, 12), (1, 6, 65)].map {
            MIDIEvent(delta: 0, kind: .channel($0.0, .controlChange(controller: $0.1, value: $0.2)))
        }
        let file = MIDIFile(format: 0, timing: .ticksPerQuarter(480), tracks: [MIDITrack(events: events)], repairs: [])
        #expect(ParameterChange.all(in: file).map(\.value) == [
            ParameterChange(port: 0, channel: 1, parameter: .registered(msb: 0, lsb: 0), value: .data(msb: 12, lsb: nil)),
            ParameterChange(port: 0, channel: 2, parameter: .registered(msb: 0, lsb: 2), value: .data(msb: 65, lsb: nil)),
        ])
    }

    @Test func controlChanges() {
        #expect(ParameterChange(port: 0, channel: 1, parameter: .registered(msb: 0, lsb: 0),
                                value: .data(msb: 12, lsb: 0)).controlChanges == "CC101=0 CC100=0 CC6=12 CC38=0")
        #expect(ParameterChange(port: 0, channel: 1, parameter: .nonRegistered(msb: 1, lsb: 8),
                                value: .step(-1)).controlChanges == "CC99=1 CC98=8 CC97")
    }
}
