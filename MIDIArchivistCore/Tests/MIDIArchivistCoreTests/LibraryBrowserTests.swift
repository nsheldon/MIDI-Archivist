import Foundation
import Testing
@testable import MIDIArchivistCore

@Suite struct LibraryBrowserTests {
    private static let facts = SongFacts(FileAnalysis(try! MIDIFile(data: Data(
        Array("MThd".utf8) + [0, 0, 0, 6, 0, 0, 0, 1, 0, 96] + Array("MTrk".utf8) + [0, 0, 0, 4, 0, 0xFF, 0x2F, 0]))))

    private func song(_ id: Int64, _ genre: String?, _ subGenre: String? = nil, _ album: String? = nil, track: Int? = nil) -> Song {
        var details = ArchiveDetails()
        (details.genre, details.subGenre, details.album, details.trackNumber) = (genre, subGenre, album, track)
        return Song(id: id, fileName: "\(id).mid", hash: Data(), byteCount: 0, dateAdded: .now, lastPlayed: nil, libraryPath: nil,
                    facts: Self.facts, details: details, notes: "", locations: [])
    }

    private var songs: [Song] {
        [song(1, "Show", "TV", "Hits", track: 2), song(2, "show", "TV", "Hits", track: 1), song(3, "Show", "Film"),
         song(4, "Games", nil, "Doom"), song(5, nil), song(6, "Show", "TV", "Hits")]
    }

    private func place(_ choices: LibraryBrowser.Choice...) -> LibraryBrowser.Place {
        var place = LibraryBrowser.Place()
        for (level, choice) in zip(LibraryBrowser.Level.allCases, choices) { place.choose(choice, in: level) }
        return place
    }

    private func browse(_ place: LibraryBrowser.Place, _ isMatch: (Song) -> Bool = { _ in true }) -> LibraryBrowser {
        LibraryBrowser(songs, isMatch: isMatch, place: place)
    }

    private func text(_ items: [LibraryBrowser.Item]) -> [String] {
        items.map { ($0.choice == .all ? "All" : $0.choice == .none ? "None" : $0.name) + " \($0.count)" }
    }

    @Test func columnsFillFromLeftToRight() {
        let start = browse(place())
        #expect(text(start.items(.genre)) == ["All 6", "None 1", "Games 1", "Show 4"])
        #expect(start.items(.subGenre).isEmpty && start.items(.album).isEmpty)
        #expect(start.songs.count == 6)

        let show = browse(place(.name("SHOW")))
        #expect(text(show.items(.subGenre)) == ["All 4", "Film 1", "TV 3"])
        #expect(show.items(.album).isEmpty)
        #expect(show.songs.map(\.id) == [1, 2, 3, 6])

        let all = browse(place(.name("Show"), .all))
        #expect(text(all.items(.album)) == ["All 4", "None 1", "Hits 3"])
        // An album is in the order of its tracks.
        #expect(browse(place(.all, .all, .name("Hits"))).songs.map(\.id) == [2, 1, 6])
        #expect(browse(place(.none)).songs.map(\.id) == [5])
        #expect(text(browse(place(.name("Games"))).items(.subGenre)) == ["All 1"])
    }

    @Test func theFilterNarrowsColumns() {
        let browser = browse(place(.name("Games"))) { $0.details.genre == "Show" }
        // The chosen genre stays in the list.
        #expect(text(browser.items(.genre)) == ["All 3", "None 0", "Games 0", "Show 3"])
        #expect(browser.songs.isEmpty)
    }

    @Test func songsWithoutAGenreCanAlwaysBeChosen() {
        func genres(_ songs: [Song], _ place: LibraryBrowser.Place) -> [String] {
            text(LibraryBrowser(songs, isMatch: { _ in true }, place: place).items(.genre))
        }
        #expect(genres([song(1, nil), song(2, nil)], place()) == ["All 2", "None 2"])
        #expect(genres([song(1, "Show")], place()) == ["All 1", "None 0", "Show 1"])

        // The choice stays after the last of these songs gets a genre.
        var here = place(.none, .none)
        here.update(for: [song(1, "Show")])
        #expect(here == place(.none))
        #expect(LibraryBrowser([song(1, "Show")], isMatch: { _ in true }, place: here).songs.isEmpty)
    }

    @Test func choosingClearsLaterColumns() {
        var place = place(.name("Show"), .name("TV"), .name("Hits"))
        place.choose(.name("Games"), in: .genre)
        #expect(place == self.place(.name("Games")))
        place.choose(.all, in: .album)
        #expect(place[.album] == nil)
    }

    private func moved(_ song: Song, to choice: LibraryBrowser.Choice, in level: LibraryBrowser.Level,
                       from place: LibraryBrowser.Place) -> [String?]? {
        var details = song.details
        guard let destination = browse(place).destination(choice, in: level) else { return nil }
        destination.move(&details)
        return [details.genre, details.subGenre, details.album]
    }

    @Test func droppedSongsGoWhereTheColumnsPoint() {
        let doom = songs[3], hit = songs[0]
        #expect(moved(hit, to: .all, in: .genre, from: place()) == nil)
        // The old sub-genre doesn't belong to the new genre.
        #expect(moved(hit, to: .name("games"), in: .genre, from: place()) == ["Games", nil, "Hits"])
        #expect(moved(hit, to: .name("show"), in: .genre, from: place()) == ["Show", "TV", "Hits"])
        #expect(moved(doom, to: .name("TV"), in: .subGenre, from: place(.name("Show"))) == ["Show", "TV", "Doom"])
        #expect(moved(doom, to: .name("TV"), in: .subGenre, from: place(.all)) == ["Games", "TV", "Doom"])
        #expect(moved(doom, to: .name("Hits"), in: .album, from: place(.name("Show"), .name("TV"))) == ["Show", "TV", "Hits"])
        #expect(moved(hit, to: .none, in: .genre, from: place()) == [nil, nil, "Hits"])
        #expect(moved(hit, to: .none, in: .subGenre, from: place(.name("Show"))) == ["Show", nil, "Hits"])
    }

    @Test func renamingCoversFilteredSongsAndNoticesMerges() {
        let browser = browse(place(.name("Show"))) { $0.id == 1 }
        #expect(browser.contents(of: .name("TV"), in: .subGenre) == [1, 2, 6])
        #expect(browser.contents(of: .name("Show"), in: .genre) == [1, 2, 3, 6])
        #expect(browser.contents == [1, 2, 3, 6])
        #expect(browser.merges(.name("TV"), in: .subGenre, into: " film ") == "Film")
        #expect(browser.merges(.name("TV"), in: .subGenre, into: "tv") == nil)
        #expect(browser.merges(.name("TV"), in: .subGenre, into: "Radio") == nil)
        #expect(browser.merges(.name("Show"), in: .genre, into: "Games") == "Games")
    }

    @Test func theColumnsFollowEditedSongs() {
        var here = place(.name("Show"), .all)
        here.follow([song(1, "Games", "PC")])
        #expect(here == place(.name("Games"), .all))
        here = place(.name("Show"), .name("TV"), .name("Hits"))
        here.follow([song(1, "Show", "TV", nil), song(2, "Show", "Film", nil)])
        #expect(here == place(.name("Show"), .all, .none))
        here.follow([])
        #expect(here == place(.name("Show"), .all, .none))
    }

    @Test func choicesThatAreGoneAreCleared() {
        var place = place(.name("Show"), .name("TV"), .name("Hits"))
        place.update(for: songs.filter { $0.id == 3 })
        #expect(place == self.place(.name("Show")))
        place.update(for: [])
        #expect(place == self.place())
    }
}

@Suite struct ImportReportTests {
    @Test func expectedImportsNeedNoMessage() {
        var report = ImportReport()
        report.added = [1, 2]
        #expect(report.message(isFolder: true) == nil)
        report.stopReason = .user
        #expect(report.message(isFolder: true) == nil)
        report.merged = [1]
        #expect(report.message(isFolder: false) == nil)
        #expect(report.message(isFolder: true)?.hasPrefix("2 new songs added.\n\n1 file had the same contents") == true)
    }

    @Test func problemsAreListed() throws {
        var report = ImportReport()
        report.problems = (1...7).map { ArchiveProblem(fileName: "\($0).mid", message: "Bad") }
        report.stopReason = .error("Full.")
        let message = try #require(report.message(isFolder: false))
        #expect(message.contains("The import stopped. Full.") && message.contains("7 files had a problem:\n\u{2022} 1.mid: Bad"))
        #expect(!message.contains("6.mid") && message.contains("And 2 more."))
    }
}
