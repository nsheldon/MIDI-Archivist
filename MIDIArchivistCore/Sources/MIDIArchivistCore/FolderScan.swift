import Foundation

/// The MIDI files in a folder and its subfolders, in the order a sidebar shows them.
public struct FolderScan: Sendable, Equatable {
    public struct Item: Sendable, Equatable {
        public let url: URL
        /// Names of the subfolders that lead to the file.
        public let folders: [String]
    }

    public private(set) var items: [Item] = []
    /// True if MIDI files were left out because they are in deeper subfolders.
    public private(set) var isDepthLimited = false

    public static let maximumDepth = 6

    public static func isMIDIFile(_ url: URL) -> Bool {
        ["mid", "midi"].contains(url.pathExtension.lowercased())
    }

    public static func isFolder(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
    }

    public init(_ folder: URL) {
        scan(folder, folders: [])
    }

    private mutating func scan(_ folder: URL, folders: [String]) {
        let contents = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles)) ?? []
        let sorted = contents.sorted { $0.lastPathComponent.lowercased() < $1.lastPathComponent.lowercased() }
        let subfolders = sorted.filter(Self.isFolder)
        let files = sorted.filter { Self.isMIDIFile($0) && !subfolders.contains($0) }
        guard folders.count <= Self.maximumDepth else {
            if !files.isEmpty { isDepthLimited = true }
            return
        }
        items += files.map { Item(url: $0, folders: folders) }
        for subfolder in subfolders {
            // Songs in a library aren't files to import.
            if subfolder.pathExtension == Archive.fileExtension { continue }
            scan(subfolder, folders: folders + [subfolder.lastPathComponent])
        }
    }
}
