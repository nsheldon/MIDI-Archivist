import Foundation
import MIDIArchivistCore

/// Finds the files outside the library, with the permissions that were saved when they were imported.
actor OriginalFiles {
    private let archive: Archive
    /// Files and folders that the app is reading from, by the ID of the permission.
    private var opened: [Int64: URL] = [:]

    init(_ archive: Archive) { self.archive = archive }

    nonisolated static func access(to url: URL) -> ArchiveAccess? {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        return (try? url.bookmarkData(options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess]))
            .map { ArchiveAccess(url, bookmark: $0) }
    }

    /// Where a song can be read: the library's copy, or else the first original that is still there.
    func file(of song: Song) async -> URL? {
        if let copy = archive.file(of: song), Self.exists(copy) { return copy }
        return await original(of: song)
    }

    func original(of song: Song) async -> URL? {
        for location in song.locations {
            if let id = location.accessID, let access = try? await archive.access(id), let base = opened[id] ?? Self.resolve(access) {
                let file = access.file(at: location, from: base)
                if opened[id] != nil {
                    if Self.exists(file) { return file }
                } else if base.startAccessingSecurityScopedResource() {
                    if Self.exists(file) {
                        // The app can read it until the library closes.
                        opened[id] = base
                        return file
                    }
                    base.stopAccessingSecurityScopedResource()
                }
            }
            let file = URL(filePath: location.path)
            if FileManager.default.isReadableFile(atPath: location.path) { return file }
        }
        return nil
    }

    struct Search: Sendable {
        struct Found: Sendable {
            let file: URL
            /// The file or folder that the app has the permission for.
            let base: URL?
        }

        /// Songs without a file that can be read.
        var missing: Set<Song.ID> = []
        /// The originals of songs that have no copy in the library.
        var found: [Song.ID: Found] = [:]
    }

    /// Looks for the files of songs.
    func search(for songs: [Song]) async -> Search {
        var search = Search()
        var waiting: [Int64: [(id: Song.ID, location: Song.Location)]] = [:]
        for song in songs {
            if let copy = archive.file(of: song), Self.exists(copy) { continue }
            search.missing.insert(song.id)
            for location in song.locations {
                if let access = location.accessID {
                    waiting[access, default: []].append((song.id, location))
                } else if FileManager.default.isReadableFile(atPath: location.path) {
                    search.found[song.id] = .init(file: URL(filePath: location.path), base: nil)
                }
            }
        }
        for (accessID, files) in waiting {
            guard let access = try? await archive.access(accessID), let base = Self.resolve(access) else { continue }
            let isScoped = base.startAccessingSecurityScopedResource()
            for (id, location) in files {
                let file = access.file(at: location, from: base)
                if Self.exists(file) { search.found[id] = .init(file: file, base: base) }
            }
            if isScoped { base.stopAccessingSecurityScopedResource() }
        }
        search.missing.subtract(search.found.keys)
        return search
    }

    /// Reads originals again that an older version of the app analyzed. Returns whether there were any.
    func analyzeOutdated(_ songs: [Song], _ found: [Song.ID: Search.Found]) async -> Bool {
        var isChanged = false
        for song in songs where song.facts.version < SongFacts.currentVersion {
            guard !Task.isCancelled, let original = found[song.id] else { continue }
            let isScoped = original.base?.startAccessingSecurityScopedResource() ?? false
            defer { if isScoped { original.base?.stopAccessingSecurityScopedResource() } }
            if (try? await archive.analyzeOutdated(song.id, from: original.file)) != nil { isChanged = true }
        }
        return isChanged
    }

    func close() {
        opened.values.forEach { $0.stopAccessingSecurityScopedResource() }
        opened = [:]
    }

    private static func resolve(_ access: ArchiveAccess) -> URL? {
        var isStale = false
        return try? URL(resolvingBookmarkData: access.bookmark, options: [.withSecurityScope, .withoutUI, .withoutMounting],
                        bookmarkDataIsStale: &isStale)
    }

    private static func exists(_ url: URL) -> Bool { FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) }
}
