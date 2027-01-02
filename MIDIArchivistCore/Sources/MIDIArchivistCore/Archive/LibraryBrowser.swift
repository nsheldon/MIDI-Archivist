import Foundation

/// The genre, sub-genre and album columns, and the songs that match what is chosen in them.
public struct LibraryBrowser: Sendable {
    public enum Level: Int, Sendable, CaseIterable {
        case genre, subGenre, album

        func name(of song: Song) -> String? {
            switch self {
            case .genre: song.details.genre
            case .subGenre: song.details.subGenre
            case .album: song.details.album
            }
        }
    }

    public enum Choice: Sendable, Hashable {
        case all
        /// The value is the same for names that differ only in case.
        case named(String)
        /// Songs without a name at this level.
        case none

        public static func name(_ name: String) -> Choice { .named(name.nameKey) }

        func includes(_ name: String?) -> Bool {
            switch self {
            case .all: true
            case .named(let key): name?.nameKey == key
            case .none: name == nil
            }
        }
    }

    /// What is chosen in the columns. A column stays empty until something is chosen in the one before it.
    public struct Place: Sendable, Equatable {
        private var choices: [Choice] = []

        public init() {}

        public subscript(level: Level) -> Choice? { choices.indices.contains(level.rawValue) ? choices[level.rawValue] : nil }

        /// Clears the columns after this one.
        public mutating func choose(_ choice: Choice?, in level: Level) {
            guard choices.count >= level.rawValue else { return }
            choices.removeSubrange(level.rawValue...)
            if let choice { choices.append(choice) }
        }

        func includes(_ song: Song, before end: Level? = nil) -> Bool {
            zip(Level.allCases, choices).allSatisfy { level, choice in
                level.rawValue >= end?.rawValue ?? .max || choice.includes(level.name(of: song))
            }
        }

        /// Clears choices that no song has anymore.
        public mutating func update(for songs: [Song]) {
            while let last = choices.last, last != .all, !songs.contains(where: { includes($0) }) { choices.removeLast() }
        }
    }

    public struct Item: Sendable, Equatable, Identifiable {
        public let choice: Choice
        /// Empty for "All" and "None".
        public let name: String
        public let count: Int
        public var id: Choice { choice }
    }

    private let columns: [[Item]]
    public let songs: [Song]

    public init() { self.init([], isMatch: { _ in true }, place: Place()) }

    /// `isMatch` is false for songs that the filter leaves out.
    public init(_ all: [Song], isMatch: (Song) -> Bool, place: Place) {
        let songs = all.map { (song: $0, isMatch: isMatch($0)) }
        columns = Level.allCases.map { level in
            if level != .genre && place[Level(rawValue: level.rawValue - 1)!] == nil { return [] }
            var names: [Choice: String] = [:], counts: [Choice: Int] = [:], total = 0
            for (song, isMatch) in songs where place.includes(song, before: level) {
                let name = level.name(of: song), choice = name.map(Choice.name) ?? .none
                if names[choice] == nil { names[choice] = name ?? "" }
                if isMatch { counts[choice, default: 0] += 1; total += 1 }
            }
            // The chosen item stays, even if the filter leaves nothing in it.
            let items = names.map { Item(choice: $0, name: $1, count: counts[$0] ?? 0) }
                .filter { $0.count > 0 || $0.choice == place[level] }
            let named = items.filter { $0.choice != .none }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            // "None" would be the same as "All" if nothing has a name.
            let none = items.filter { $0.choice == .none && (!named.isEmpty || place[level] == Choice.none) }
            return [Item(choice: .all, name: "", count: total)] + named + none
        }
        var visible = songs.filter { $0.isMatch && place.includes($0.song) }.map(\.song)
        if case .named = place[.album] {
            visible = visible.enumerated().sorted {
                ($0.element.details.trackNumber ?? .max, $0.offset) < ($1.element.details.trackNumber ?? .max, $1.offset)
            }.map(\.element)
        }
        self.songs = visible
    }

    public func items(_ level: Level) -> [Item] { columns[level.rawValue] }
}
