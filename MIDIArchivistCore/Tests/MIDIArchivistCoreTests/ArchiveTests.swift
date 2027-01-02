import Foundation
import Testing
@testable import MIDIArchivistCore

/// A small song. The text makes each one different.
private func midi(_ text: String, sysEx: [UInt8] = [], extra: [UInt8] = []) -> Data {
    func meta(_ type: UInt8, _ bytes: [UInt8]) -> [UInt8] { [0, 0xFF, type, UInt8(bytes.count)] + bytes }
    var track = meta(3, Array(text.utf8)) + meta(0x51, [0x07, 0xA1, 0x20]) + meta(0x58, [6, 3, 24, 8]) + meta(0x59, [0xFD, 1])
    if !sysEx.isEmpty { track += [0, 0xF0, UInt8(sysEx.count + 1)] + sysEx + [0xF7] }
    track += [0, 0xC0, 5, 0, 0xB0, 7, 100, 0, 0x90, 60, 100, 96, 0x80, 60, 0] + extra + meta(0x2F, [])
    return Data(Array("MThd".utf8) + [0, 0, 0, 6, 0, 0, 0, 1, 0, 96] + Array("MTrk".utf8) + [0, 0, 0, UInt8(track.count)] + track)
}

@Suite struct ArchiveTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: "ArchiveTests-\(UUID().uuidString)")
    private var library: URL { root.appending(path: "Test.midiarchive") }

    /// Runs a test with an empty library, and deletes everything afterward.
    private func withLibrary(_ body: (Archive) async throws -> Void) async throws {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try await body(Archive.create(at: library))
    }

    private func write(_ path: String, _ data: Data) throws -> URL {
        let url = root.appending(path: path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url)
        return url
    }

    private func file(_ path: String, _ text: String, _ genre: String? = nil, _ subGenre: String? = nil,
                      _ album: String? = nil) throws -> ImportPlan.File {
        ImportPlan.File(url: try write(path, midi(text)), genre: genre, subGenre: subGenre, album: album)
    }

    /// Everything in the library's folders, with the names that are on the disk.
    private func libraryFiles() throws -> [String] {
        let files = library.appending(path: "Files").path(percentEncoded: false)
        return try FileManager.default.subpathsOfDirectory(atPath: files).filter { $0.lowercased().hasSuffix(".mid") }.sorted()
    }

    private func folders() throws -> [String] {
        try FileManager.default.subpathsOfDirectory(atPath: library.appending(path: "Files").path(percentEncoded: false))
            .filter { !$0.lowercased().hasSuffix(".mid") }.sorted()
    }

    private var incoming: [String] {
        get throws { try FileManager.default.contentsOfDirectory(atPath: library.appending(path: "Incoming").path(percentEncoded: false)) }
    }

    // MARK: Importing

    @Test func copiesGoInFoldersByGenre() async throws {
        try await withLibrary { archive in
            let report = try await archive.importFiles([
                file("a.mid", "a"), file("b.mid", "b", "Rock"), file("c.mid", "c", "Rock", nil, "Live"),
                file("d.mid", "d", "Rock", "Surf", "Waves"), file("e.mid", "e", "AC/DC: Best", ".hidden"),
            ], copying: true)
            #expect(report.added.count == 5)
            #expect(report.problems.isEmpty && report.stopReason == nil)
            #expect(try libraryFiles() == ["AC-DC- Best/_hidden/e.mid", "Rock/Live/c.mid", "Rock/Surf/Waves/d.mid", "Rock/b.mid",
                                           "Unsorted/a.mid"])
            #expect(try incoming.isEmpty)
            // Only the folder's name changes.
            #expect(try await archive.songs().last?.details.genre == "AC/DC: Best")
        }
    }

    @Test func everythingIsThereAfterOpeningAgain() async throws {
        try await withLibrary { archive in
            let data = midi("Caf\u{E9} \u{1F3B9}", sysEx: [0x43, 0x10, 0x4C, 0, 0, 0x7E, 0], extra: [0, 0xFF, 1, 3, 65, 0, 66, 0, 0xD0, 9])
            let source = try write("song.mid", data)
            _ = await archive.importFiles([ImportPlan.File(source)], copying: true)
            let id = try await archive.songs()[0].id
            try await archive.update([id]) {
                $0.title = "  New title "
                $0.copyright = ""
                $0.instruments = ["MU80", "mu80", "SC-55"]
                (($0.genre, $0.subGenre), $0.album) = (("Games", "PC"), "Doom")
                $0.trackNumber = 3
                $0.people = [.writer: ["B", "A"], .originalArtist: ["C"], .performer: [" "]]
                ($0.publisher, $0.year, $0.license, $0.source) = ("P", "about 1993", "L", "S")
                ($0.catalogNumber, $0.madeFor, $0.madeWith, $0.version) = ("Op. 1", "SC-88", "Cakewalk", "2")
                $0.keywords = ["Fast", "loud", "fast"]
                $0.rating = 9
                $0.needsReview = true
            }
            try await archive.setNotes(rtf: Data([1, 2]), plain: "A note", of: id)
            try await archive.markPlayed(id)

            let before = try await archive.songs()
            let after = try await Archive.open(library).songs()
            #expect(after == before)
            let song = after[0]
            let facts = SongFacts(FileAnalysis(try MIDIFile(data: data)))
            #expect(song.facts == facts)
            #expect(song.title == "New title" && song.copyright == "" && song.instruments == ["MU80", "SC-55"])
            #expect(song.details.people == [.writer: ["B", "A"], .originalArtist: ["C"]])
            #expect(song.details.keywords == ["Fast", "loud"])
            #expect(song.details.rating == 5 && song.details.year == "about 1993" && song.details.needsReview)
            #expect(song.notes == "A note" && song.lastPlayed != nil)
            #expect(try await archive.formattedNotes(of: id) == Data([1, 2]))
            #expect(try Data(contentsOf: archive.file(of: song)!) == data)
        }
    }

    @Test func copiesKeepTheDates() async throws {
        try await withLibrary { archive in
            let item = try file("a.mid", "a")
            let created = Date(timeIntervalSince1970: 800_000_000), modified = Date(timeIntervalSince1970: 900_000_000)
            try FileManager.default.setAttributes([.creationDate: created, .modificationDate: modified],
                                                  ofItemAtPath: item.url.path(percentEncoded: false))
            _ = await archive.importFiles([item], copying: true)
            let song = try await archive.songs()[0]
            #expect(song.locations[0].created == created && song.locations[0].modified == modified)
            let copy = try archive.file(of: song)!.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
            #expect(copy.creationDate == created && copy.contentModificationDate == modified)
        }
    }

    @Test func exactCopiesAreMerged() async throws {
        try await withLibrary { archive in
            let files = [try file("one/a.mid", "same"), try file("two/b.mid", "same", "Rock"), try file("c.mid", "other")]
            let report = await archive.importFiles(files, copying: true)
            #expect(report.added.count == 2 && report.merged.count == 1)
            let songs = try await archive.songs()
            #expect(songs[0].fileName == "a.mid")
            #expect(songs[0].locations.map { ($0.path as NSString).lastPathComponent } == ["a.mid", "b.mid"])
            // The song had no genre, so it gets the copy's.
            #expect(try libraryFiles() == ["Rock/a.mid", "Unsorted/c.mid"])

            let again = await archive.importFiles(files, copying: true)
            #expect(again.known.count == 3 && again.songs.count == 3)
            #expect(try await archive.songs().map(\.locations.count) == [2, 1])
        }
    }

    @Test func differentSongsCanShareAName() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("1/Song.mid", "a", "Rock"), file("2/song.MID", "b", "rock"),
                                           file("3/Song.mid", "c", "ROCK")], copying: true)
            #expect(try libraryFiles() == ["Rock/Song 3.mid", "Rock/Song.mid", "Rock/song 2.MID"])
            #expect(Set(try await archive.songs().map(\.details.genre)) == ["Rock"])
        }
    }

    @Test func withoutCopyingOnlyTheLocationIsKept() async throws {
        try await withLibrary { archive in
            let item = try file("a.mid", "a", "Rock")
            _ = await archive.importFiles([item], copying: false, access: [ArchiveAccess(root, bookmark: Data([7]))])
            var song = try await archive.songs()[0]
            #expect(song.libraryPath == nil)
            #expect(try libraryFiles().isEmpty)
            let accessID = try #require(song.locations[0].accessID)
            let access = try #require(try await archive.access(accessID))
            #expect(access.bookmark == Data([7]))
            // The folder was moved.
            #expect(access.file(at: song.locations[0], from: URL(filePath: "/new")).path == "/new/a.mid")
            try await archive.update([song.id]) { $0.genre = "Jazz" }
            #expect(try Data(contentsOf: item.url) == midi("a"))

            // The original was edited, so the song keeps its details and gets the new contents.
            try midi("b").write(to: item.url)
            let report = await archive.importFiles([item], copying: false)
            #expect(report.updated == [song.id])
            song = try await archive.songs()[0]
            #expect(song.facts.title == "b" && song.details.genre == "Jazz")

            // Importing with copying on adds the missing copy.
            _ = await archive.importFiles([item], copying: true)
            #expect(try libraryFiles() == ["Jazz/a.mid"])
        }
    }

    @Test func badFilesAreReported() async throws {
        try await withLibrary { archive in
            let bad = ImportPlan.File(try write("bad.mid", Data("nope".utf8)))
            let missing = ImportPlan.File(root.appending(path: "missing.mid"))
            let report = try await archive.importFiles([bad, file("a.mid", "a"), missing], copying: true)
            #expect(report.added.count == 1)
            #expect(report.problems.map(\.fileName) == ["bad.mid", "missing.mid"])
            #expect(try incoming.isEmpty)
        }
    }

    @Test func libraryFilesAreNotImportedAgain() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a")], copying: true)
            let copy = try await archive.file(of: archive.songs()[0])!
            let report = await archive.importFiles([ImportPlan.File(copy)], copying: true)
            #expect(report.known.count == 1)
            #expect(try await archive.songs()[0].locations.count == 1)
        }
    }

    @Test func foundFilesReplaceMissingOnes() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a"), file("b.mid", "b")], copying: false)
            let song = try await archive.songs()[0], old = song.locations.map(\.id)
            let same = try write("moved/a.mid", midi("a")), changed = try write("moved/a2.mid", midi("a2"))
            #expect(try await archive.locate(song.id, at: same, access: ArchiveAccess(same, bookmark: Data([1])), replacing: old,
                                             acceptingChanges: false))
            var found = try #require(try await archive.song(song.id))
            #expect(found.locations.count == 1 && found.locations[0].path.hasSuffix("moved/a.mid"))
            #expect(found.locations[0].accessID != nil)

            #expect(try await !archive.locate(song.id, at: changed, access: nil, replacing: [], acceptingChanges: false))
            #expect(try await archive.song(song.id) == found)
            #expect(try await archive.locate(song.id, at: changed, access: nil, replacing: [], acceptingChanges: true))
            found = try #require(try await archive.song(song.id))
            #expect(found.facts.title == "a2" && found.locations.count == 2)

            let other = root.appending(path: "b.mid")
            await #expect(throws: ArchiveError.otherSong("b.mid")) {
                try await archive.locate(song.id, at: other, access: nil, replacing: [], acceptingChanges: true)
            }
        }
    }

    @Test func changedFilesAreReadAgain() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a")], copying: true)
            let song = try await archive.songs()[0], copy = try #require(archive.file(of: song))
            try midi("edited").write(to: copy)
            try await archive.reread(song.id, from: copy)
            let after = try await archive.songs()[0]
            #expect(after.facts.title == "edited" && after.hash != song.hash && after.byteCount == midi("edited").count)
        }
    }

    // MARK: Organizing

    @Test func renamingMovesFilesAndRemovesEmptyFolders() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rok", "Surf", "Waves"), file("b.mid", "b", "Rok"),
                                           file("c.mid", "c", "Jazz")], copying: true)
            let ids = try await archive.songs().filter { $0.details.genre == "Rok" }.map(\.id)
            #expect(try await archive.update(ids) { $0.genre = "Rock" }.isEmpty)
            #expect(try folders() == ["Jazz", "Rock", "Rock/Surf", "Rock/Surf/Waves"])
            // To a genre that exists, with other capital letters.
            try await archive.update(ids) { $0.genre = "JAZZ" }
            #expect(try libraryFiles() == ["Jazz/Surf/Waves/a.mid", "Jazz/b.mid", "Jazz/c.mid"])
            #expect(try folders() == ["Jazz", "Jazz/Surf", "Jazz/Surf/Waves"])
        }
    }

    @Test func capitalLettersCanChange() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "rock", "surf"), file("b.mid", "b", "rock")], copying: true)
            try await archive.update(archive.songs().map(\.id)) { $0.genre = "Rock" }
            #expect(try libraryFiles() == ["Rock/b.mid", "Rock/surf/a.mid"])
            let songs = try await archive.songs()
            #expect(songs.map(\.libraryPath) == ["Files/Rock/surf/a.mid", "Files/Rock/b.mid"])
            #expect(songs.allSatisfy { FileManager.default.fileExists(atPath: archive.file(of: $0)!.path(percentEncoded: false)) })
        }
    }

    @Test func keywordsAreRenamedAndMerged() async throws {
        try await withLibrary { archive in
            let ids = try await archive.importFiles([file("a.mid", "a"), file("b.mid", "b"), file("c.mid", "c")], copying: false).added
            func set(_ keywords: [[String]]) async throws {
                for (id, names) in zip(ids, keywords) { try await archive.update([id]) { $0.keywords = names } }
            }
            func replace(_ old: [String], _ new: String?) async throws { try await archive.update(ids) { $0.replaceKeywords(old, with: new) } }
            func keywords() async throws -> [[String]] { try await archive.songs().map(\.details.keywords) }

            try await set([["Live", "jazz", "Fast"], ["Jazz"], ["Fast"]])
            #expect(try await keywords() == [["Live", "jazz", "Fast"], ["jazz"], ["Fast"]])
            let before = Dictionary(uniqueKeysWithValues: try await archive.songs().map { ($0.id, $0.details) })
            // Only the capital letters change.
            try await replace(["jazz"], "Jazz")
            #expect(try await keywords() == [["Live", "Jazz", "Fast"], ["Jazz"], ["Fast"]])
            try await replace(["JAZZ", "Live"], "fast")
            #expect(try await keywords() == [["fast"], ["fast"], ["fast"]])
            _ = try await archive.restore(before)
            #expect(try await keywords() == [["Live", "jazz", "Fast"], ["jazz"], ["Fast"]])

            try await replace(["jazz"], nil)
            #expect(try await keywords() == [["Live", "Fast"], [], ["Fast"]])
            // The old spelling is gone, because no song has it.
            try await set([["Live"], ["JAZZ"]])
            #expect(try await keywords() == [["Live"], ["JAZZ"], ["Fast"]])
        }
    }

    @Test func fieldsAreEditedAsText() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock"), file("b.mid", "b", "Rock")], copying: true)
            let ids = try await archive.songs().map(\.id)
            func set(_ field: DetailField, _ text: String, _ old: String = "", _ songs: [Song.ID]? = nil) async throws {
                #expect(try await archive.set(field, to: text, replacing: old, of: songs ?? ids).isEmpty)
            }
            func shared(_ field: DetailField) async throws -> DetailField.Shared { field.shared(by: try await archive.songs()) }

            for field in DetailField.allCases where ![.trackNumber, .keywords, .genre].contains(field) {
                try await set(field, " x ")
                #expect(try await shared(field) == .init(text: "x", isMixed: false), "\(field)")
                try await set(field, "")
                #expect(try await shared(field) == .init(text: "", isMixed: false), "\(field)")
            }
            try await set(.writers, "Bach, J. S.; B ;; b")
            #expect(try await archive.songs()[0].details.people == [.writer: ["Bach, J. S.", "B"]])
            #expect(try await shared(.writers).text == "Bach, J. S.; B")
            try await set(.trackNumber, "7")
            try await set(.trackNumber, "x")
            #expect(try await shared(.trackNumber).text == "7")

            // Each song keeps the keywords that the others don't have.
            try await set(.keywords, "Fast, Loud", "", [ids[0]])
            try await set(.keywords, "slow, fast", "", [ids[1]])
            #expect(try await shared(.keywords) == .init(text: "Fast", isMixed: true))
            try await set(.keywords, "Live", "Fast")
            #expect(try await archive.songs().map(\.details.keywords) == [["Live", "Loud"], ["Live", "slow"]])

            // The file's own value comes back, whether it is typed or asked for.
            try await set(.title, "a", "", [ids[0]])
            #expect(try await archive.songs()[0].details.title == nil)
            #expect(try await shared(.title) == .init(text: "", isMixed: true))
            #expect(DetailField.title.replacesFileValue(of: try await archive.songs()[1]))
            _ = try await archive.useFileValue(.title, of: ids)
            #expect(try await archive.songs().map(\.title) == ["a", "b"])
        }
    }

    @Test func detailsCanBeRestored() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock", "Surf"), file("b.mid", "b", "Jazz")], copying: true)
            let before = try await archive.songs(), files = try libraryFiles()
            _ = try await archive.set(.genre, to: "jazz", replacing: "Rock", of: [before[0].id])
            #expect(try libraryFiles() == ["Jazz/Surf/a.mid", "Jazz/b.mid"])
            _ = try await archive.restore(Dictionary(uniqueKeysWithValues: before.map { ($0.id, $0.details) }))
            #expect(try await archive.songs() == before)
            #expect(try libraryFiles() == files)
        }
    }

    @Test func removingKeepsTheOriginal() async throws {
        try await withLibrary { archive in
            let item = try file("a.mid", "a", "Rock", nil, "Live")
            _ = await archive.importFiles([item], copying: true)
            let id = try await archive.songs()[0].id
            try await archive.setNotes(rtf: nil, plain: "x", of: id)
            let trash = root.appending(path: "trashed.mid")
            try await archive.remove([id]) { try FileManager.default.moveItem(at: $0, to: trash) }
            #expect(try await archive.songs().isEmpty)
            #expect(try folders().isEmpty)
            #expect(try Data(contentsOf: trash) == midi("a"))
            #expect(try Data(contentsOf: item.url) == midi("a"))
        }
    }

    // MARK: Interruptions

    @Test func aCrashBeforeMovingIsFinishedLater() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock"), file("b.mid", "b", "Rock")], copying: true)
            try await archive.saveDetails(archive.songs().map(\.id)) { $0.genre = "Jazz" }
            #expect(try libraryFiles() == ["Rock/a.mid", "Rock/b.mid"])
            let songs = try await Archive.open(library).songs()
            #expect(try libraryFiles() == ["Jazz/a.mid", "Jazz/b.mid"])
            #expect(songs.map(\.libraryPath) == ["Files/Jazz/a.mid", "Files/Jazz/b.mid"])
        }
    }

    @Test func aCrashAfterMovingIsNoticed() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock")], copying: true)
            try await archive.saveDetails(archive.songs().map(\.id)) { $0.genre = "Jazz" }
            let files = library.appending(path: "Files")
            try FileManager.default.moveItem(at: files.appending(path: "Rock"), to: files.appending(path: "Jazz"))
            let reopened = try await Archive.open(library)
            #expect(try await reopened.songs()[0].libraryPath == "Files/Jazz/a.mid")
        }
    }

    @Test func aFileInTheWayIsNotReplaced() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock")], copying: true)
            try await archive.saveDetails(archive.songs().map(\.id)) { $0.genre = "Jazz" }
            let other = try write("Test.midiarchive/Files/Jazz/a.mid", Data("other".utf8))
            let reopened = try await Archive.open(library)
            #expect(try await reopened.songs()[0].libraryPath == "Files/Jazz/a 2.mid")
            #expect(try Data(contentsOf: other) == Data("other".utf8))
        }
    }

    @Test func unfinishedCopiesAreCleanedUp() async throws {
        try await withLibrary { _ in
            _ = try write("Test.midiarchive/Incoming/left.mid", midi("x"))
            _ = try await Archive.open(library)
            #expect(try incoming.isEmpty)
        }
    }

    @Test func aFileThatCannotMoveStaysUsable() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a", "Rock")], copying: true)
            // A file where the folder should go.
            let blocker = try write("Test.midiarchive/Files/Jazz", Data())
            let id = try await archive.songs()[0].id
            #expect(try await archive.update([id]) { $0.genre = "Jazz" }.count == 1)
            let song = try await archive.songs()[0]
            #expect(song.details.genre == "Jazz" && song.libraryPath == "Files/Rock/a.mid")
            try FileManager.default.removeItem(at: blocker)
            #expect(try await Archive.open(library).songs()[0].libraryPath == "Files/Jazz/a.mid")
        }
    }

    // MARK: Opening

    @Test func otherFoldersAndNewerLibrariesAreRefused() async throws {
        try await withLibrary { _ in
            await #expect(throws: ArchiveError.notALibrary(root.lastPathComponent)) { try await Archive.open(root) }
            let database = try SQLiteDatabase(library.appending(path: "Archive.sqlite"), create: false)
            try database.script("PRAGMA user_version = 99")
            await #expect(throws: ArchiveError.newerVersion("Test.midiarchive")) { try await Archive.open(library) }
            #expect(throws: (any Error).self) { try Archive.create(at: library) }
            #expect(FileManager.default.fileExists(atPath: library.path(percentEncoded: false)))
        }
    }

    @Test func outdatedFactsAreReadAgain() async throws {
        try await withLibrary { archive in
            _ = try await archive.importFiles([file("a.mid", "a")], copying: true)
            let database = try SQLiteDatabase(library.appending(path: "Archive.sqlite"), create: false)
            try database.run("UPDATE song SET facts_version = 0, format = 9")
            try await archive.analyzeOutdated()
            let facts = SongFacts(FileAnalysis(try MIDIFile(data: midi("a"))))
            #expect(try await archive.songs()[0].facts == facts)
        }
    }

    @Test func outdatedFactsOfOriginalsAreReadAgain() async throws {
        try await withLibrary { archive in
            let files = try [file("a.mid", "a"), file("b.mid", "b"), file("c.mid", "c")]
            _ = try await archive.importFiles(files, copying: false)
            let old = try await archive.songs()
            let database = try SQLiteDatabase(library.appending(path: "Archive.sqlite"), create: false)
            try database.run("UPDATE song SET facts_version = 0, format = 9")
            // There is no copy to read.
            try await archive.analyzeOutdated()
            #expect(try await archive.songs().allSatisfy { $0.facts.version == 0 })

            try await archive.analyzeOutdated(old[0].id, from: files[0].url)
            // Another app changed this one, and made the last one the same as the first.
            try midi("new").write(to: files[1].url)
            try await archive.analyzeOutdated(old[1].id, from: files[1].url)
            try midi("a").write(to: files[2].url)
            await #expect(throws: ArchiveError.otherSong("a.mid")) { try await archive.analyzeOutdated(old[2].id, from: files[2].url) }

            let songs = try await archive.songs()
            #expect(songs[0] == old[0])
            let new = SongFacts(FileAnalysis(try MIDIFile(data: midi("new"))))
            #expect(songs[1].hash != old[1].hash && songs[1].facts == new)
            #expect(songs[2].hash == old[2].hash && songs[2].facts.version == 0)
        }
    }
}

@Suite struct ImportPlanTests {
    private func withPlan(_ root: String, _ paths: [String], _ body: (inout ImportPlan) -> Void) throws {
        let parent = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: parent) }
        let folder = parent.appending(path: root, directoryHint: .isDirectory)
        for path in paths {
            let url = folder.appending(path: path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data().write(to: url)
        }
        var plan = ImportPlan(folder, FolderScan(folder))
        body(&plan)
    }

    private func places(_ plan: ImportPlan) -> [[String?]] { plan.files.map { [$0.genre, $0.subGenre, $0.album] } }

    @Test func eachGenreHasItsOwnChoice() throws {
        try withPlan("MIDIs", ["Games/Doom/e1.mid", "Rock/a.mid", "Show/TV/b.mid", "Show/TV/Hits/c.mid"]) { plan in
            #expect(!plan.isRootGenre)
            #expect(plan.genres.map(\.name) == ["Games", "Rock", "Show"])
            #expect(plan.genres.map(\.folders) == [["Doom"], [], ["TV"]])
            #expect(plan.genres.map(\.secondLevel) == [.album, .album, .subGenre])
            #expect(places(plan) == [["Games", nil, "Doom"], ["Rock", nil, nil], ["Show", "TV", nil], ["Show", "TV", "Hits"]])
            plan.setSecondLevel(.subGenre, of: "Games")
            #expect(places(plan)[0] == ["Games", "Doom", nil])
            plan.usesFolderNames = false
            #expect(places(plan).allSatisfy { $0 == [nil, nil, nil] })
        }
    }

    @Test func underscoresCanBecomeSpaces() throws {
        try withPlan("MIDIs", ["Show_Tunes/TV__Hits/_a_b_/x.mid", "___/y.mid"]) { plan in
            #expect(plan.hasUnderscores)
            #expect(places(plan) == [["___", nil, nil], ["Show Tunes", "TV Hits", "a b"]])
            plan.replacesUnderscores = false
            #expect(places(plan)[1] == ["Show_Tunes", "TV__Hits", "_a_b_"])
            plan.usesFolderNames = false
            plan.genreForAll = "Mine"
            #expect(places(plan) == [["Mine", nil, nil], ["Mine", nil, nil]])
        }
    }

    @Test func librariesAreNotImported() throws {
        try withPlan("Music", ["Rock/a.mid", "My.midiarchive/Files/Unsorted/b.mid"]) { plan in
            #expect(plan.files.count == 1)
        }
    }

    @Test func aFolderWithSongsIsAGenre() throws {
        try withPlan("Rock", ["a.mid", "Live/b.mid"]) { plan in
            #expect(plan.isRootGenre)
            #expect(places(plan) == [["Rock", nil, nil], ["Rock", nil, "Live"]])
            plan.isRootGenre = false
            #expect(places(plan) == [[nil, nil, nil], ["Live", nil, nil]])
        }
    }
}

@Suite struct ArchiveFoldersTests {
    @Test func namesWorkOnTheDisk() {
        #expect(ArchiveFolders.component("AC/DC: Live") == "AC-DC- Live")
        #expect(ArchiveFolders.component(" ..a\n") == "_.a")
        #expect(ArchiveFolders.component(" \t") == "Untitled")
        #expect(ArchiveFolders.component(String(repeating: "\u{1F3B9}", count: 90)).utf8.count <= 200)
    }

    @Test func takenNamesGetANumber() {
        #expect(ArchiveFolders.fileName("a.b.MID") { _ in false } == "a.b.MID")
        #expect(ArchiveFolders.fileName("a.mid") { ["a.mid", "a 2.mid"].contains($0) } == "a 3.mid")
    }
}

@Suite struct SQLiteDatabaseTests {
    private func withDatabase(_ body: (SQLiteDatabase) throws -> Void) throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).sqlite")
        defer { try? FileManager.default.removeItem(at: url) }
        let database = try SQLiteDatabase(url, create: true)
        try database.script("CREATE TABLE item (a, b)")
        try body(database)
    }

    @Test func valuesComeBackUnchanged() throws {
        try withDatabase { database in
            try database.run("INSERT INTO item VALUES (?, ?)", "A\0B\u{1F3B9}", Data([0, 255]))
            try database.run("INSERT INTO item VALUES (?, ?)", "", Data())
            let rows = try database.rows("SELECT a, b FROM item") { [Data($0.string(0).utf8), $0.data(1)] }
            #expect(rows == [[Data("A\0B\u{1F3B9}".utf8), Data([0, 255])], [Data(), Data()]])
        }
    }

    @Test func aFailedTransactionChangesNothing() throws {
        try withDatabase { database in
            #expect(throws: SQLiteError.self) {
                try database.transaction {
                    try database.run("INSERT INTO item VALUES (1, 2)")
                    try database.run("INSERT INTO missing VALUES (1)")
                }
            }
            #expect(try database.rows("SELECT * FROM item") { _ in }.isEmpty)
            try database.transaction { try database.run("INSERT INTO item VALUES (1, 2)") }
            #expect(try database.rows("SELECT * FROM item") { _ in }.count == 1)
        }
    }
}
