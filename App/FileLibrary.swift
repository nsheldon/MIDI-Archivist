import Foundation
import MIDIArchivistCore
import Observation

/// The files shown in the sidebar.
@MainActor @Observable
final class FileLibrary {
    struct LoadedFile: Sendable {
        let name: String
        let analysis: FileAnalysis
        let facts: SongFacts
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
    var filter = FileFilter() {
        didSet { if filter != oldValue { hiddenFiles = Set(rows.map(\.id).filter(isHidden)) } }
    }
    /// Files that the filter leaves out.
    private var hiddenFiles: Set<Row.ID> = []
    var selection: Row.ID?
    var isImporterPresented = false
    /// Something to tell the user about the last folder that was opened.
    var notice: String?

    /// Folders the sandbox lets the app read until the list is replaced.
    private var openFolders: [URL] = []
    /// Changes when the list is replaced, so that late results are dropped.
    private var generation = 0
    private var loadTask: Task<Void, Never>?

    /// The selected file, unless the filter hides it.
    var selectedRow: Row? {
        guard let selection, !hiddenFiles.contains(selection) else { return nil }
        return rows.first { $0.id == selection }
    }

    /// The selected file, if it could be read.
    var selectedFile: (url: URL, analysis: FileAnalysis)? { selectedRow.flatMap { file($0.id) } }

    func row(_ id: Row.ID) -> Row? { rows.first { $0.id == id } }

    func file(_ id: Row.ID) -> (url: URL, analysis: FileAnalysis)? {
        guard case .loaded(let loaded) = states[id], let row = row(id) else { return nil }
        return (row.url, loaded.analysis)
    }

    /// The files that match the filter, and the folders that contain them.
    var visibleRows: [Row] {
        if hiddenFiles.isEmpty { return rows }
        var visible: [Row] = []
        // Folders that are shown only if a file inside them is.
        var folders: [Row] = []
        for row in rows {
            folders.removeAll { $0.depth >= row.depth }
            if row.isFolder {
                folders.append(row)
            } else if !hiddenFiles.contains(row.id) {
                visible += folders + [row]
                folders = []
            }
        }
        return visible
    }

    var fileCount: Int { rows.count { !$0.isFolder } }
    var visibleFileCount: Int { fileCount - hiddenFiles.count }
    var isLoading: Bool { states.count < fileCount }

    /// Files that are still loading or can't be opened always stay visible.
    private func isHidden(_ id: Row.ID) -> Bool {
        guard case .loaded(let file) = states[id] else { return false }
        return !filter.matches(file.facts, fileName: file.name)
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

    func removeAll() {
        generation += 1
        loadTask?.cancel()
        loadTask = nil
        rows = []
        states = [:]
        hiddenFiles = []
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
                // Redrawing a long list for every file is slow, so add results in batches.
                var finished: [Row.ID: LoadState] = [:]
                var lastUpdate = ContinuousClock.now
                for await (id, state) in group {
                    guard current == generation else { return }
                    finished[id] = state
                    addNext()
                    if lastUpdate.duration(to: .now) > .milliseconds(200) {
                        add(finished)
                        finished = [:]
                        lastUpdate = .now
                    }
                }
                if current == generation { add(finished) }
            }
        }
    }

    private func add(_ results: [Row.ID: LoadState]) {
        states.merge(results) { _, new in new }
        let hidden = results.keys.filter(isHidden)
        if !hidden.isEmpty { hiddenFiles.formUnion(hidden) }
    }

    private nonisolated static func read(_ url: URL) -> LoadState {
        // Needed in the sandbox for files chosen in the open panel.
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let analysis = FileAnalysis(try MIDIFile(contentsOf: url))
            let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            return .loaded(LoadedFile(name: url.lastPathComponent, analysis: analysis, facts: SongFacts(analysis), byteCount: Int64(size)))
        } catch {
            return .failed(error.localizedDescription)
        }
    }
}
