import Foundation
import MIDIExaminerCore
import Observation

/// The files shown in the sidebar.
@MainActor @Observable
final class FileLibrary {
    struct LoadedFile: Sendable {
        let analysis: FileAnalysis
        let byteCount: Int64
    }

    enum LoadState: Sendable {
        case loaded(LoadedFile)
        case failed(String)
    }

    /// A sidebar row: a file, or the name of a subfolder above its files.
    struct Row: Identifiable {
        let id = UUID()
        let url: URL
        let isFolder: Bool
        let depth: Int
    }

    private(set) var rows: [Row] = []
    /// Results by row. A row without one is still loading.
    private(set) var states: [Row.ID: LoadState] = [:]
    var selection: Row.ID?
    var isImporterPresented = false
    /// Something to tell the user about the last folder that was opened.
    var notice: String?

    /// Folders the sandbox lets the app read until the list is replaced.
    private var openFolders: [URL] = []
    /// Changes when the list is replaced, so that late results are dropped.
    private var generation = 0
    private var loadTask: Task<Void, Never>?

    var selectedRow: Row? {
        rows.first { $0.id == selection }
    }

    static func canOpen(_ url: URL) -> Bool {
        FolderScan.isMIDIFile(url) || FolderScan.isFolder(url)
    }

    /// Adds files to the list. Opening a folder replaces the list with its contents.
    func open(_ urls: [URL]) {
        let urls = urls.map(\.standardizedFileURL)
        let folders = urls.filter(FolderScan.isFolder)
        if folders.isEmpty {
            openFiles(urls)
        } else {
            removeAll()
            openFolders = folders.filter { $0.startAccessingSecurityScopedResource() }
            Task { await openFolders(folders, files: urls.filter { !folders.contains($0) }) }
        }
    }

    private func openFiles(_ urls: [URL]) {
        var new: [Row] = []
        for url in urls {
            if let row = rows.first(where: { $0.url == url && !$0.isFolder }) {
                selection = row.id
            } else {
                let row = Row(url: url, isFolder: false, depth: 0)
                rows.append(row)
                new.append(row)
                selection = row.id
            }
        }
        load(new)
    }

    private func openFolders(_ folders: [URL], files: [URL]) async {
        let current = generation
        let scans = await Task.detached { folders.map { ($0, FolderScan($0)) } }.value
        guard current == generation else { return }

        var notices: [String] = []
        var new: [Row] = []
        for (folder, scan) in scans {
            if scan.items.isEmpty {
                notices.append("No MIDI files found in \u{201C}\(folder.lastPathComponent)\u{201D}.")
            }
            if scan.isDepthLimited {
                notices.append("MIDI files more than \(FolderScan.maximumDepth) folders deep in "
                    + "\u{201C}\(folder.lastPathComponent)\u{201D} were not included.")
            }
            var shown: Set<[String]> = []
            for item in scan.items {
                for depth in item.folders.indices where shown.insert(Array(item.folders[...depth])).inserted {
                    let url = item.folders[...depth].reduce(folder) { $0.appending(path: $1) }
                    new.append(Row(url: url, isFolder: true, depth: depth))
                }
                new.append(Row(url: item.url, isFolder: false, depth: item.folders.count))
            }
        }
        rows = new
        selection = new.first { !$0.isFolder }?.id
        load(new.filter { !$0.isFolder })
        if !files.isEmpty { openFiles(files) }
        if !notices.isEmpty { notice = notices.joined(separator: "\n") }
    }

    private func removeAll() {
        generation += 1
        loadTask?.cancel()
        loadTask = nil
        rows = []
        states = [:]
        selection = nil
        openFolders.forEach { $0.stopAccessingSecurityScopedResource() }
        openFolders = []
    }

    /// Reads files in the background, a few at a time.
    private func load(_ rows: [Row]) {
        guard !rows.isEmpty else { return }
        let previous = loadTask, current = generation
        loadTask = Task {
            await previous?.value
            await withTaskGroup(of: (Row.ID, LoadState).self) { group in
                var waiting = rows.makeIterator()
                func addNext() {
                    guard !Task.isCancelled, let row = waiting.next() else { return }
                    group.addTask { (row.id, Self.read(row.url)) }
                }
                for _ in 0..<ProcessInfo.processInfo.activeProcessorCount { addNext() }
                for await (id, state) in group {
                    guard current == generation else { return }
                    states[id] = state
                    addNext()
                }
            }
        }
    }

    private nonisolated static func read(_ url: URL) -> LoadState {
        // Needed in the sandbox for files chosen in the open panel.
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let analysis = FileAnalysis(try MIDIFile(contentsOf: url))
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            return .loaded(LoadedFile(analysis: analysis, byteCount: Int64(size)))
        } catch {
            return .failed(error.localizedDescription)
        }
    }
}
