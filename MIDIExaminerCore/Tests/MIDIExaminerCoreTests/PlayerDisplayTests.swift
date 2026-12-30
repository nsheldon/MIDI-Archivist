import Foundation
import Testing
@testable import MIDIExaminerCore

/// 480 ticks are half a second.
private func sequence(_ tracks: [[(Int, MIDIEvent.Kind)]]) throws -> PlaybackSequence {
    try #require(PlaybackSequence(MIDIFile(
        format: 1, timing: .ticksPerQuarter(480),
        tracks: tracks.map { MIDITrack(events: $0.map { MIDIEvent(delta: $0.0, kind: $0.1) }) }, repairs: [])))
}

private func roland(_ model: UInt8, _ address: [UInt8], _ values: [UInt8]) -> MIDIEvent.Kind {
    .sysEx([0x41, 0x10, model, 0x12] + address + values + [0])
}
private let end: (Int, MIDIEvent.Kind) = (9600, .channel(0, .controlChange(controller: 7, value: 100)))

@Suite struct SoundCanvasDisplayTests {
    @Test func dotsAreInTheOrderOfTheManual() throws {
        var page = [UInt8](repeating: 0, count: 64)
        page[0] = 0b10000   // Row 1, dot 1
        page[16] = 0b00001  // Row 1, dot 10
        page[47] = 0b00001  // Row 16, dot 15
        page[63] = 0b11111  // Row 16, dot 16. The other bits have no dot.
        let display = try #require(SoundCanvasDisplay(sequence([[(0, roland(0x45, [0x10, 1, 0], page)), end]])))
        let picture = try #require(display.content(at: 1).picture)
        #expect(picture[0] == 0b1000_0000_0100_0000)
        #expect(picture[15] == 0b11)
        #expect(picture[1...14].allSatisfy { $0 == 0 })
    }

    @Test func picturesGoAwayAfterTheDisplayTime() throws {
        let page = [UInt8](repeating: 0x1F, count: 64)
        let display = try #require(SoundCanvasDisplay(sequence([[
            (960, roland(0x45, [0x10, 1, 0], page)), (3840, roland(0x45, [0x10, 0x20, 1], [1])),
            (0, roland(0x45, [0x10, 1, 0], page)), end,
        ]])))
        #expect(display.content(at: 0.9).picture == nil)
        #expect(display.content(at: 1).picture != nil && display.content(at: 3.87).picture != nil)
        #expect(display.content(at: 3.89).picture == nil)
        #expect(display.content(at: 5.47).picture != nil && display.content(at: 5.49).picture == nil)
    }

    @Test func storedPagesAreShownOnRequest() throws {
        let page = [UInt8](repeating: 0x1F, count: 64)
        let display = try #require(SoundCanvasDisplay(sequence([[
            (0, roland(0x45, [0x10, 1, 0x40], page)), (960, roland(0x45, [0x10, 0x20, 0], [2])),
            (960, roland(0x45, [0x10, 0x20, 0], [0])), end,
        ]])))
        #expect(display.content(at: 0.5).picture == nil)
        #expect(display.content(at: 1.5).picture == [UInt16](repeating: .max, count: 16))
        #expect(display.content(at: 2.1).picture == nil)
    }

    @Test func messagesComeBeforeThePatchName() throws {
        let display = try #require(SoundCanvasDisplay(sequence([[
            (0, roland(0x42, [0x40, 1, 0], Array("My Song         ".utf8))),
            (960, roland(0x45, [0x10, 0, 0], Array("  Hello".utf8))), (960, roland(0x45, [0x10, 0, 0], Array("Hi".utf8))), end,
        ]])))
        #expect([0, 1.5, 2.5].map { display.content(at: $0).text } == ["My Song", "Hello", "Hi"])
    }

    @Test func otherSongsHaveNoDisplay() throws {
        #expect(try SoundCanvasDisplay(sequence([[(0, roland(0x42, [0x40, 0, 0x7F], [0])), end]])) == nil)
        #expect(try SoundCanvasDisplay(sequence([[(0, .sysEx([0x41, 0x10, 0x45, 0x12, 0x10])), end]])) == nil)
    }

    @Test func pageAndTimeAreDescribed() {
        #expect(SysExDescription([0x41, 0x10, 0x45, 0x12, 0x10, 0x20, 0, 3, 0]).meaning.hasSuffix("Display Page = 3"))
        #expect(SysExDescription([0x41, 0x10, 0x45, 0x12, 0x10, 0x20, 1, 6, 0]).meaning.hasSuffix("Display Time = 2.88 seconds"))
    }
}

@Suite struct SignalActivityTests {
    private func activity() throws -> SignalActivity {
        SignalActivity(try sequence([
            [(960, .channel(0, .noteOn(note: 60, velocity: 127))), (1920, .channel(0, .noteOn(note: 60, velocity: 0))), end],
            [(960, .sysEx([0x7E, 0x7F, 0x09, 0x01])), (0, .channel(9, .noteOn(note: 36, velocity: 64)))],
        ]))
    }

    @Test func lightsFollowTheEvents() throws {
        let activity = try activity(), mix = PlaybackMix()
        func level(_ track: Int, _ time: Double) -> Double { activity.signal(track: track, at: time, mix: mix).level }
        #expect(level(0, 0.9) == 0 && level(0, 1) == 1)
        // Half lit until the note ends, then a flash for the note-off.
        #expect(level(0, 2.5) == 0.5 && level(0, 3) == 1 && level(0, 3.5) == 0)
        // A note without an end lasts for the whole song.
        #expect(level(1, 8) == 0.5)
    }

    @Test func mutedTracksShowWhatIsNotSent() throws {
        let activity = try activity()
        var mix = PlaybackMix()
        mix.mutedTracks = [0]
        #expect(activity.signal(track: 0, at: 1, mix: mix) == (1, false))
        #expect(activity.level(channel: 1, at: 1, mix: mix) == 0)
        mix = PlaybackMix()
        mix.disabledChannels = [10]
        // The SysEx message is still sent.
        #expect(activity.signal(track: 1, at: 1, mix: mix) == (1, true))
        #expect(activity.signal(track: 1, at: 8, mix: mix) == (0.5, false))
    }

    @Test func channelsHaveTheirOwnLights() throws {
        // One track with everything, as in a type 0 file.
        let activity = SignalActivity(try sequence([[
            (960, .channel(0, .noteOn(note: 60, velocity: 100))), (0, .channel(1, .noteOn(note: 40, velocity: 100))),
            (960, .channel(0, .noteOff(note: 60, velocity: 0))), (960, .sysEx([0x7E, 0x7F, 0x09, 0x01])), end,
        ]]))
        var mix = PlaybackMix()
        mix.disabledChannels = [2]
        #expect(activity.signal(channel: 1, at: 1.5, mix: mix) == (0.5, true))
        #expect(activity.signal(channel: 2, at: 1.5, mix: mix) == (0.5, false))
        #expect(activity.signal(channel: 1, at: 2.5, mix: mix).level == 0)
        #expect(activity.signal(channel: 3, at: 1.5, mix: mix).level == 0)
        #expect(activity.signal(channel: nil, at: 1.5, mix: mix).level == 0)
        #expect(activity.signal(channel: nil, at: 3, mix: mix) == (1, true))
        mix.sendsSysEx = false
        #expect(activity.signal(channel: nil, at: 3, mix: mix) == (1, false))
    }

    @Test func barsFollowVelocity() throws {
        let activity = try activity()
        #expect(activity.level(channel: 1, at: 1, mix: PlaybackMix()) == 1)
        #expect(activity.level(channel: 10, at: 1, mix: PlaybackMix()) == 64.0 / 127)
        #expect(activity.level(channel: 1, at: 4, mix: PlaybackMix()) < 0.01)
    }
}

@Suite struct TextLanguageTests {
    @Test func foreignTextIsFound() {
        func find(_ texts: [String], reader: String = "en-US") -> [String: [String]] {
            TextLanguage.foreignTexts(in: texts, reader: reader)
        }
        #expect(find(["宇宙戦艦ヤマト", "Bass", "傘"]) == ["ja": ["傘", "宇宙戦艦ヤマト"]])
        #expect(find(["銀河鉄道９９９"]).keys.first == "ja")
        #expect(find(["Stille Nacht, heilige Nacht"]) == ["de": ["Stille Nacht, heilige Nacht"]])
        #expect(find(["Очи чёрные"]).keys.first == "ru")
        #expect(find(["Take a Look at Me Now", "Piano 1", "Grand Illusion", "Rapha瑛 Quinet", "prelim DEU Music/Sound project for 'DOOM'", "Cello ･ Strings", ""]).isEmpty)
        #expect(find(["宇宙戦艦ヤマト"], reader: "ja").isEmpty)
        #expect(find(["ﾃﾞﾋﾞﾙﾏﾝ ﾉ ｳﾀ"]).keys.first == "ja")
    }
}
