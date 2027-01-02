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

    /// Songs without a file that can be read.
    func missing(from songs: [Song]) async -> Set<Song.ID> {
        var missing: Set<Song.ID> = []
        var waiting: [Int64: [(id: Song.ID, location: Song.Location)]] = [:]
        for song in songs {
            if let copy = archive.file(of: song), Self.exists(copy) { continue }
            missing.insert(song.id)
            for location in song.locations {
                if let access = location.accessID {
                    waiting[access, default: []].append((song.id, location))
                } else if FileManager.default.isReadableFile(atPath: location.path) {
                    missing.remove(song.id)
                }
            }
        }
        for (accessID, files) in waiting {
            guard let access = try? await archive.access(accessID), let base = Self.resolve(access) else { continue }
            let isScoped = base.startAccessingSecurityScopedResource()
            for file in files where Self.exists(access.file(at: file.location, from: base)) { missing.remove(file.id) }
            if isScoped { base.stopAccessingSecurityScopedResource() }
        }
        return missing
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
