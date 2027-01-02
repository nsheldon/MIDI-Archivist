import Foundation

/// The genre, sub-genre and album columns, and the songs that match what is chosen in them.
public struct LibraryBrowser: Sendable {
    public enum Level: Int, Sendable, CaseIterable {
        case genre, subGenre, album

        var path: WritableKeyPath<ArchiveDetails, String?> {
            switch self {
            case .genre: \.genre
            case .subGenre: \.subGenre
            case .album: \.album
            }
        }

        public func name(of song: Song) -> String? { song.details[keyPath: path] }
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

        /// Clears choices that no song has anymore. Songs without a genre can always be chosen, even if there are none.
        public mutating func update(for songs: [Song]) {
            while let last = choices.last, last != .all, choices != [.none], !songs.contains(where: { includes($0) }) { choices.removeLast() }
        }

        /// Keeps songs in the list after they were edited, by going where they are now.
        public mutating func follow(_ songs: [Song]) {
            guard let first = songs.first else { return }
            for (index, level) in zip(choices.indices, Level.allCases) where !songs.allSatisfy({ choices[index].includes(level.name(of: $0)) }) {
                let choice = level.name(of: first).map(Choice.name) ?? .none
                choices[index] = songs.allSatisfy { choice.includes(level.name(of: $0)) } ? choice : .all
            }
        }
    }

    public struct Item: Sendable, Equatable, Identifiable {
        public let choice: Choice
        /// Empty for "All" and "None".
        public let name: String
        public let count: Int
        public var id: Choice { choice }
    }

    /// Where songs go when they are dropped on an item.
    public struct Destination: Sendable, Equatable {
        fileprivate var names: [Level: String?] = [:]

        /// A sub-genre belongs to its genre, so it is cleared if only the genre changes. The album stays.
        public func move(_ details: inout ArchiveDetails) {
            if let genre = names[.genre], genre?.nameKey != details.genre?.nameKey { details.subGenre = nil }
            for (level, name) in names { details[keyPath: level.path] = name }
        }
    }

    private let columns: [[Item]]
    private let place: Place
    /// Every song in the library, even if the filter leaves it out.
    private let all: [Song]
    public let songs: [Song]

    public init() { self.init([], isMatch: { _ in true }, place: Place()) }

    /// `isMatch` is false for songs that the filter leaves out.
    public init(_ all: [Song], isMatch: (Song) -> Bool, place: Place) {
        self.all = all
        self.place = place
        let songs = all.map { (song: $0, isMatch: isMatch($0)) }
        columns = Level.allCases.map { level in
            if level != .genre && place[Level(rawValue: level.rawValue - 1)!] == nil { return [] }
            // Songs without a genre always have an item, so that the user can find them and drop others there.
            var names: [Choice: String] = level == .genre ? [.none: ""] : [:], counts: [Choice: Int] = [:], total = 0
            for (song, isMatch) in songs where place.includes(song, before: level) {
                let name = level.name(of: song), choice = name.map(Choice.name) ?? .none
                if names[choice] == nil { names[choice] = name ?? "" }
                if isMatch { counts[choice, default: 0] += 1; total += 1 }
            }
            // The chosen item stays, even if the filter leaves nothing in it.
            let items = names.map { Item(choice: $0, name: $1, count: counts[$0] ?? 0) }
                .filter { $0.count > 0 || $0.choice == place[level] || (level == .genre && $0.choice == .none) }
            let named = items.filter { $0.choice != .none }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            // In the other columns, "None" would be the same as "All" if nothing has a name.
            let none = items.filter { $0.choice == .none && (level == .genre || !named.isEmpty || place[level] == Choice.none) }
            return [Item(choice: .all, name: "", count: total)] + none + named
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

    /// Nil for "All", which isn't a place.
    public func destination(_ choice: Choice, in level: Level) -> Destination? {
        if choice == .all { return nil }
        var destination = Destination()
        for current in Level.allCases where current.rawValue <= level.rawValue {
            guard let choice = current == level ? choice : place[current] else { continue }
            switch choice {
            case .all: break
            case .none: destination.names[current] = .some(nil)
            case .named: destination.names[current] = items(current).first { $0.choice == choice }?.name
            }
        }
        return destination
    }

    /// The songs in an item, with the ones that the filter leaves out.
    public func contents(of choice: Choice, in level: Level) -> [Song.ID] {
        all.filter { place.includes($0, before: level) && choice.includes(level.name(of: $0)) }.map(\.id)
    }

    /// Every song in the chosen place, with the ones that the filter leaves out.
    public var contents: [Song.ID] { all.filter { place.includes($0) }.map(\.id) }

    /// The name that an item would join if it was renamed, as it is spelled now.
    public func merges(_ choice: Choice, in level: Level, into name: String) -> String? {
        let key = Choice.name(name.trimmingCharacters(in: .whitespacesAndNewlines))
        if key == choice { return nil }
        return all.first { place.includes($0, before: level) && key.includes(level.name(of: $0)) }.flatMap(level.name)
    }
}
