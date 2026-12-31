import Foundation
import Testing
@testable import MIDIArchivistCore

private func file(_ tracks: [[(Int, MIDIEvent.Kind)]], timing: MIDIFile.Timing = .ticksPerQuarter(480)) -> MIDIFile {
    MIDIFile(format: 1, timing: timing,
             tracks: tracks.map { MIDITrack(events: $0.map { MIDIEvent(delta: $0.0, kind: $0.1) }) }, repairs: [])
}

private func text(_ kind: MetaEvent.TextKind, _ string: String) -> MIDIEvent.Kind { .meta(.text(kind, Array(string.utf8))) }
private func signature(_ numerator: Int, _ denominator: Int, notes: Int = 8) -> MIDIEvent.Kind {
    .meta(.timeSignature(TimeSignature(numerator: numerator, denominator: denominator, clocksPerClick: 24,
                                       notated32ndsPerQuarter: notes)))
}
private func on(_ channel: Int, _ note: Int, _ velocity: Int = 100) -> MIDIEvent.Kind {
    .channel(channel - 1, .noteOn(note: note, velocity: velocity))
}
private func off(_ channel: Int, _ note: Int) -> MIDIEvent.Kind {
    .channel(channel - 1, .noteOff(note: note, velocity: 0))
}

@Suite struct TextDecoding {
    @Test(arguments: [
        ([0x50, 0x69, 0x61, 0x6E, 0x6F], "Piano"),
        ([0x41, 0x00, 0x07, 0x42, 0x09, 0x0A, 0x7F], "AB\t\n"),
        ([0xC3, 0xA9, 0x74, 0xC3, 0xA9], "été"),
        // Shift-JIS and EUC-JP for "日本語".
        ([0x93, 0xFA, 0x96, 0x7B, 0x8C, 0xEA], "日本語"),
        ([0xC6, 0xFC, 0xCB, 0xDC, 0xB8, 0xEC], "日本語"),
        // Shift-JIS with the last character cut in half.
        ([0x93, 0xFA, 0x96, 0x7B, 0x8C], "日本"),
        // DOS and Latin-1 for the same word.
        ([0x64, 0x82, 0x63, 0x6F, 0x72], "décor"),
        ([0x64, 0xE9, 0x63, 0x6F, 0x72], "décor"),
        ([0xA9, 0x20, 0x31, 0x39, 0x39, 0x36], "© 1996"),
        ([], ""),
    ] as [([UInt8], String)])
    func decodes(bytes: [UInt8], expected: String) {
        #expect(MIDIText.decode(bytes) == expected)
    }

    @Test func singleLineJoinsLines() {
        #expect(" One\r\nTwo\n\nThree ".singleLine == "One Two Three")
    }

    @Test func halfWidthKatakanaIsNotReadAsChinese() {
        let title: [UInt8] = [0xC3, 0xDE, 0xCB, 0xDE, 0xD9, 0xCF, 0xDD, 0x20, 0xC9, 0x20, 0xB3, 0xC0]
        #expect(MIDIText.decode(title) == "ﾃﾞﾋﾞﾙﾏﾝ ﾉ ｳﾀ")
        // Real EUC, a copyright sign and DOS line art stay as they were.
        #expect(MIDIText.decode([0xA4, 0xCF, 0xA4, 0xEB, 0xA4, 0xAB]) == "はるか")
        #expect(MIDIText.decode([0xA9] + Array(" 1996".utf8)) == "© 1996")
        #expect(!MIDIText.decode([0xC4, 0xC4, 0xC4, 0xC4]).contains("ﾄ"))
    }
}

@Suite struct Measures {
    private func map(_ track: [(Int, MIDIEvent.Kind)]) throws -> MeasureMap { try #require(SongDetails(file([track])).measures) }

    @Test func defaultsToFourFour() throws {
        let map = try map([])
        #expect(map.position(at: 0) == SongPosition(measure: 1, beat: 1))
        #expect(map.position(at: 1919) == SongPosition(measure: 1, beat: 4, offset: 479))
        #expect(map.position(at: 1920) == SongPosition(measure: 2, beat: 1))
    }

    @Test func followsTimeSignatures() throws {
        // Two measures of 3/4, then 6/8.
        let map = try map([(0, signature(3, 4)), (2880, signature(6, 8))])
        #expect(map.position(at: 2879) == SongPosition(measure: 2, beat: 3, offset: 479))
        #expect(map.position(at: 2880) == SongPosition(measure: 3, beat: 1))
        #expect(map.position(at: 2880 + 1440 + 240) == SongPosition(measure: 4, beat: 2))
    }

    @Test func changeInsideAMeasureStartsANewOne() throws {
        let map = try map([(0, signature(4, 4)), (2400, signature(3, 4))])
        #expect(map.position(at: 2399) == SongPosition(measure: 2, beat: 1, offset: 479))
        #expect(map.position(at: 2400) == SongPosition(measure: 3, beat: 1))
    }

    @Test func smpteFilesHaveNoMeasures() {
        #expect(SongDetails(file([[]], timing: .smpte(framesPerSecond: 25, ticksPerFrame: 40))).measures == nil)
    }
}

@Suite struct Details {
    @Test func collectsNamesAndEvents() {
        let details = SongDetails(file([
            [(0, text(.trackName, "Song")), (0, text(.copyright, "Me")), (960, .meta(.tempo(microsecondsPerQuarter: 400_000)))],
            [(0, text(.trackName, "Bass")), (0, text(.instrumentName, "Fretless")), (0, .meta(.port(1))),
             (0, .meta(.port(1))), (480, text(.marker, "Verse")), (0, .meta(.tempo(microsecondsPerQuarter: 500_000)))],
        ]))
        #expect(details.title == "Song")
        #expect(details.copyright == "Me")
        #expect(details.tracks.map(\.name) == ["Song", "Bass"])
        #expect(details.tracks[1].instruments == ["Fretless"])
        #expect(details.tracks[1].ports == [1])
        #expect(details.tempos == [Timed(track: 1, tick: 480, value: 500_000), Timed(track: 0, tick: 960, value: 400_000)])
        #expect(details.texts == [Timed(track: 1, tick: 480, value: .init(kind: .marker, text: "Verse"))])
    }

    @Test func warnsAboutProblems() {
        let analysis = FileAnalysis(file([[(0, signature(4, 4, notes: 0)), (0x1000_0000, on(1, 60))]]))
        #expect(analysis.warnings == [.oversizedDelta, .invalidTimeSignature])
        #expect(FileAnalysis(file([[(0, signature(4, 4))]])).warnings.isEmpty)
    }
}

@Suite struct LyricsTests {
    private func lyrics(_ kind: MetaEvent.TextKind, _ syllables: [String], ticks: Int = 0) -> [[String]]? {
        FileAnalysis(file([syllables.map { (ticks, text(kind, $0)) }])).lyrics?.paragraphs
    }

    @Test func karaokeTextEvents() {
        let analysis = FileAnalysis(file([
            [(0, text(.text, "@KMIDI KARAOKE FILE")), (0, text(.text, "@V0100")), (0, text(.text, "Made by me"))],
            [(0, text(.text, "@LENGL")), (0, text(.text, "@TTitle")), (0, text(.text, "@TArtist")),
             (10, text(.text, "\\Hel")), (10, text(.text, "lo ")), (10, text(.text, "you")),
             (10, text(.text, "/Good")), (10, text(.text, "bye")), (10, text(.text, "\\End"))],
        ]))
        #expect(analysis.karaoke?.version == "0100")
        #expect(analysis.karaoke?.titles == ["Title", "Artist"])
        #expect(analysis.karaoke?.languages == ["ENGL"])
        #expect(analysis.lyrics?.paragraphs == [["Hello you", "Goodbye"], ["End"]])
        #expect(analysis.lyrics?.text == "Hello you\nGoodbye\n\nEnd")
    }

    @Test func lineBreaksInLyricEvents() {
        #expect(lyrics(.lyric, ["Hel", "lo\r", "you\r", "\n", "Bye"]) == [["Hello", "you"], ["Bye"]])
        #expect(lyrics(.lyric, ["One\r\n", "Two\r\n"]) == [["One", "Two"]])
    }

    @Test func eachMeasureIsALineWithoutBreaks() {
        #expect(lyrics(.lyric, ["a", "sing-", "ing", "bird", "flies"], ticks: 480) == [["a sing-ing", "bird flies"]])
    }

    @Test func plainTextIsNotLyrics() {
        #expect(lyrics(.text, ["/path/to/file", "Hello"]) == nil)
        #expect(FileAnalysis(file([[]])).lyrics == nil)
    }
}

@Suite struct Statistics {
    @Test func countsNotes() throws {
        let statistics = EventStatistics(file([
            [(0, on(1, 60, 80)), (0, on(1, 64, 100)), (480, off(1, 60)), (0, on(1, 67, 90)), (480, on(1, 64, 0)),
             (0, off(1, 67)), (0, .channel(0, .controlChange(controller: 7, value: 100)))],
            [(240, on(2, 36)), (480, off(2, 36)), (0, .channel(1, .pitchBend(-200)))],
        ]))
        let first = try #require(statistics.channels.first)
        #expect(statistics.channels.map(\.channel) == [1, 2])
        #expect(first.noteCount == 3)
        #expect((first.pitch.minimum, first.pitch.maximum) == (60, 67))
        #expect((first.velocity.minimum, first.velocity.maximum) == (80, 100))
        #expect(first.velocity.average == 90)
        #expect((first.length.minimum, first.length.maximum, first.length.count) == (480, 960, 3))
        #expect(first.controllers == [7: 1])
        // Note 67 starts as note 60 ends, so they don't overlap.
        #expect(first.peakPolyphony == 2)
        // Notes in different tracks count together.
        #expect(statistics.peakPolyphony == 3)
        #expect(statistics.tracks.map(\.notes) == [3, 1])
        #expect(statistics.totals.noteOffs == 4)
        #expect(statistics.channels[1].pitchBend.minimum == -200)
    }

    @Test func keepsPortsApart() {
        let statistics = EventStatistics(file([
            [(0, on(1, 60)), (480, off(1, 60))],
            [(0, .meta(.port(1))), (0, on(1, 60)), (960, off(1, 60))],
        ]))
        #expect(statistics.channels.map(\.port) == [0, 1])
        #expect(statistics.channels.map(\.length.maximum) == [480, 960])
        #expect(statistics.peakPolyphony == 2)
    }

    @Test func noteNames() {
        #expect([0, 60, 61, 127].map(MIDINames.note) == ["C-1", "C4", "C#4", "G9"])
    }
}

@Suite struct Robustness {
    /// Damaged and random files must never crash the analysis.
    @Test func analysisSurvivesDamage() {
        var generator = SplitMix(state: 7)
        let events: [UInt8] = [0, 0xFF, 0x58, 4, 4, 2, 24, 8, 0, 0xFF, 0x51, 3, 7, 0xA1, 0x20, 0, 0xFF, 0x05, 3, 0x82, 0xA0, 0x0D,
                               0, 0xFF, 0x01, 4, 0x5C, 0x93, 0xFA, 0x41, 0, 0xB0, 0, 8, 0, 0xC0, 5, 0, 0x90, 60, 100,
                               0x60, 0x80, 60, 0, 0, 0xF0, 3, 0x43, 0x10, 0xF7, 0, 0xE0, 0, 0x40, 0, 0xFF, 0x2F, 0]
        let header: [UInt8] = Array("MThd".utf8) + [0, 0, 0, 6, 0, 1, 0, 1, 0, 96] + Array("MTrk".utf8)
            + [0, 0, 0, UInt8(events.count)]
        var opened = 0
        for _ in 0..<4000 {
            var bytes = header + events
            for _ in 0..<Int.random(in: 1...5, using: &generator) {
                bytes[Int.random(in: 8..<bytes.count, using: &generator)] = .random(in: 0...255, using: &generator)
            }
            guard let file = try? MIDIFile(data: Data(bytes)) else { continue }
            let analysis = FileAnalysis(file)
            _ = analysis.details.measures?.position(at: 1_000_000)
            opened += 1
        }
        #expect(opened > 100)
    }
}
