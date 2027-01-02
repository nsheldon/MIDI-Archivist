import Foundation

/// A detail that is edited as text.
public enum DetailField: String, Sendable, CaseIterable {
    case genre, subGenre, album, trackNumber
    case title, originalArtist, performers, writers, lyricists, arrangers, transcribers
    case publisher, year, catalogNumber, language, copyright, license
    case instruments, madeFor, madeWith, version, source
    case keywords

    /// What several songs have in a field.
    public struct Shared: Sendable, Equatable {
        /// Empty if the songs differ. For keywords, the ones that all of them have.
        public let text: String
        public let isMixed: Bool
    }

    private enum Kind {
        case text(WritableKeyPath<ArchiveDetails, String?>)
        /// The file's own value is shown until the user changes it.
        case fileText(WritableKeyPath<ArchiveDetails, String?>, KeyPath<Song, String>)
        case people(ArchiveDetails.Role)
        case trackNumber, instruments, keywords
    }

    private var kind: Kind {
        switch self {
        case .genre: .text(\.genre)
        case .subGenre: .text(\.subGenre)
        case .album: .text(\.album)
        case .trackNumber: .trackNumber
        case .title: .fileText(\.title, \.title)
        case .originalArtist: .people(.originalArtist)
        case .performers: .people(.performer)
        case .writers: .people(.writer)
        case .lyricists: .people(.lyricist)
        case .arrangers: .people(.arranger)
        case .transcribers: .people(.transcriber)
        case .publisher: .text(\.publisher)
        case .year: .text(\.year)
        case .catalogNumber: .text(\.catalogNumber)
        case .language: .fileText(\.language, \.language)
        case .copyright: .fileText(\.copyright, \.copyright)
        case .license: .text(\.license)
        case .instruments: .instruments
        case .madeFor: .text(\.madeFor)
        case .madeWith: .text(\.madeWith)
        case .version: .text(\.version)
        case .source: .text(\.source)
        case .keywords: .keywords
        }
    }

    /// Whether the field has names with semicolons between them, because a name can have a comma in it.
    public var isPeople: Bool { if case .people = kind { true } else { false } }

    public func text(of song: Song) -> String {
        switch kind {
        case .text(let path): song.details[keyPath: path] ?? ""
        case .fileText(_, let path): song[keyPath: path]
        case .people(let role): (song.details.people[role] ?? []).joined(separator: "; ")
        case .trackNumber: song.details.trackNumber.map(String.init) ?? ""
        case .instruments: song.instruments.joined(separator: ", ")
        case .keywords: song.details.keywords.joined(separator: ", ")
        }
    }

    /// Each name, keyword or instrument on its own. Empty if the song has nothing in this field.
    func values(of song: Song) -> [String] {
        switch kind {
        case .people(let role): song.details.people[role] ?? []
        case .instruments: song.instruments
        case .keywords: song.details.keywords
        default: [text(of: song)].filter { !$0.isEmpty }
        }
    }

    public func shared(by songs: [Song]) -> Shared {
        guard let first = songs.first else { return Shared(text: "", isMixed: false) }
        if case .keywords = kind {
            let keys = songs.map { Set($0.details.keywords.map(\.nameKey)) }
            let common = keys.dropFirst().reduce(keys[0]) { $0.intersection($1) }
            return Shared(text: first.details.keywords.filter { common.contains($0.nameKey) }.joined(separator: ", "),
                          isMixed: keys.contains { $0 != common })
        }
        let text = text(of: first)
        return songs.dropFirst().allSatisfy { self.text(of: $0) == text } ? Shared(text: text, isMixed: false)
            : Shared(text: "", isMixed: true)
    }

    /// Whether the user changed what the file says.
    public func replacesFileValue(of song: Song) -> Bool {
        switch kind {
        case .fileText(let path, _): song.details[keyPath: path] != nil
        case .instruments: song.details.instruments != nil
        default: false
        }
    }

    /// Shows what the file says again.
    func useFileValue(in details: inout ArchiveDetails) {
        switch kind {
        case .fileText(let path, _): details[keyPath: path] = nil
        case .instruments: details.instruments = nil
        default: break
        }
    }

    /// `old` is the shared text that the user changed. Only keywords need it, so that each song keeps its other ones.
    func set(_ text: String, replacing old: String, in details: inout ArchiveDetails, of song: Song) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        switch kind {
        case .text(let path): details[keyPath: path] = text
        case .fileText(let path, let shown):
            details[keyPath: path] = nil
            if text != song.with(details)[keyPath: shown] { details[keyPath: path] = text }
        case .people(let role): details.people[role] = Self.split(text, ";\n")
        case .trackNumber:
            if text.isEmpty { details.trackNumber = nil } else if let number = Int(text), number > 0 { details.trackNumber = number }
        case .instruments:
            let names = Self.split(text, ",;\n")
            details.instruments = nil
            if names != song.with(details).instruments { details.instruments = names }
        case .keywords:
            let names = Self.split(text, ",;\n"), keys = Set(names.map(\.nameKey))
            let removed = Set(Self.split(old, ",;\n").map(\.nameKey)).subtracting(keys)
            let others = details.keywords.filter { !removed.contains($0.nameKey) && !keys.contains($0.nameKey) }
            details.keywords = names + others
        }
    }

    private static func split(_ text: String, _ separators: String) -> [String] {
        text.components(separatedBy: CharacterSet(charactersIn: separators))
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }
}
