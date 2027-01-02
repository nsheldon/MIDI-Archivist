import Foundation
import Testing
@testable import MIDIArchivistCore

/// The same numbers every time.
private struct Numbers: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state &+= 1
        return MusicFingerprint.hash([Int(state)])
    }
}

private struct Note {
    var length: Int
    var pitch: Int
}

private func tune(_ seed: UInt64, _ count: Int) -> [Note] {
    var numbers = Numbers(state: seed * 1_000_000)
    return (0..<count).map { _ in Note(length: [24, 48, 96, 144].randomElement(using: &numbers)!, pitch: .random(in: 50...75, using: &numbers)) }
}

private func file(_ notes: [Note], resolution: Int = 96, channel: Int = 0, velocity: Int = 90, tempo: Int = 500_000) -> MIDIFile {
    let events = [MIDIEvent(delta: 0, kind: .meta(.tempo(microsecondsPerQuarter: tempo)))] + notes.flatMap { note in
        [MIDIEvent(delta: 0, kind: .channel(channel, .noteOn(note: note.pitch, velocity: velocity))),
         MIDIEvent(delta: note.length * resolution / 96, kind: .channel(channel, .noteOff(note: note.pitch, velocity: 0)))]
    }
    return MIDIFile(format: 0, timing: .ticksPerQuarter(resolution), tracks: [MIDITrack(events: events)], repairs: [])
}

private func match(_ a: MIDIFile, _ b: MIDIFile, names: [String] = ["One thing", "Another"], lengths: [Double] = [60, 90],
                   lyrics: [String?] = [nil, nil]) throws -> SongMatcher.Pair? {
    let songs = [a, b].enumerated().map { index, file in
        SongMatcher.Input(id: Int64(index + 1), fileName: names[index], title: nil, duration: lengths[index],
                          fingerprint: MusicFingerprint(file, lyrics: lyrics[index]))
    }
    let pairs = try SongMatcher.pairs(songs)
    #expect(pairs.count <= 1)
    return pairs.first
}

/// The number of notes, or 0 if the songs matched in another way.
private func length(_ pair: SongMatcher.Pair?, isTransposed: Bool, hasSameName: Bool) -> Int {
    if case .melody(let count, isTransposed, hasSameName) = pair?.evidence { count } else { 0 }
}

private func transposed(_ notes: [Note], _ shift: Int) -> [Note] { notes.map { Note(length: $0.length, pitch: $0.pitch + shift) } }

@Suite struct SongMatcherTests {
    private let song = tune(1, 200), other = tune(2, 200)

    @Test func tempoVolumeAndResolutionDoNotMatter() throws {
        let pair = try match(file(song), file(song, resolution: 480, velocity: 50, tempo: 300_000))
        #expect(pair == .init(first: 1, second: 2, kind: .probablySame, evidence: .sameNotes))
    }

    @Test func anotherChannelOrAFewChangesAreProbablyTheSame() throws {
        #expect(try match(file(song), file(song, channel: 5))?.evidence == .sharedNotes(100))
        var changed = song
        changed[50].pitch += 1
        #expect(try match(file(song), file(changed))?.kind == .probablySame)
    }

    @Test func excerptsAreRelated() throws {
        let pair = try match(file(song), file(Array(song[40..<100])))
        #expect(pair?.kind == .related && pair?.evidence == .sharedNotes(100))
    }

    @Test func aThirdOfTheNotesIsRelatedOnlyWithTheSameNameOrLength() throws {
        let mixed = file(Array(song[..<80]) + Array(other[..<120]))
        #expect(try match(file(song), mixed)?.kind == .derivative)
        #expect(try match(file(song), mixed, names: ["My Song (GM)", "my_song_2.mid"])?.kind == .related)
        #expect(try match(file(song), mixed, lengths: [100, 101])?.kind == .related)
    }

    @Test func melodiesAreFoundInOtherKeys() throws {
        let quote = file(other + transposed(Array(song[20..<60]), 5))
        // The rhythm at the edges depends on the notes around the quote.
        let long = try match(file(song), quote)
        #expect(long?.kind == .derivative && (39...41).contains(length(long, isTransposed: true, hasSameName: false)))
        // A short one is only enough with the same name.
        let short = file(other + transposed(Array(song[20..<36]), 5))
        #expect(try match(file(song), short) == nil)
        let named = try match(file(song), short, names: ["Greensleeves", "GREENSLEEVES (XG)"])
        #expect(named?.kind == .derivative && (15...17).contains(length(named, isTransposed: true, hasSameName: true)))
        let sameKey = try match(file(song), file(other + song[20..<60]))
        #expect((39...41).contains(length(sameKey, isTransposed: false, hasSameName: false)))
    }

    @Test func unrelatedAndSimpleMusicDoesNotMatch() throws {
        #expect(try match(file(song), file(other)) == nil)
        let riff = (0..<60).map { Note(length: 48, pitch: [50, 57, 53, 62][$0 % 4]) }
        #expect(try match(file(song + riff), file(other + transposed(riff, 2))) == nil)
        #expect(try match(file([]), file([])) == nil)
        // Drums have no melody.
        #expect(try match(file(song, channel: 9), file(Array(song[..<150]), channel: 9)) == nil)
    }

    @Test func lyrics() throws {
        let words = (1...80).map { "word\($0)" }
        let pair = try match(file(song), file(other), lyrics: [words.joined(separator: " "), words[10...].joined(separator: ",\n").uppercased()])
        #expect(pair?.kind == .derivative && pair?.evidence == .lyrics(100))
        #expect(try match(file(song), file(other), lyrics: ["la la la", "la la la"]) == nil)
    }

    @Test func namesInManyFilesDoNotCount() throws {
        let quote = file(other + transposed(Array(song[20..<36]), 5))
        func pairs(_ count: Int) throws -> Int {
            let more = (0..<count).map { file(tune(UInt64($0) + 10, 200)) }
            return try SongMatcher.pairs(([file(song), quote] + more).enumerated().map {
                .init(id: Int64($0), fileName: "\($0)", title: "Demo song", duration: Double($0), fingerprint: MusicFingerprint($1, lyrics: nil))
            }).count
        }
        #expect(try pairs(4) == 1 && pairs(5) == 0)
    }

    @Test(arguments: [("Dust_In_The_Wind 2", "dustinwind"), ("Caf\u{E9} (GM).mid", "cafe"), ("01 - 02", "")])
    func names(name: String, key: String) { #expect(SongMatcher.key(name) == key) }

    @Test func fingerprintsCanBeStored() {
        for fingerprint in [MusicFingerprint(file(song), lyrics: String(repeating: "a b c d ", count: 20)), MusicFingerprint(file([]), lyrics: nil)] {
            #expect(MusicFingerprint(fingerprint.data) == fingerprint)
            for length in [0, 5, 20, fingerprint.data.count - 1] { #expect(MusicFingerprint(fingerprint.data.prefix(length)) == nil) }
        }
        // Old libraries need the same numbers. Raise `SongFacts.currentVersion` if this changes.
        #expect(MusicFingerprint.hash([1, 2, 3]) == 0x79632F029B09C9E5)
    }
}

@Suite struct ArchiveMatchTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: "ArchiveMatchTests-\(UUID().uuidString)")
    private var library: URL { root.appending(path: "Test.midiarchive") }

    /// A file with one track on one channel. `text` makes files with the same notes different.
    private func write(_ name: String, _ notes: [Note], _ text: String = "") throws -> ImportPlan.File {
        var track: [UInt8] = [0, 0xFF, 1, UInt8(text.utf8.count)] + Array(text.utf8)
        for note in notes { track += [0, 0x90, UInt8(note.pitch), 90, UInt8(note.length / 2), 0x80, UInt8(note.pitch), 0] }
        track += [0, 0xFF, 0x2F, 0]
        let data = Data(Array("MThd".utf8) + [0, 0, 0, 6, 0, 0, 0, 1, 0, 48] + Array("MTrk".utf8)
            + [0, 0, UInt8(track.count >> 8), UInt8(track.count & 0xFF)] + track)
        let url = root.appending(path: name)
        try data.write(to: url)
        return ImportPlan.File(url)
    }

    private func withLibrary(_ body: (Archive) async throws -> Void) async throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try await body(Archive.create(at: library))
    }

    @Test func matchesAreKeptUpToDate() async throws {
        try await withLibrary { archive in
            let a = tune(1, 100), b = tune(2, 100)
            let changed = try write("d.mid", b)
            _ = try await archive.importFiles([write("a.mid", a), write("b.mid", b), changed], copying: false)
            #expect(try await archive.updateMatches())
            #expect(try await !archive.updateMatches())
            #expect(try await archive.songs().allSatisfy(\.matches.isEmpty))

            _ = try await archive.importFiles([write("c.mid", a, "other")], copying: false)
            #expect(try await archive.updateMatches())
            var songs = try await archive.songs()
            #expect(songs.map { $0.matches.map(\.id) } == [[songs[2].id], [], [songs[0].id]])
            #expect(songs[0].matches[0].evidence == .sameNotes && songs[0].matches[0].kind == .probablySame)
            #expect(try await archive.song(songs[2].id) == songs[2])

            try await archive.setDismissed(true, songs[2].id, songs[0].id)
            _ = try await archive.importFiles([write("e.mid", a, "third")], copying: false)
            #expect(try await archive.updateMatches())
            songs = try await archive.songs()
            #expect(songs[0].matches.map(\.isDismissed) == [true, false] && songs[3].matches.allSatisfy { !$0.isDismissed })
            try await archive.setDismissed(false, songs[0].id, songs[2].id)
            #expect(try await archive.songs()[0].matches.allSatisfy { !$0.isDismissed })

            try await archive.remove([songs[2].id])
            #expect(try await archive.songs()[0].matches.map(\.id) == [songs[3].id])

            // Another app changed a file.
            let file = try write("e.mid", b, "new")
            try await archive.reread(songs[3].id, from: file.url)
            #expect(try await archive.updateMatches())
            songs = try await archive.songs()
            #expect(songs[0].matches.isEmpty && songs[1].matches.map(\.id) == [songs[2].id])
        }
    }

    @Test func librariesOfTheFirstVersionAreUpgraded() async throws {
        try await withLibrary { archive in
            let notes = tune(1, 100)
            _ = try await archive.importFiles([write("a.mid", notes), write("b.mid", notes, "other")], copying: true)
            let old = try await archive.songs()
            let database = try SQLiteDatabase(library.appending(path: "Archive.sqlite"), create: false)
            try database.script("""
                DROP TABLE fingerprint; DROP TABLE song_match; DROP TABLE dismissed_match;
                UPDATE song SET facts_version = 1; PRAGMA user_version = 1;
                """)
            let upgraded = try await Archive.open(library)
            #expect(try await !upgraded.updateMatches())
            try await upgraded.analyzeOutdated()
            #expect(try await upgraded.updateMatches())
            var songs = try await upgraded.songs()
            #expect(songs.allSatisfy { $0.matches.count == 1 })
            for index in songs.indices { songs[index].matches = [] }
            #expect(songs == old)
            #expect(try database.rows("PRAGMA user_version") { $0.int(0) } == [ArchiveSchema.version])
        }
    }
}
