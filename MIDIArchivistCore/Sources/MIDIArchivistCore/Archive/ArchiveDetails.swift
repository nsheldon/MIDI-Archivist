import Foundation

/// What the user can write about a song. The library stores it, and the MIDI file itself never changes.
public struct ArchiveDetails: Sendable, Equatable {
    public enum Role: String, Sendable, CaseIterable {
        case writer, lyricist, performer, originalArtist, arranger, transcriber
    }

    /// Nil for these means that the file's own value is shown. An empty one means that the user removed it.
    public var title: String?
    public var copyright: String?
    public var language: String?
    /// What is needed to play the song.
    public var instruments: [String]?

    /// These three choose the song's place in the library.
    public var genre: String?
    public var subGenre: String?
    public var album: String?

    public var trackNumber: Int?
    public var people: [Role: [String]] = [:]
    public var publisher: String?
    /// Text, because a date can be uncertain, such as "about 1890".
    public var year: String?
    public var keywords: [String] = []
    public var license: String?
    public var source: String?
    /// An opus or catalog number.
    public var catalogNumber: String?
    /// The synth or sound module that the file was written for.
    public var madeFor: String?
    /// The software that the file was made with.
    public var madeWith: String?
    public var version: String?
    /// 0-5. 0 means that there is no rating.
    public var rating = 0
    public var needsReview = false

    public init() {}

    /// Everything the user wrote, except the track number, because a search for a number would find too many of them.
    var texts: [String] {
        [title, copyright, language, genre, subGenre, album, publisher, year, license, source, catalogNumber, madeFor, madeWith,
         version].compactMap { $0 } + (instruments ?? []) + people.values.flatMap { $0 } + keywords
    }

    /// Removes keywords, and puts another one in their place if there is a name for it.
    public mutating func replaceKeywords(_ old: [String], with new: String?) {
        let keys = Set(old.map(\.nameKey))
        guard let index = keywords.firstIndex(where: { keys.contains($0.nameKey) }) else { return }
        if let new { keywords[index] = new }
        let kept = new == nil ? nil : index
        keywords = keywords.enumerated().filter { $0.offset == kept || !keys.contains($0.element.nameKey) }.map(\.element)
    }

    /// Without extra spaces and empty or repeated values.
    func cleaned() -> ArchiveDetails {
        var details = self
        for field in [\ArchiveDetails.genre, \.subGenre, \.album, \.publisher, \.year, \.license, \.source, \.catalogNumber,
                      \.madeFor, \.madeWith, \.version] {
            details[keyPath: field] = details[keyPath: field].map(Self.trimmed).flatMap { $0.isEmpty ? nil : $0 }
        }
        for field in [\ArchiveDetails.title, \.copyright, \.language] {
            details[keyPath: field] = details[keyPath: field].map(Self.trimmed)
        }
        details.instruments = instruments.map(Self.list)
        details.keywords = Self.list(keywords)
        details.people = people.mapValues(Self.list).filter { !$0.value.isEmpty }
        details.rating = min(max(rating, 0), 5)
        return details
    }

    private static func trimmed(_ text: String) -> String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    private static func list(_ values: [String]) -> [String] {
        var seen: Set<String> = []
        return values.map(trimmed).filter { !$0.isEmpty && seen.insert($0.nameKey).inserted }
    }
}

extension String {
    /// Equal for names that differ only in case or in how accents are stored.
    var nameKey: String { precomposedStringWithCanonicalMapping.lowercased() }
}
