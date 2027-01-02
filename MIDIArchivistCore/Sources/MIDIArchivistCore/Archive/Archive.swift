import CryptoKit
import Foundation

public enum ArchiveError: Error, Equatable, LocalizedError {
    case notALibrary(String)
    case newerVersion(String)
    /// The library already has a song with these contents.
    case otherSong(String)

    public var errorDescription: String? {
        switch self {
        case .notALibrary(let name): "\u{201C}\(name)\u{201D} isn\u{2019}t a MIDI Archivist library."
        case .newerVersion(let name): "\u{201C}\(name)\u{201D} was made by a newer version of MIDI Archivist."
        case .otherSong(let name): "That file is another song in the library, \u{201C}\(name)\u{201D}."
        }
    }
}

/// The saved permission to read an original file, or a folder of them.
public struct ArchiveAccess: Sendable, Equatable {
    /// Where the file or folder was when the permission was saved.
    public let path: String
    public let bookmark: Data

    public init(_ url: URL, bookmark: Data) { self.init(path: url.standardizedFileURL.plainPath, bookmark: bookmark) }

    init(path: String, bookmark: Data) { (self.path, self.bookmark) = (path, bookmark) }

    /// Where a song is now. `url` is where the bookmark leads to, which changes if the folder was moved.
    public func file(at location: Song.Location, from url: URL) -> URL {
        guard location.path.hasPrefix(path + "/") else { return url }
        return url.appending(path: String(location.path.dropFirst(path.count + 1)))
    }
}

extension URL {
    /// The path without a slash at the end, which folders can have.
    var plainPath: String {
        let path = path(percentEncoded: false)
        return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
    }
}

/// A library: a package with a database, and the songs in folders by genre, sub-genre and album.
public actor Archive {
    public static let fileExtension = "midiarchive"

    static let databaseName = "Archive.sqlite"
    /// Inside the package. Paths in the database begin with one of these.
    static let filesFolder = "Files", incomingFolder = "Incoming"

    public nonisolated let url: URL
    private let database: SQLiteDatabase
    /// Most Macs treat "Rock" and "rock" as the same folder.
    private let ignoresCase: Bool

    // MARK: Opening

    /// Makes a new, empty library.
    public static func create(at url: URL) throws -> Archive {
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
        do {
            let database = try SQLiteDatabase(url.appending(path: databaseName), create: true)
            try database.transaction { try database.script(ArchiveSchema.sql) }
            return try Archive(url, database)
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
    }

    /// Opens a library, and finishes any work that was interrupted.
    public static func open(_ url: URL) async throws -> Archive {
        let file = url.appending(path: databaseName)
        guard FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else {
            throw ArchiveError.notALibrary(url.lastPathComponent)
        }
        let database = try SQLiteDatabase(file, create: false)
        let version = try database.rows("PRAGMA user_version") { $0.int(0) }.first ?? 0
        if version > ArchiveSchema.version { throw ArchiveError.newerVersion(url.lastPathComponent) }
        if version < 1 { throw ArchiveError.notALibrary(url.lastPathComponent) }
        if version < ArchiveSchema.version {
            try database.transaction { for upgrade in ArchiveSchema.upgrades[(version - 1)...] { try database.script(upgrade) } }
        }
        let archive = try Archive(url, database)
        try await archive.recover()
        return archive
    }

    private init(_ url: URL, _ database: sending SQLiteDatabase) throws {
        self.url = url
        self.database = database
        for folder in [Self.filesFolder, Self.incomingFolder] {
            try FileManager.default.createDirectory(at: url.appending(path: folder), withIntermediateDirectories: true)
        }
        let values = try url.resourceValues(forKeys: [.volumeSupportsCaseSensitiveNamesKey])
        ignoresCase = !(values.volumeSupportsCaseSensitiveNames ?? false)
    }

    private func recover() throws {
        try finishMoves()
        // Copies whose songs were never added.
        let used = Set(try database.rows("SELECT path FROM song WHERE path LIKE '\(Self.incomingFolder)/%'") { $0.string(0) })
        let names = try FileManager.default.contentsOfDirectory(atPath: file(Self.incomingFolder).path(percentEncoded: false))
        for path in names.map({ "\(Self.incomingFolder)/\($0)" }) where !used.contains(path) {
            try? FileManager.default.removeItem(at: file(path))
        }
    }

    // MARK: Reading

    public func songs() throws -> [Song] { try database.songs() }
    public func song(_ id: Song.ID) throws -> Song? { try database.songs(id).first }

    /// The library's copy of a song.
    public nonisolated func file(of song: Song) -> URL? { song.libraryPath.map(file) }

    private nonisolated func file(_ path: String) -> URL { url.appending(path: path) }

    public func access(_ id: Int64) throws -> ArchiveAccess? {
        try database.rows("SELECT path, bookmark FROM access WHERE id = ?", id) {
            ArchiveAccess(path: $0.string(0), bookmark: $0.data(1))
        }.first
    }

    public func formattedNotes(of id: Song.ID) throws -> Data? {
        try database.rows("SELECT rtf FROM note WHERE song_id = ? AND rtf IS NOT NULL", id) { $0.data(0) }.first
    }

    // MARK: Importing

    private struct Contents: Sendable {
        let file: ImportPlan.File
        let data: Data
        let hash: Data
        let facts: SongFacts
        let fingerprint: MusicFingerprint
        let created: Date?
        let modified: Date?

        var path: String { file.url.standardizedFileURL.plainPath }

        init(_ file: ImportPlan.File) throws {
            self.file = file
            let isScoped = file.url.startAccessingSecurityScopedResource()
            defer { if isScoped { file.url.stopAccessingSecurityScopedResource() } }
            let values = try file.url.resourceValues(forKeys: [.fileSizeKey, .creationDateKey, .contentModificationDateKey])
            if let size = values.fileSize { try MIDIFile.checkSize(size) }
            data = try Data(contentsOf: file.url)
            hash = Data(SHA256.hash(data: data))
            let midi = try MIDIFile(data: data), analysis = FileAnalysis(midi)
            facts = SongFacts(analysis)
            fingerprint = MusicFingerprint(midi, lyrics: analysis.lyrics?.text)
            created = values.creationDate
            modified = values.contentModificationDate
        }
    }

    /// Adds files, with a copy in the library if `copying` is true. `access` is the saved permission to read the files, or
    /// the folders that they are in. `progress` gets the number of files done so far.
    public func importFiles(_ files: [ImportPlan.File], copying: Bool, access: [ArchiveAccess] = [],
                            progress: @Sendable (Int) -> Void = { _ in }) async -> ImportReport {
        var report = ImportReport()
        do {
            var accessIDs: [String: Int64] = [:]
            try database.transaction { for item in access { accessIDs[item.path] = try save(item) } }
            let batchSize = 50
            for start in stride(from: 0, to: files.count, by: batchSize) {
                try Task.checkCancellation()
                let batch = Array(files[start..<min(start + batchSize, files.count)])
                let results = await Self.read(batch)
                try store(results, copying: copying, access: accessIDs, report: &report)
                progress(start + batch.count)
            }
        } catch is CancellationError {
            report.stopReason = .user
        } catch {
            let isFull = (error as? CocoaError)?.code == .fileWriteOutOfSpace || (error as? SQLiteError)?.isFull == true
            report.stopReason = .error(isFull ? "The disk with the library is full." : error.localizedDescription)
        }
        return report
    }

    private func save(_ access: ArchiveAccess) throws -> Int64 {
        try database.run("""
            INSERT INTO access (path, bookmark) VALUES (?, ?) ON CONFLICT (path) DO UPDATE SET bookmark = excluded.bookmark
            """, access.path, access.bookmark)
        return try database.rows("SELECT id FROM access WHERE path = ?", access.path) { $0.int64(0) }[0]
    }

    private func save(_ contents: Contents, asLocationOf id: Int64, access: Int64?) throws {
        try database.run("""
            INSERT INTO location (song_id, path, access_id, created, modified, date_added) VALUES (?, ?, ?, ?, ?, ?)
            ON CONFLICT (path) DO UPDATE SET song_id = excluded.song_id, created = excluded.created,
                modified = excluded.modified, access_id = COALESCE(excluded.access_id, access_id)
            """, id, contents.path, access, contents.created, contents.modified, Date.now)
    }

    /// Replaces what the library knows about a song's file.
    private func save(_ contents: Contents, asNewContentsOf id: Int64) throws {
        try database.run("UPDATE song SET hash = ?, byte_count = ? WHERE id = ?", contents.hash, contents.data.count, id)
        try database.save(contents.facts, for: id)
        try database.save(contents.fingerprint, for: id)
    }

    /// Reads and analyzes files at the same time, and returns them in order.
    private nonisolated static func read(_ files: [ImportPlan.File]) async -> [Result<Contents, any Error>] {
        await withTaskGroup(of: (Int, Result<Contents, any Error>).self) { group in
            for (index, file) in files.enumerated() {
                group.addTask { (index, Result { try Contents(file) }) }
            }
            var results: [(Int, Result<Contents, any Error>)] = []
            for await result in group { results.append(result) }
            return results.sorted { $0.0 < $1.0 }.map(\.1)
        }
        .enumerated().map { index, result in
            result.mapError { ImportError(file: files[index], reason: $0) }
        }
    }

    private struct ImportError: Error {
        let file: ImportPlan.File
        let reason: any Error
    }

    /// Adds one batch. If the database has a problem, none of the batch is added.
    private func store(_ results: [Result<Contents, any Error>], copying: Bool, access: [String: Int64],
                       report: inout ImportReport) throws {
        var new = report
        var copies: [String] = []
        do {
            try database.transaction {
                var spelling = try Spelling(database)
                for result in results {
                    switch result {
                    case .success(let contents):
                        do {
                            try store(contents, copying: copying, access: access, spelling: &spelling, copies: &copies, report: &new)
                        } catch let error as CocoaError where error.code != .fileWriteOutOfSpace {
                            // Only making the copy throws these, and that comes before any change to the database.
                            if let copy = copies.popLast() { try? FileManager.default.removeItem(at: file(copy)) }
                            new.problems.append(ArchiveProblem(fileName: contents.file.url.lastPathComponent,
                                                               message: error.localizedDescription))
                        }
                    case .failure(let error):
                        let error = error as! ImportError
                        new.problems.append(ArchiveProblem(fileName: error.file.url.lastPathComponent,
                                                           message: error.reason.localizedDescription))
                    }
                }
            }
        } catch {
            copies.forEach { try? FileManager.default.removeItem(at: file($0)) }
            throw error
        }
        report = new
        report.problems += try finishMoves()
    }

    private func store(_ contents: Contents, copying: Bool, access: [String: Int64], spelling: inout Spelling, copies: inout [String],
                       report: inout ImportReport) throws {
        let path = contents.path, package = url.standardizedFileURL.plainPath + "/"
        if path.hasPrefix(package) {
            let id = try database.rows("SELECT id FROM song WHERE path = ? COLLATE NOCASE", String(path.dropFirst(package.count))) {
                $0.int64(0)
            }.first
            if let id {
                report.known.append(id)
            } else {
                report.problems.append(ArchiveProblem(fileName: contents.file.url.lastPathComponent,
                                                      message: "This file is inside the library\u{2019}s own folder."))
            }
            return
        }
        // Make the copy first, so that the database isn't changed if it fails.
        let same = try database.rows("SELECT id, path IS NOT NULL FROM song WHERE hash = ?", contents.hash) {
            (id: $0.int64(0), hasCopy: $0.bool(1))
        }.first
        var copy: String?
        if copying && same?.hasCopy != true {
            copy = "\(Self.incomingFolder)/\(UUID().uuidString).mid"
            copies.append(copy!)
            try contents.data.write(to: file(copy!))
            var dates: [FileAttributeKey: Any] = [:]
            dates[.creationDate] = contents.created
            dates[.modificationDate] = contents.modified
            try FileManager.default.setAttributes(dates, ofItemAtPath: file(copy!).path(percentEncoded: false))
        }

        let known = try database.rows("""
            SELECT song_id, (SELECT path IS NULL FROM song WHERE id = song_id)
                AND (SELECT COUNT(*) FROM location AS other WHERE other.song_id = location.song_id) = 1
            FROM location WHERE path = ?
            """, path) { (id: $0.int64(0), isOnlyCopy: $0.bool(1)) }.first

        let id: Int64
        if let same {
            id = same.id
            if known?.id == id { report.known.append(id) } else { report.merged.append(id) }
            // A song without a place gets the one that this copy has.
            var details = try database.songs(id)[0].details
            if details.genre == nil && details.subGenre == nil && details.album == nil && contents.file.genre != nil {
                place(&details, contents.file, &spelling)
                try database.save(details, for: id)
                try planMove(id, details)
            }
        } else if let known, known.isOnlyCopy {
            id = known.id
            try save(contents, asNewContentsOf: id)
            report.updated.append(id)
        } else {
            var details = ArchiveDetails()
            details.keywords = contents.facts.keywords
            place(&details, contents.file, &spelling)
            id = try database.insertSong(hash: contents.hash, fileName: contents.file.url.lastPathComponent, byteCount: contents.data.count,
                                         date: .now, facts: contents.facts, details: details)
            try database.save(contents.fingerprint, for: id)
            report.added.append(id)
        }
        // The permission can be for the file, or for any folder around it.
        var folder = path
        while access[folder] == nil && folder.count > 1 { folder = (folder as NSString).deletingLastPathComponent }
        try save(contents, asLocationOf: id, access: access[folder])
        if let copy {
            try database.run("UPDATE song SET path = ? WHERE id = ?", copy, id)
            try planMove(id, database.songs(id)[0].details)
        }
    }

    /// Uses a file that the user found for a song, and forgets the old locations that it replaces. Returns false and changes
    /// nothing if the contents are different, unless `acceptingChanges` is true.
    public func locate(_ id: Song.ID, at url: URL, access: ArchiveAccess?, replacing old: [Song.Location.ID],
                       acceptingChanges: Bool) throws -> Bool {
        let contents = try Contents(ImportPlan.File(url))
        guard let song = try database.songs(id).first else { return true }
        if song.hash != contents.hash {
            try checkIsNew(contents.hash)
            if !acceptingChanges { return false }
        }
        try database.transaction {
            if song.hash != contents.hash { try save(contents, asNewContentsOf: id) }
            for location in old { try database.run("DELETE FROM location WHERE id = ? AND song_id = ?", location, id) }
            try save(contents, asLocationOf: id, access: access.map(save))
        }
        return true
    }

    /// Reads a song again after another app changed its file.
    public func reread(_ id: Song.ID, from url: URL) throws {
        let contents = try Contents(ImportPlan.File(url))
        try checkIsNew(contents.hash)
        try database.transaction { try save(contents, asNewContentsOf: id) }
    }

    private func checkIsNew(_ hash: Data) throws {
        let name = try database.rows("SELECT file_name FROM song WHERE hash = ?", hash) { $0.string(0) }.first
        if let name { throw ArchiveError.otherSong(name) }
    }

    private func place(_ details: inout ArchiveDetails, _ file: ImportPlan.File, _ spelling: inout Spelling) {
        details.genre = file.genre
        details.subGenre = file.subGenre
        details.album = file.album
        details = details.cleaned()
        spelling.apply(to: &details)
    }

    // MARK: Editing

    /// Changes the details of songs, and moves their copies if they have a new place. Returns the files that couldn't be moved.
    @discardableResult
    public func update(_ ids: [Song.ID], _ change: @Sendable (inout ArchiveDetails) -> Void) throws -> [ArchiveProblem] {
        try saveDetails(ids, change)
        return try finishMoves()
    }

    /// Changes one field. `old` is the text that the user started with.
    public func set(_ field: DetailField, to text: String, replacing old: String, of ids: [Song.ID]) throws -> [ArchiveProblem] {
        try changeDetails(ids) { field.set(text, replacing: old, in: &$1, of: $0) }
        return try finishMoves()
    }

    /// Shows what the files say again, in place of what the user wrote.
    public func useFileValue(_ field: DetailField, of ids: [Song.ID]) throws -> [ArchiveProblem] {
        try update(ids) { field.useFileValue(in: &$0) }
    }

    /// Goes back to earlier details.
    public func restore(_ details: [Song.ID: ArchiveDetails]) throws -> [ArchiveProblem] {
        try changeDetails(details.keys.sorted()) { $1 = details[$0.id]! }
        return try finishMoves()
    }

    /// The first half of `update`. Opening the library does the rest if the app quits in between.
    func saveDetails(_ ids: [Song.ID], _ change: (inout ArchiveDetails) -> Void) throws { try changeDetails(ids) { change(&$1) } }

    private func changeDetails(_ ids: [Song.ID], _ change: (Song, inout ArchiveDetails) -> Void) throws {
        try database.transaction {
            var spelling = try Spelling(database, leavingOut: Set(ids))
            for id in ids {
                guard let song = try database.songs(id).first else { continue }
                var details = song.details
                change(song, &details)
                details = details.cleaned()
                spelling.apply(to: &details)
                if details == song.details { continue }
                try database.save(details, for: id)
                try planMove(id, details)
            }
            try database.removeUnusedKeywords()
        }
    }

    /// Empty notes are removed.
    public func setNotes(rtf: Data?, plain: String, of id: Song.ID) throws {
        if plain.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            try database.run("DELETE FROM note WHERE song_id = ?", id)
        } else {
            try database.run("""
                INSERT INTO note VALUES (?, ?, ?) ON CONFLICT (song_id) DO UPDATE SET rtf = excluded.rtf, plain = excluded.plain
                """, id, rtf, plain)
        }
    }

    public func markPlayed(_ id: Song.ID) throws {
        try database.run("UPDATE song SET last_played = ? WHERE id = ?", Date.now, id)
    }

    /// Removes songs, and puts the library's copies in the Trash. The originals stay where they are.
    @discardableResult
    public func remove(_ ids: [Song.ID], trash: (URL) throws -> Void = { try FileManager.default.trashItem(at: $0, resultingItemURL: nil) })
        throws -> [ArchiveProblem] {
        var problems: [ArchiveProblem] = []
        for id in ids {
            guard let song = try database.songs(id).first else { continue }
            if let path = song.libraryPath, exists(path) {
                do {
                    try trash(file(path))
                    removeEmptyFolders(from: path)
                } catch {
                    problems.append(ArchiveProblem(fileName: song.fileName, message: error.localizedDescription))
                    continue
                }
            }
            try database.run("DELETE FROM song WHERE id = ?", id)
        }
        try database.removeUnusedKeywords()
        return problems
    }

    /// Reads the library's copies of songs again if they were analyzed by an older version of the app.
    public func analyzeOutdated() async throws {
        let songs = try database.rows("SELECT id, path FROM song WHERE facts_version < ? AND path IS NOT NULL", SongFacts.currentVersion) {
            (id: $0.int64(0), file: ImportPlan.File(file($0.string(1))))
        }
        for start in stride(from: 0, to: songs.count, by: 50) {
            let batch = songs[start..<min(start + 50, songs.count)]
            let results = await Self.read(batch.map(\.file))
            try database.transaction {
                for (song, result) in zip(batch, results) {
                    guard let contents = try? result.get() else { continue }
                    try database.save(contents.facts, for: song.id)
                    try database.save(contents.fingerprint, for: song.id)
                }
            }
        }
    }

    /// Does the same for a song without a copy, from its original. Another app may have changed that since.
    public func analyzeOutdated(_ id: Song.ID, from url: URL) throws {
        let contents = try Contents(ImportPlan.File(url))
        guard let song = try database.songs(id).first else { return }
        if song.hash != contents.hash { try checkIsNew(contents.hash) }
        try database.transaction { try save(contents, asNewContentsOf: id) }
    }

    // MARK: Matching

    /// Looks for songs with the same music if there are new ones. Returns whether there were any.
    public func updateMatches() async throws -> Bool {
        while try !database.rows("SELECT 1 FROM fingerprint WHERE is_compared = 0 LIMIT 1", read: { _ in }).isEmpty {
            let hashes = try hashesOfSongs()
            let songs = try database.rows("SELECT id, file_name, file_title, duration, data FROM song JOIN fingerprint ON song_id = id") { row in
                MusicFingerprint(row.data(4)).map {
                    SongMatcher.Input(id: row.int64(0), fileName: (row.string(1) as NSString).deletingPathExtension,
                                      title: row.optional(2, SQLiteDatabase.Row.string), duration: row.double(3), fingerprint: $0)
                }
            }
            let pairs = try await Self.pairs(songs.compactMap(\.self))
            try Task.checkCancellation()
            // Start again if the library changed in the meantime.
            guard try hashes == hashesOfSongs() else { continue }
            try database.transaction {
                try database.run("DELETE FROM song_match")
                for pair in pairs { try database.save(pair) }
                try database.run("UPDATE fingerprint SET is_compared = 1")
            }
            return true
        }
        return false
    }

    private func hashesOfSongs() throws -> [Data] { try database.rows("SELECT hash FROM song ORDER BY id") { $0.data(0) } }

    private nonisolated static func pairs(_ songs: [SongMatcher.Input]) async throws -> [SongMatcher.Pair] { try SongMatcher.pairs(songs) }

    /// Remembers that two songs aren't related, or forgets it.
    public func setDismissed(_ isDismissed: Bool, _ a: Song.ID, _ b: Song.ID) throws {
        if isDismissed {
            try database.run("INSERT OR IGNORE INTO dismissed_match VALUES (?, ?)", min(a, b), max(a, b))
        } else {
            try database.run("DELETE FROM dismissed_match WHERE first_id = ? AND second_id = ?", min(a, b), max(a, b))
        }
    }

    // MARK: Moving files

    private func exists(_ path: String) -> Bool { FileManager.default.fileExists(atPath: file(path).path(percentEncoded: false)) }

    private func isSamePlace(_ a: String, _ b: String) -> Bool { a == b || (ignoresCase && a.nameKey == b.nameKey) }

    /// Writes down where a song's copy belongs, if that isn't where it is now.
    private func planMove(_ id: Int64, _ details: ArchiveDetails) throws {
        guard let current = try database.rows("SELECT path, file_name FROM song WHERE id = ? AND path IS NOT NULL", id, read: {
            (path: $0.string(0), name: $0.string(1))
        }).first else { return }
        let folder = "\(Self.filesFolder)/\(ArchiveFolders.folder(for: details))"
        let path = current.path as NSString
        var target: String?
        if folder != path.deletingLastPathComponent {
            target = isSamePlace(folder, path.deletingLastPathComponent)
                ? "\(folder)/\(path.lastPathComponent)" : try freePath(in: folder, for: id, named: current.name)
        }
        try database.run("UPDATE song SET move_target = ? WHERE id = ?", target, id)
    }

    private func freePath(in folder: String, for id: Int64, named name: String) throws -> String {
        var failure: (any Error)?
        let name = ArchiveFolders.fileName(name) { name in
            let path = "\(folder)/\(name)"
            if exists(path) { return true }
            do {
                return try !database.rows("""
                    SELECT 1 FROM song WHERE id <> ?1 AND (path = ?2 COLLATE NOCASE OR move_target = ?2 COLLATE NOCASE)
                    """, id, path) { _ in }.isEmpty
            } catch {
                failure = error
                return false
            }
        }
        if let failure { throw failure }
        return "\(folder)/\(name)"
    }

    /// Makes the planned moves. If the app quits during this, the next launch finds the plans and continues.
    @discardableResult
    private func finishMoves() throws -> [ArchiveProblem] {
        let moves = try database.rows("SELECT id, path, move_target, file_name, hash FROM song WHERE move_target IS NOT NULL") {
            (id: $0.int64(0), path: $0.string(1), target: $0.string(2), name: $0.string(3), hash: $0.data(4))
        }
        var problems: [ArchiveProblem] = [], results: [(id: Int64, path: String)] = []
        for move in moves {
            do {
                results.append((move.id, try self.move(move.path, to: move.target, id: move.id, name: move.name, hash: move.hash)))
            } catch {
                // The plan stays, so the next launch tries again.
                problems.append(ArchiveProblem(fileName: move.name, message: error.localizedDescription))
            }
        }
        try database.transaction {
            for (id, path) in results { try database.run("UPDATE song SET path = ?, move_target = NULL WHERE id = ?", path, id) }
        }
        return problems
    }

    /// Returns where the file is afterward.
    private func move(_ path: String, to target: String, id: Int64, name: String, hash: Data) throws -> String {
        let folder = (target as NSString).deletingLastPathComponent
        guard exists(path) else {
            // It was moved before, but the app quit before it could say so. Otherwise, the file is missing.
            let isMoved = exists(target) && (try? Data(contentsOf: file(target))).map { Data(SHA256.hash(data: $0)) } == hash
            return isMoved ? target : path
        }
        try makeFolder(folder)
        if isSamePlace(path, target) { return target }
        var target = target
        if exists(target) { target = try freePath(in: folder, for: id, named: name) }
        try FileManager.default.moveItem(at: file(path), to: file(target))
        removeEmptyFolders(from: path)
        return target
    }

    /// Makes a folder. If it exists with other capital letters, it gets these ones.
    private func makeFolder(_ path: String) throws {
        try FileManager.default.createDirectory(at: file(path), withIntermediateDirectories: true)
        guard ignoresCase else { return }
        var parent = ""
        for name in path.split(separator: "/").map(String.init) {
            let current = parent + name
            let actual = try file(current).resourceValues(forKeys: [.canonicalPathKey]).canonicalPath
                .map { ($0 as NSString).lastPathComponent }
            if let actual, actual.precomposedStringWithCanonicalMapping != name.precomposedStringWithCanonicalMapping {
                try FileManager.default.moveItem(at: file(parent + actual), to: file(current))
            }
            parent = current + "/"
        }
    }

    /// Removes the folder that a file was in, and the ones around it, if nothing is left in them.
    private func removeEmptyFolders(from path: String) {
        var folder = (path as NSString).deletingLastPathComponent
        while folder.hasPrefix(Self.filesFolder + "/") {
            let names = try? FileManager.default.contentsOfDirectory(atPath: file(folder).path(percentEncoded: false))
            // The Finder leaves .DS_Store files behind.
            guard let names, names.allSatisfy({ $0 == ".DS_Store" }) else { return }
            try? FileManager.default.removeItem(at: file(folder))
            folder = (folder as NSString).deletingLastPathComponent
        }
    }
}

/// Keeps one spelling for names that differ only in case, so that "rock" joins "Rock".
private struct Spelling {
    private var names: [[String]: String] = [:]
    private var keywords: [String: String] = [:]

    init(_ database: SQLiteDatabase, leavingOut ids: Set<Int64> = []) throws {
        _ = try database.rows("""
            SELECT id, genre, sub_genre, album FROM song WHERE COALESCE(genre, sub_genre, album) IS NOT NULL ORDER BY id
            """) { row in
            if ids.contains(row.int64(0)) { return }
            _ = resolve([1, 2, 3].map { row.optional($0, SQLiteDatabase.Row.string) })
        }
        _ = try database.rows("SELECT song_id, name FROM song_keyword JOIN keyword ON keyword.id = keyword_id") { row in
            if !ids.contains(row.int64(0)) { _ = resolve(keyword: row.string(1)) }
        }
    }

    mutating func apply(to details: inout ArchiveDetails) {
        let names = resolve([details.genre, details.subGenre, details.album])
        (details.genre, details.subGenre, details.album) = (names[0], names[1], names[2])
        details.keywords = details.keywords.map { resolve(keyword: $0) }
    }

    private mutating func resolve(keyword name: String) -> String {
        if let existing = keywords[name.nameKey] { return existing }
        keywords[name.nameKey] = name
        return name
    }

    /// The same sub-genre or album can have another spelling in another genre.
    private mutating func resolve(_ levels: [String?]) -> [String?] {
        var key: [String] = []
        return levels.map { name in
            key.append(name?.nameKey ?? "")
            guard let name else { return nil }
            if let existing = names[key] { return existing }
            names[key] = name
            return name
        }
    }
}
