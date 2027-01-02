import Foundation
import Testing
@testable import MIDIArchivistCore

private func analysis(_ kinds: [MIDIEvent.Kind], format: Int = 1,
                      timing: MIDIFile.Timing = .ticksPerQuarter(480)) -> FileAnalysis {
    let events = kinds.map { MIDIEvent(delta: 0, kind: $0) } + [MIDIEvent(delta: 1920, kind: .meta(.endOfTrack))]
    return FileAnalysis(MIDIFile(format: format, timing: timing, tracks: [MIDITrack(events: events)], repairs: []))
}

private func text(_ kind: MetaEvent.TextKind, _ string: String) -> MIDIEvent.Kind { .meta(.text(kind, Array(string.utf8))) }
private func program(_ channel: Int, _ number: Int) -> MIDIEvent.Kind { .channel(channel - 1, .programChange(number)) }
private func control(_ channel: Int, _ controller: Int, _ value: Int) -> MIDIEvent.Kind {
    .channel(channel - 1, .controlChange(controller: controller, value: value))
}
private func note(_ number: Int, _ velocity: Int = 100) -> MIDIEvent.Kind { .channel(0, .noteOn(note: number, velocity: velocity)) }

private let gmOn = MIDIEvent.Kind.sysEx([0x7E, 0x7F, 0x09, 0x01])
private let gsReset = MIDIEvent.Kind.sysEx([0x41, 0x10, 0x42, 0x12, 0x40, 0x00, 0x7F, 0x00, 0x41])
private let xgOn = MIDIEvent.Kind.sysEx([0x43, 0x10, 0x4C, 0x00, 0x00, 0x7E, 0x00])

private func song(_ analysis: FileAnalysis, _ fileName: String = "a.mid", added: Date = .now, played: Date? = nil, notes: String = "",
                  _ change: (inout ArchiveDetails) -> Void = { _ in }) -> Song {
    var details = ArchiveDetails()
    change(&details)
    return Song(id: 1, fileName: fileName, hash: Data(), byteCount: 0, dateAdded: added, lastPlayed: played, libraryPath: nil,
                facts: SongFacts(analysis), details: details, notes: notes, locations: [])
}

private func matches(_ song: Song, _ change: (inout FileFilter) -> Void) -> Bool {
    var filter = FileFilter()
    change(&filter)
    return filter.matches(song)
}

private func matches(_ analysis: FileAnalysis, _ change: (inout FileFilter) -> Void) -> Bool { matches(song(analysis), change) }

@Suite struct FileFilterTests {
    private let gm = analysis([gmOn, program(1, 5), note(60)])
    private let gs = analysis([gsReset, program(1, 5), note(60)])
    private let xg = analysis([xgOn, program(1, 5), note(60)])
    private let assumed = analysis([program(1, 5), note(60)])
    private let unknown = analysis([])

    @Test func emptyFilterMatchesEverything() {
        for file in [gm, gs, xg, assumed, unknown] { #expect(FileFilter().matches(song(file))) }
        #expect(!FileFilter().isActive)
    }

    @Test func standards() {
        #expect([gm, gs, xg, assumed, unknown].map { file in matches(file) { $0.standards = [.gm, .unknown] } }
                == [true, false, false, true, true])
        #expect([gm, gs, xg, assumed, unknown].map { file in matches(file) { $0.assumedStandard = .required } }
                == [false, false, false, true, false])
        #expect([gm, gs, xg, assumed, unknown].map { file in matches(file) { $0.assumedStandard = .excluded } }
                == [true, true, true, false, true])
    }

    @Test func karaokeAndWarnings() {
        let karaoke = analysis([text(.text, "@KMIDI KARAOKE FILE")])
        let damaged = analysis([.meta(.timeSignature(TimeSignature(numerator: 4, denominator: 4, clocksPerClick: 24,
                                                                  notated32ndsPerQuarter: 0)))])
        #expect(matches(karaoke) { $0.karaoke = .required })
        #expect(!matches(karaoke) { $0.karaoke = .excluded })
        #expect(!matches(gm) { $0.karaoke = .required })
        #expect(matches(damaged) { $0.warnings = .required })
        #expect(!matches(damaged) { $0.warnings = .excluded })
    }

    @Test func modulesOnlyLimitTheirOwnStandard() {
        // Only the SC-8850 has this drum kit.
        let sc8850 = analysis([gsReset, program(10, 61)])
        #expect(matches(gs) { $0.soundCanvases = [.sc55] })
        #expect(!matches(sc8850) { $0.soundCanvases = [.sc55] })
        #expect(matches(sc8850) { $0.soundCanvases = [.sc55, .sc8850] })
        #expect(!matches(gm) { $0.soundCanvases = [.sc55] })
        #expect(matches(gm) { $0.standards = [.gm, .gs]; $0.soundCanvases = [.sc55] })
        #expect(matches(xg) { $0.soundCanvases = [.sc55]; $0.xgLevels = [1] })
        #expect(!matches(xg) { $0.xgLevels = [2, 3] })
    }

    @Test func modulesAndStandardsStayInStep() {
        var filter = FileFilter()
        filter.soundCanvases = [.sc88]
        filter.xgLevels = [2]
        #expect(filter.standards == [.gs, .xg])
        filter.standards.remove(.gs)
        #expect(filter.soundCanvases.isEmpty)
        #expect(filter.xgLevels == [2])
        #expect(filter.hasAdvancedRules)
        filter.standards = []
        #expect(!filter.isActive)
    }

    @Test func textFindsFileNames() {
        func matches(_ text: String, _ name: String) -> Bool {
            MIDIArchivistCoreTests.matches(song(gm, name)) { $0.text = text }
        }
        #expect(matches("funk", "FUNKHARD.MID"))
        #expect(matches("funkhard.mid", "FUNKHARD.MID"))
        #expect(!matches("jazz", "FUNKHARD.MID"))
        #expect(!matches("mid", "FUNKHARD.MID"))
        #expect(matches("mid", "Midnight.mid"))
        // The Finder can store accents as separate characters.
        #expect(matches("caf\u{E9}", "Cafe\u{301}.mid"))
    }

    /// The Advanced button only has a mark for rules that the sidebar doesn't show.
    @Test func textIsNotAnAdvancedRule() {
        var filter = FileFilter()
        filter.text = "piano"
        #expect(filter.isActive)
        #expect(!filter.hasAdvancedRules)
        filter.controllers = [7]
        #expect(filter.hasAdvancedRules)
    }

    @Test func textFindsDetailsAndNotes() {
        let song = song(gm, notes: "Needs a better drum kit") {
            $0.people = [.writer: ["Scott Joplin"], .performer: ["Someone Else"]]
            $0.keywords = ["Ragtime"]
            $0.genre = "Piano"
            $0.trackNumber = 88
        }
        for text in ["joplin", "someone", "RAGTIME", "piano", "drum kit"] { #expect(matches(song) { $0.text = text }) }
        for text in ["88", "jazz"] { #expect(!matches(song) { $0.text = text }) }

        for field in DetailField.allCases where field != .trackNumber {
            var details = ArchiveDetails()
            field.set("Needle", replacing: "", in: &details, of: song)
            #expect(matches(song.with(details)) { $0.text = "needle" }, "\(field)")
        }
    }

    @Test func detailRules() {
        let rag = song(gm, notes: "Slow") {
            $0.people = [.writer: ["Scott Joplin", "Louis Chauvin"]]
            $0.keywords = ["Acid Jazz", "Live"]
        }
        let empty = song(gm)
        func check(_ song: Song, _ rules: DetailRule...) -> Bool { matches(song) { $0.details = rules } }

        #expect(check(rag, .init(.detail(.writers), .contains, " joplin ")))
        #expect(!check(rag, .init(.detail(.performers), .contains, "joplin")))
        #expect(check(rag, .init(.detail(.writers), .equals, "louis chauvin")))
        #expect(!check(rag, .init(.detail(.keywords), .equals, "jazz")))
        #expect(check(rag, .init(.detail(.keywords), .contains, "jazz")))
        #expect(!check(rag, .init(.detail(.keywords), .excludes, "jazz")))
        #expect(check(empty, .init(.detail(.keywords), .excludes, "jazz")))
        #expect(check(rag, .init(.notes, .isNotEmpty)) && check(empty, .init(.notes, .isEmpty)))
        #expect(!check(empty, .init(.notes, .isNotEmpty)) && !check(rag, .init(.notes, .isEmpty)))
        // A song must match all of the rules, but one without text doesn't count.
        #expect(!check(rag, .init(.notes, .contains, "slow"), .init(.detail(.genre), .isNotEmpty)))
        #expect(check(rag, .init(.notes, .contains, "slow"), .init(.detail(.genre), .equals, " ")))
    }

    @Test func yearsRatingsAndReview() {
        func dated(_ year: String?) -> Song { song(gm) { $0.year = year } }
        func between(_ low: Int?, _ high: Int?, _ year: String?) -> Bool {
            matches(dated(year)) { $0.years.minimum = low; $0.years.maximum = high }
        }
        #expect(between(1980, 1989, "1985") && between(1980, 1989, "about 1985") && between(1989, nil, "1985-1990"))
        #expect(!between(1980, 1989, "1990") && !between(1980, nil, nil) && !between(nil, 1989, "unknown"))
        #expect(between(nil, nil, nil))

        let rated = song(gm) { $0.rating = 4; $0.needsReview = true }
        #expect(matches(rated) { $0.rating.minimum = 4 })
        #expect(!matches(rated) { $0.rating.minimum = 5 })
        #expect(!matches(rated) { $0.rating.maximum = 0 })
        #expect(matches(song(gm)) { $0.rating.maximum = 0 })
        #expect(matches(rated) { $0.needsReview = .required } && !matches(rated) { $0.needsReview = .excluded })

        var filter = FileFilter()
        filter.needsReview = .required
        #expect(!filter.hasAdvancedRules)
        filter.lastPlayed = .never
        #expect(filter.hasAdvancedRules)
    }

    @Test func dates() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func check(_ daysAgo: Double?, _ age: FileFilter.Age) -> Bool {
            var filter = FileFilter()
            filter.lastPlayed = age
            return filter.matches(song(gm, played: daysAgo.map { now.addingTimeInterval($0 * -86_400) }), now: now)
        }
        #expect(check(6, .withinDays(7)) && !check(8, .withinDays(7)) && !check(nil, .withinDays(7)))
        #expect(!check(6, .notWithinDays(7)) && check(8, .notWithinDays(7)) && check(nil, .notWithinDays(7)))
        #expect(check(nil, .never) && !check(6, .never))

        var filter = FileFilter()
        filter.dateAdded = .withinDays(1)
        #expect(filter.matches(song(gm, added: now.addingTimeInterval(-3600)), now: now))
        #expect(!filter.matches(song(gm, added: now.addingTimeInterval(-90_000)), now: now))
    }

    @Test func fileProperties() {
        // One 4/4 measure at 120 BPM lasts 2 seconds.
        #expect(matches(gm) { $0.duration.minimum = 2; $0.duration.maximum = 2 })
        #expect(!matches(gm) { $0.duration.minimum = 2.1 })
        #expect(!matches(gm) { $0.duration.maximum = 1.9 })
        #expect(matches(gm) { $0.formats = [0, 1] })
        #expect(!matches(gm) { $0.formats = [0] })
        #expect(!matches(gm) { $0.trackCount.minimum = 2 })
        #expect(matches(gm) { $0.usesSMPTETiming = false })
        #expect(!matches(gm) { $0.usesSMPTETiming = true })
        #expect(matches(analysis([], timing: .smpte(framesPerSecond: 25, ticksPerFrame: 40))) { $0.usesSMPTETiming = true })
    }

    @Test func notesAndVelocities() {
        let file = analysis([note(48, 20), note(72, 90)])
        #expect(matches(file) { $0.pitch.minimum = 48; $0.pitch.maximum = 72 })
        #expect(!matches(file) { $0.pitch.minimum = 49 })
        #expect(!matches(file) { $0.pitch.maximum = 71 })
        #expect(!matches(file) { $0.velocity.minimum = 21 })
        #expect(matches(file) { $0.peakPolyphony.minimum = 2 })
        #expect(!matches(file) { $0.peakPolyphony.maximum = 1 })
        // A file without notes has no range to compare.
        #expect(!matches(unknown) { $0.pitch.minimum = 0 })
    }

    @Test func timing() {
        let file = analysis([
            .meta(.tempo(microsecondsPerQuarter: 600_000)), .meta(.tempo(microsecondsPerQuarter: 400_000)),
            .meta(.keySignature(KeySignature(sharps: 0, isMinor: true)!)), .meta(.keySignature(.cMajor)),
            .meta(.timeSignature(TimeSignature(numerator: 6, denominator: 8, clocksPerClick: 24, notated32ndsPerQuarter: 8))),
        ])
        #expect(matches(file) { $0.tempo.minimum = 140 })
        #expect(!matches(file) { $0.tempo.minimum = 151 })
        #expect(!matches(file) { $0.tempo.maximum = 99 })
        // Files without a tempo play at 120 BPM.
        #expect(matches(gm) { $0.tempo.minimum = 120; $0.tempo.maximum = 120 })
        #expect(matches(file) { $0.keys = ["Am"] } && matches(file) { $0.keys = ["C", "G"] })
        #expect(!matches(file) { $0.keys = ["G"] })
        #expect(matches(file) { $0.timeSignature = FileFilter.meter("6/8") })
        #expect(!matches(file) { $0.timeSignature = FileFilter.meter("3/4") })
    }

    @Test func events() {
        let file = analysis([control(1, 7, 100), control(2, 10, 64), .channel(0, .channelAftertouch(5))])
        #expect(matches(file) { $0.controllers = [7, 10] })
        #expect(!matches(file) { $0.controllers = [7, 11] })
        #expect(matches(file) { $0.aftertouch = .required; $0.polyAftertouch = .excluded })
        #expect(!matches(file) { $0.polyAftertouch = .required })
        #expect(matches(gs) { $0.sysEx = [0xF0, 0x41, 0x10, 0x42] })
        #expect(matches(gs) { $0.sysEx = [0x41, 0xF7] })
        // Bytes must line up: this is part of "41 10 42" shifted by half a byte.
        #expect(!matches(gs) { $0.sysEx = [0x11, 0x04] })
    }

    @Test func textSearch() {
        let file = analysis([text(.trackName, "Lead Guitar"), text(.lyric, "Hel"), text(.lyric, "lo\r"), program(1, 0), gmOn])
        #expect(matches(file) { $0.text = " lead GUITAR " })
        #expect(matches(file) { $0.text = "hello" })
        #expect(matches(file) { $0.text = "grand piano" })
        #expect(!matches(file) { $0.text = "bass" })
    }

    @Test func readsTypedValues() {
        #expect(["C4", "60", "D#3", "Bb2", "Cb4", "C-1", "G9"].map(FileFilter.note) == [60, 60, 51, 46, 59, 0, 127])
        #expect(["128", "-1", "H4", "C", "G#9", "Cb-1", ""].allSatisfy { FileFilter.note($0) == nil })
        #expect(["90", "1:30", "1:30:00", "0:02.5"].map(FileFilter.duration) == [90, 90, 5400, 2.5])
        #expect(["", ":", "1:", "-5", "a", "1:2:3:4", "nan", "inf"].allSatisfy { FileFilter.duration($0) == nil })
        #expect(FileFilter.meter("12/8") == .init(numerator: 12, denominator: 8))
        #expect(["4", "4/3", "0/4", "4/4/4", "256/4"].allSatisfy { FileFilter.meter($0) == nil })
        #expect(FileFilter.controllers("7, 10 64") == [7, 10, 64])
        #expect(["", "7, x", "128"].allSatisfy { FileFilter.controllers($0) == nil })
        #expect(FileFilter.bytes("41 10 42") == [0x41, 0x10, 0x42])
        #expect(FileFilter.bytes("f041") == [0xF0, 0x41])
        #expect(["", "4", "4g", "4 1 0"].allSatisfy { FileFilter.bytes($0) == nil })
    }
}

@Suite struct FileDateFilterTests {
    private func song(_ dates: [(created: String?, modified: String?)]) -> Song {
        func date(_ text: String?) -> Date? {
            let parts = text?.split(separator: "-").compactMap { Int($0) }
            return parts.flatMap {
                Calendar(identifier: .gregorian).date(from: DateComponents(year: $0[0], month: $0[1], day: $0[2], hour: 23, minute: 59))
            }
        }
        let base = MIDIArchivistCoreTests.song(analysis([]))
        return Song(id: 1, fileName: "a.mid", hash: Data(), byteCount: 0, dateAdded: .now, lastPlayed: nil, libraryPath: nil, facts: base.facts,
                    details: base.details, notes: "", locations: dates.enumerated().map {
            Song.Location(id: Int64($0), path: "/\($0).mid", accessID: nil, created: date($1.created), modified: date($1.modified), dateAdded: .now)
        })
    }

    private func bounds(_ low: String?, _ high: String?) -> FileFilter.Bounds<PartialDate> {
        .init(minimum: low.flatMap(PartialDate.init), maximum: high.flatMap(PartialDate.init))
    }

    @Test(arguments: [("1996", "1996"), ("1996-5", "1996-05"), ("1996/05/31", "1996-05-31"), ("2000-02-29", "2000-02-29")])
    func datesAreRead(text: String, result: String) { #expect(PartialDate(text)?.description == result) }

    @Test(arguments: ["", "96", "1996-13", "1999-02-29", "5/31/1996", "1996-", "0000", "1996-05-31-1"])
    func otherTextIsRefused(text: String) { #expect(PartialDate(text) == nil) }

    @Test(arguments: [
        (nil, "1996", true), (nil, "1996-05", true), (nil, "1996-05-31", true), (nil, "1996-05-30", false), (nil, "1995", false),
        ("1996", nil, true), ("1996-05-31", nil, true), ("1996-06", nil, false), ("1997", nil, false), ("1996", "1996", true),
        ("1990", "1995-12", false),
    ] as [(String?, String?, Bool)])
    func bothEndsAreIncluded(low: String?, high: String?, isMatch: Bool) {
        let song = song([(nil, "1996-05-31")])
        #expect(matches(song) { $0.modified = bounds(low, high) } == isMatch)
        #expect(!matches(song) { $0.created = bounds(low, high) })
    }

    @Test func oneCopyMustMatchBothDates() {
        let song = song([("1996-01-01", "1997-01-01"), ("2003-01-01", "1995-01-01")])
        #expect(matches(song) { $0.created = bounds("2003", nil); $0.modified = bounds(nil, "1995") })
        #expect(!matches(song) { $0.created = bounds(nil, "1996"); $0.modified = bounds(nil, "1995") })
    }

    @Test func matchesOfAKind() {
        func match(_ kind: SongMatch.Kind, isDismissed: Bool = false) -> SongMatch {
            SongMatch(id: 2, kind: kind, evidence: .sharedNotes(80), isDismissed: isDismissed)
        }
        var song = song([(nil, nil)])
        song.matches = [match(.related), match(.probablySame, isDismissed: true)]
        #expect(matches(song) { $0.duplicates = [.related] } && matches(song) { $0.duplicates = [.derivative, .related] })
        #expect(!matches(song) { $0.duplicates = [.probablySame] } && !matches(song) { $0.duplicates = [.none] })
        song.matches = [match(.derivative, isDismissed: true)]
        #expect(matches(song) { $0.duplicates = [.none] } && !matches(song) { $0.duplicates = [.derivative] })
    }

    @Test func exactCopies() {
        let one = song([(nil, nil)]), two = song([(nil, nil), (nil, nil)])
        #expect(matches(two) { $0.duplicates = [.exactCopies] } && !matches(one) { $0.duplicates = [.exactCopies] })
        #expect(matches(one) { $0.duplicates = [.none] } && !matches(two) { $0.duplicates = [.none] })
        var filter = FileFilter()
        filter.duplicates = [.exactCopies]
        #expect(filter.hasAdvancedRules)
    }
}
