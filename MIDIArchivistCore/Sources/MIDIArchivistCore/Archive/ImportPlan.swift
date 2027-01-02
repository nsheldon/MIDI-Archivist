import Foundation

/// How the folders around imported files become genres, sub-genres and albums.
public struct ImportPlan: Sendable, Equatable {
    /// What the folders inside a genre's folder are.
    public enum SecondLevel: Sendable, CaseIterable { case subGenre, album }

    public struct Genre: Sendable, Equatable, Identifiable {
        public let name: String
        public let fileCount: Int
        /// The folders inside, to help the user choose.
        public let folders: [String]
        public var secondLevel: SecondLevel
        public var id: String { name }
    }

    public struct File: Sendable, Equatable {
        public let url: URL
        public var genre: String?
        public var subGenre: String?
        public var album: String?
    }

    public var usesFolderNames = true
    /// Whether the dropped folder is a genre itself, and not a folder of genres.
    public var isRootGenre: Bool { didSet { if isRootGenre != oldValue { genres = findGenres() } } }
    /// Only genres with folders inside need a choice.
    public private(set) var genres: [Genre] = []

    private let root: String
    private let items: [FolderScan.Item]

    public init(_ folder: URL, _ scan: FolderScan) {
        root = folder.lastPathComponent
        items = scan.items
        // Files directly in the folder would have no genre otherwise.
        isRootGenre = scan.items.contains { $0.folders.isEmpty }
        genres = findGenres()
    }

    public mutating func setSecondLevel(_ level: SecondLevel, of genre: String) {
        if let index = genres.firstIndex(where: { $0.name == genre }) { genres[index].secondLevel = level }
    }

    public var files: [File] {
        let levels = Dictionary(uniqueKeysWithValues: genres.map { ($0.name, $0.secondLevel) })
        return items.map { item in
            var file = File(url: item.url)
            let names = path(item)
            guard usesFolderNames, let genre = names.first else { return file }
            file.genre = genre
            if names.count > 1 {
                switch levels[genre] ?? .album {
                case .album: file.album = names[1]
                case .subGenre:
                    file.subGenre = names[1]
                    if names.count > 2 { file.album = names[2] }
                }
            }
            return file
        }
    }

    private func path(_ item: FolderScan.Item) -> [String] { (isRootGenre ? [root] : []) + item.folders }

    private func findGenres() -> [Genre] {
        var found: [(name: String, paths: [[String]])] = []
        for path in items.map(path) {
            guard let name = path.first else { continue }
            if let index = found.firstIndex(where: { $0.name == name }) {
                found[index].paths.append(path)
            } else {
                found.append((name, [path]))
            }
        }
        return found.map { name, paths in
            var folders: [String] = []
            for path in paths where path.count > 1 && !folders.contains(path[1]) { folders.append(path[1]) }
            // Folders with folders of their own are more likely to be sub-genres.
            return Genre(name: name, fileCount: paths.count, folders: folders,
                         secondLevel: paths.contains { $0.count > 2 } ? .subGenre : .album)
        }
    }
}

extension ImportPlan.File {
    /// A single file, which starts without a genre.
    public init(_ url: URL) { self.init(url: url, genre: nil, subGenre: nil, album: nil) }
}
