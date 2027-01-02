import Foundation

/// A song in the library.
public struct Song: Sendable, Equatable, Identifiable {
    /// A file outside the library that has, or had, the same contents.
    public struct Location: Sendable, Equatable, Identifiable {
        public let id: Int64
        public let path: String
        /// The saved permission to read it. See `Archive.access(_:)`.
        public let accessID: Int64?
        public let created: Date?
        public let modified: Date?
        public let dateAdded: Date
    }

    public let id: Int64
    /// The original name of the file.
    public let fileName: String
    /// The SHA-256 of the file's contents.
    public let hash: Data
    public let byteCount: Int
    public let dateAdded: Date
    public let lastPlayed: Date?
    /// Where the library's copy is, inside the package. Nil if the library only points to the original.
    public let libraryPath: String?
    public let facts: SongFacts
    public let details: ArchiveDetails
    /// The notes without their formatting.
    public let notes: String
    public let locations: [Location]
    /// Other songs that may have the same music. The closest ones come first.
    public var matches: [SongMatch] = []

    // The user's text if there is any, or else what the file says.
    public var title: String { details.title ?? facts.title ?? "" }
    public var copyright: String { details.copyright ?? facts.copyright ?? "" }
    public var language: String { details.language ?? facts.languages.joined(separator: ", ") }
    public var instruments: [String] { details.instruments ?? [facts.device].compactMap { $0 } }

    func with(_ details: ArchiveDetails) -> Song {
        Song(id: id, fileName: fileName, hash: hash, byteCount: byteCount, dateAdded: dateAdded, lastPlayed: lastPlayed,
             libraryPath: libraryPath, facts: facts, details: details, notes: notes, locations: locations, matches: matches)
    }
}
