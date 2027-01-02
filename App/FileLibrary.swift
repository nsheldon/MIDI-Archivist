import AppKit
import CryptoKit
import MIDIArchivistCore
import Observation
import UniformTypeIdentifiers

extension UTType {
    static let midiArchive = UTType(exportedAs: "com.nathansheldon.midi-archivist.library")
}

/// The open library, and what the window shows of it.
@MainActor @Observable
final class FileLibrary {
    enum Phase: Equatable {
        case opening
        /// No library is open. The text says what went wrong with the last one.
        case closed(String?)
        case open
    }

    struct LoadedFile: Sendable {
        let analysis: FileAnalysis
        let byteCount: Int64
    }

    enum FileState: Sendable {
        case loaded(LoadedFile)
        case failed(String)
        case missing
    }

    /// The song on the right side of the window.
    struct Shown {
        let song: Song
        let url: URL?
        let state: FileState
    }

    struct ImportProgress: Equatable { var done: Int, total: Int }

    private(set) var phase = Phase.opening
    private(set) var url: URL?
    /// In the order of their file names.
    private(set) var songs: [Song] = []
    private(set) var browser = LibraryBrowser()
    /// Songs whose files can't be found.
    private(set) var missing: Set<Song.ID> = []
    private(set) var shown: Shown?
    private(set) var progress: ImportProgress?

    var filter = FileFilter() {
        didSet {
            if filter == oldValue { return }
            kept = []
            filterSongs()
        }
    }
    var place = LibraryBrowser.Place() { didSet { if place != oldValue { browse() } } }
    var selection: Set<Song.ID> = [] {
        didSet {
            if selection == oldValue { return }
            commitEdits()
            showSelection()
            if !kept.isSubset(of: selection) {
                kept.formIntersection(selection)
                filterSongs()
            }
        }
    }
    /// Goes up after every edit, even if it changed nothing.
    private(set) var editCount = 0
    @ObservationIgnored var draft: Draft?
    @ObservationIgnored private(set) lazy var noteEditor = NoteEditor(self)
    @ObservationIgnored weak var undoManager: UndoManager?
    @ObservationIgnored private(set) var editTask: Task<Void, Never>?

    /// Folders that wait for the user's choices in the import sheet.
    var proposal: ImportProposal?
    /// Something to tell the user.
    var notice: Notice?

    struct Notice {
        let title: String
        let message: String
    }

    /// Whether imported files are copied into the library.
    static let copiesFilesKey = "CopiesFiles"
    private static let bookmarkKey = "Library"

    private(set) var archive: Archive?
    private var originals: OriginalFiles?
    /// Songs that the filter lets through. Nil if there is no filter.
    private var matches: Set<Song.ID>?
    /// Selected songs that stay in the list although an edit made them stop matching the filter.
    private var kept: Set<Song.ID> = []
    /// Where songs without a copy in the library are.
    private var found: [Song.ID: OriginalFiles.Search.Found] = [:]
    /// Originals, or folders with them, that stay readable for other apps.
    @ObservationIgnored private var dragged: Set<URL> = []
    private var isStarted = false
    private var openTask: Task<Void, Never>?
    private var showTask: Task<Void, Never>?
    private var analyzeTask: Task<Void, Never>?
    private var matchTask: Task<Void, Never>?
    private var importTask: Task<Void, Never>?
    private var jobs: [ImportJob] = []
    /// Files that arrived from the Finder, or before a library was open.
    private var received: [URL] = []
    private var receiveTask: Task<Void, Never>?
    private var played: (id: Song.ID, url: URL)?

    static var suggestedName: String { "MIDI Archivist Library" }
    var name: String { url?.deletingPathExtension().lastPathComponent ?? "" }
    var isOpen: Bool { phase == .open }
    var isImporting: Bool { progress != nil }

    // MARK: Opening a library

    /// Opens the library from the last time, unless the app was started with another one.
    func start() {
        guard !isStarted else { return }
        isStarted = true
        guard let bookmark = UserDefaults.standard.data(forKey: Self.bookmarkKey) else {
            phase = .closed(nil)
            return
        }
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: bookmark, options: .withSecurityScope, bookmarkDataIsStale: &isStale),
              !url.pathComponents.contains(".Trash"), !url.pathComponents.contains(".Trashes") else {
            phase = .closed("Your library can\u{2019}t be found. It may be in the Trash, or on a disk that isn\u{2019}t connected.")
            return
        }
        open(url)
    }

    func open(_ url: URL) { change(to: url) { try await Archive.open(url) } }
    func create(_ url: URL) { change(to: url) { try Archive.create(at: url) } }

    private func change(to url: URL, _ open: @escaping @Sendable () async throws -> Archive) {
        isStarted = true
        if isImporting {
            notice = Notice(title: "An Import Is Running", message: "Wait until it is finished, or stop it, before you change libraries.")
            return
        }
        let previous = openTask
        openTask = Task {
            await previous?.value
            await finishEdits()
            if archive != nil && self.url?.standardizedFileURL == url.standardizedFileURL { return }
            let isScoped = url.startAccessingSecurityScopedResource()
            do {
                let archive = try await Task.detached(operation: open).value
                try? await archive.analyzeOutdated()
                let songs = Self.sorted(try await archive.songs())
                await close()
                self.archive = archive
                self.url = url
                originals = OriginalFiles(archive)
                if let bookmark = try? url.bookmarkData(options: .withSecurityScope) {
                    UserDefaults.standard.set(bookmark, forKey: Self.bookmarkKey)
                }
                phase = .open
                show(songs)
                findMissing()
                findMatches()
                if !received.isEmpty { importReceived() }
            } catch {
                if isScoped { url.stopAccessingSecurityScopedResource() }
                let message = (error as? CocoaError)?.code == .fileWriteFileExists
                    ? "\u{201C}\(url.lastPathComponent)\u{201D} already exists. Open it, or choose another name."
                    : error.localizedDescription
                if archive == nil { phase = .closed(message) } else { notice = Notice(title: "Can\u{2019}t Open Library", message: message) }
            }
        }
    }

    private func close() async {
        showTask?.cancel()
        analyzeTask?.cancel()
        analyzeTask = nil
        matchTask?.cancel()
        matchTask = nil
        undoManager?.removeAllActions(withTarget: self)
        await originals?.close()
        dragged.forEach { $0.stopAccessingSecurityScopedResource() }
        (found, dragged) = ([:], [])
        if archive != nil { url?.stopAccessingSecurityScopedResource() }
        (archive, originals, url, played) = (nil, nil, nil, nil)
        (selection, shown, missing, kept) = ([], nil, [], [])
        (place, filter) = (LibraryBrowser.Place(), FileFilter())
    }

    func chooseNew() {
        let panel = NSSavePanel()
        panel.title = "New Library"
        panel.message = "Choose where to keep your library. It holds copies of your MIDI files and everything you write about them."
        panel.prompt = "Create"
        panel.nameFieldStringValue = Self.suggestedName
        panel.allowedContentTypes = [.midiArchive]
        panel.directoryURL = FileManager.default.urls(for: .musicDirectory, in: .userDomainMask).first
        if panel.runModal() == .OK, let url = panel.url { create(url) }
    }

    func chooseExisting() {
        let panel = NSOpenPanel()
        panel.message = "Choose a MIDI Archivist library."
        panel.allowedContentTypes = [.midiArchive]
        if panel.runModal() == .OK, let url = panel.url { open(url) }
    }

    // MARK: Showing songs

    var visibleSongs: [Song] { browser.songs }
    func song(_ id: Song.ID) -> Song? { songs.first { $0.id == id } }

    private static func sorted(_ songs: [Song]) -> [Song] {
        songs.sorted { $0.fileName.localizedStandardCompare($1.fileName) == .orderedAscending }
    }

    private func show(_ songs: [Song], following followed: [Song.ID] = []) {
        self.songs = songs
        if !followed.isEmpty {
            let followed = Set(followed)
            place.follow(songs.filter { followed.contains($0.id) })
        }
        place.update(for: songs)
        let ids = Set(songs.map(\.id))
        if !selection.isSubset(of: ids) { selection.formIntersection(ids) }
        refilter()
        updateShown()
    }

    /// Filters again after songs changed. The selected ones stay, or the user couldn't finish editing them.
    private func refilter() {
        if let matches { kept = selection.intersection(matches) }
        filterSongs()
    }

    /// The columns go along with the songs in `followed`, if they are still selected or nothing is.
    func reload(following followed: [Song.ID] = []) async {
        guard let archive else { return }
        do {
            let songs = try await archive.songs()
            if archive === self.archive {
                show(Self.sorted(songs), following: selection.isSubset(of: followed) ? followed : [])
                findMatches()
            }
        } catch {
            notice = Notice(title: "Can\u{2019}t Read Library", message: error.localizedDescription)
        }
    }

    /// Runs changes to the library one after the other.
    func enqueueEdit(_ edit: @escaping @MainActor (Archive) async -> Void) {
        guard let archive else { return }
        let previous = editTask
        editTask = Task {
            await previous?.value
            await edit(archive)
            editCount += 1
        }
    }

    /// The song on the right can have new details, and its file can be in another folder.
    private func updateShown() {
        guard let shown, let song = song(shown.song.id), song != shown.song else { return }
        let isCopy = archive?.file(of: shown.song) == shown.url
        self.shown = Shown(song: song, url: isCopy ? archive?.file(of: song) : shown.url, state: shown.state)
    }

    private func filterSongs() {
        matches = filter.isActive ? Set(songs.filter { filter.matches($0) }.map(\.id)).union(kept) : nil
        browse()
    }

    private func browse() {
        browser = LibraryBrowser(songs, isMatch: { matches?.contains($0.id) ?? true }, place: place)
        // Commands work on the selection, so it can't have songs that aren't in the list.
        let visible = Set(browser.songs.map(\.id))
        if !selection.isSubset(of: visible) { selection.formIntersection(visible) }
    }

    struct Reveal: Equatable {
        let song: Song.ID
        /// Makes each one different, so that the list scrolls again to the same song.
        let id = UUID()
    }

    /// The song that the list should scroll to.
    private(set) var revealed: Reveal?

    /// Selects songs, and makes sure that they are in the list and can be seen.
    func reveal(_ ids: [Song.ID]) {
        if !Set(ids).isSubset(of: Set(browser.songs.map(\.id))) {
            place = LibraryBrowser.Place()
            if let matches, !matches.isSuperset(of: ids) { filter = FileFilter() }
        }
        selection = Set(ids)
        revealed = visibleSongs.first { selection.contains($0.id) }.map { Reveal(song: $0.id) }
    }

    private func showSelection() {
        showTask?.cancel()
        guard selection.count == 1, let song = selection.first.flatMap(song) else {
            shown = nil
            return
        }
        showTask = Task {
            // The last song stays until this one is ready, unless that takes long.
            let clear = Task {
                try await Task.sleep(for: .milliseconds(300))
                shown = nil
            }
            let result = await read(song)
            clear.cancel()
            if !Task.isCancelled { shown = result }
        }
    }

    /// The selected file, if it could be read.
    var selectedFile: (url: URL, analysis: FileAnalysis)? {
        guard selection.count == 1, let shown, selection.contains(shown.song.id), let url = shown.url,
              case .loaded(let file) = shown.state else { return nil }
        return (url, file.analysis)
    }

    private func read(_ song: Song) async -> Shown {
        guard let archive, let url = await originals?.file(of: song) else {
            missing.insert(song.id)
            return Shown(song: song, url: nil, state: .missing)
        }
        missing.remove(song.id)
        let (state, hash) = await Task.detached { Self.read(url) }.value
        var song = song
        if let hash, hash != song.hash, (try? await archive.reread(song.id, from: url)) != nil {
            // Another app saved changes to the file.
            if let new = try? await archive.song(song.id) {
                song = new
                replace(new)
                findMatches()
            }
        }
        return Shown(song: song, url: url, state: state)
    }

    func replace(_ song: Song) {
        guard let index = songs.firstIndex(where: { $0.id == song.id }) else { return }
        songs[index] = song
        refilter()
        updateShown()
    }

    private nonisolated static func read(_ url: URL) -> (FileState, hash: Data?) {
        do {
            let data = try MIDIFile.contents(of: url)
            return (.loaded(LoadedFile(analysis: FileAnalysis(try MIDIFile(data: data)), byteCount: Int64(data.count))),
                    Data(SHA256.hash(data: data)))
        } catch {
            return (.failed(error.localizedDescription), nil)
        }
    }

    /// Looks for the files of all songs, because a disk can be disconnected and originals can move.
    func findMissing() {
        guard let originals else { return }
        let songs = songs
        Task {
            let search = await originals.search(for: songs)
            guard originals === self.originals else { return }
            (missing, found) = (search.missing, search.found)
            if analyzeTask != nil { return }
            analyzeTask = Task {
                if await originals.analyzeOutdated(songs, search.found), originals === self.originals { await reload() }
                if !Task.isCancelled { analyzeTask = nil }
            }
        }
    }

    /// Compares the music of all songs if there are new ones.
    private func findMatches() {
        guard let archive, matchTask == nil else { return }
        matchTask = Task {
            let hasNew = (try? await archive.updateMatches()) ?? false
            if Task.isCancelled { return }
            matchTask = nil
            if hasNew { await reload() }
        }
    }

    /// The file that another app gets when a song is dragged to it. This can't wait for a search, so it uses the last one.
    func fileToDrag(_ song: Song) -> URL? {
        let original = found[song.id]
        // The other app gets its permission from this app, which keeps it until the library closes.
        if let base = original?.base, !dragged.contains(base), base.startAccessingSecurityScopedResource() { dragged.insert(base) }
        guard let file = original?.file ?? archive?.file(of: song),
              FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) else { return nil }
        return file
    }

    // MARK: Using songs

    /// Gets a song ready for the player. Nil if there is a problem, which the user sees in a message.
    func fileToPlay(_ id: Song.ID) async -> (url: URL, analysis: FileAnalysis)? {
        guard let song = song(id), let archive else { return nil }
        let result = shown?.song.id == id ? shown! : await read(song)
        guard let url = result.url, case .loaded(let file) = result.state else {
            if case .failed(let message) = result.state {
                notice = Notice(title: "Can\u{2019}t Play File", message: message)
            } else {
                notice = Notice(title: "Can\u{2019}t Find File", message: Self.missingMessage(song))
            }
            return nil
        }
        played = (id, url)
        try? await archive.markPlayed(id)
        if let new = try? await archive.song(id) { replace(new) }
        return (url, file.analysis)
    }

    /// Which song a file in the player is.
    func playedSong(_ url: URL?) -> Song.ID? { url != nil && played?.url == url ? played?.id : nil }

    /// The file to send to another app or show in the Finder.
    func file(_ id: Song.ID) async -> URL? {
        guard let song = song(id) else { return nil }
        if let url = await originals?.file(of: song) { return url }
        missing.insert(id)
        notice = Notice(title: "Can\u{2019}t Find File", message: Self.missingMessage(song))
        return nil
    }

    func original(_ id: Song.ID) async -> URL? {
        guard let song = song(id) else { return nil }
        if let url = await originals?.original(of: song) { return url }
        notice = Notice(title: "Can\u{2019}t Find Original", message: "The original of \u{201C}\(song.fileName)\u{201D} was moved or "
            + "deleted, or it is on a disk that isn\u{2019}t connected. The library\u{2019}s copy is still there.")
        return nil
    }

    static func missingMessage(_ song: Song) -> String {
        "\u{201C}\(song.fileName)\u{201D} was moved or deleted, or it is on a disk that isn\u{2019}t connected."
    }

    func remove(_ ids: Set<Song.ID>) {
        guard let archive else { return }
        Task {
            await finishEdits()
            do {
                let problems = try await archive.remove(Array(ids))
                if let problem = problems.first {
                    notice = Notice(title: "Can\u{2019}t Remove \(problems.count == 1 ? "File" : "\(problems.count) Files")",
                                    message: "\(problem.fileName): \(problem.message)")
                }
            } catch {
                notice = Notice(title: "Can\u{2019}t Remove Files", message: error.localizedDescription)
            }
            await reload()
        }
    }

    /// A file with other contents than the song it was chosen for.
    struct Replacement {
        let song: Song
        let url: URL
    }
    var replacement: Replacement?

    func chooseFile(for song: Song) {
        let panel = NSOpenPanel()
        panel.message = "Find \u{201C}\(song.fileName)\u{201D}."
        panel.prompt = "Use This File"
        panel.allowedContentTypes = [.midi]
        if panel.runModal() == .OK, let url = panel.url { use(url, for: song, acceptingChanges: false) }
    }

    func use(_ url: URL, for song: Song, acceptingChanges: Bool) {
        guard let archive else { return }
        Task {
            do {
                let access = await Task.detached { OriginalFiles.access(to: url) }.value
                // The app only asks for a file if none of the old locations work.
                let isDone = try await archive.locate(song.id, at: url, access: access, replacing: song.locations.map(\.id),
                                                      acceptingChanges: acceptingChanges)
                guard isDone else {
                    replacement = Replacement(song: song, url: url)
                    return
                }
                await reload()
                missing.remove(song.id)
                findMissing()
                showSelection()
            } catch {
                notice = Notice(title: "Can\u{2019}t Use File", message: error.localizedDescription)
            }
        }
    }

    // MARK: Importing

    struct ImportProposal: Identifiable {
        let id = UUID()
        var plans: [ImportPlan]
        fileprivate let sources: [URL]
    }

    private struct ImportJob {
        let files: [ImportPlan.File]
        /// The files and folders that the user chose, which are what the app may read.
        let sources: [URL]
        let isFolder: Bool
    }

    static func canImport(_ url: URL) -> Bool {
        FolderScan.isMIDIFile(url) || FolderScan.isFolder(url) || isLibrary(url)
    }

    private static func isLibrary(_ url: URL) -> Bool { url.pathExtension.lowercased() == Archive.fileExtension }

    func chooseFiles() {
        let panel = NSOpenPanel()
        panel.message = "Choose MIDI files, or folders with MIDI files."
        panel.prompt = "Import"
        panel.allowedContentTypes = [.midi, .folder]
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK { importItems(panel.urls) }
    }

    /// Files from the Finder can arrive in several groups, so this waits for the rest of them.
    func receive(_ urls: [URL]) {
        if let library = urls.first(where: Self.isLibrary) { open(library) }
        received += urls.filter { !Self.isLibrary($0) }
        receiveTask?.cancel()
        receiveTask = Task {
            guard (try? await Task.sleep(for: .milliseconds(200))) != nil else { return }
            importReceived()
        }
    }

    private func importReceived() {
        // Without a library, the files wait until there is one.
        guard isOpen else { return }
        let urls = received
        received = []
        importItems(urls)
    }

    /// Imports files right away, and asks about folders first.
    func importItems(_ urls: [URL]) {
        if let library = urls.first(where: Self.isLibrary) { return open(library) }
        guard isOpen else {
            received += urls
            return
        }
        let folders = urls.filter(FolderScan.isFolder)
        let files = urls.filter { FolderScan.isMIDIFile($0) && !folders.contains($0) }
        if !files.isEmpty { add(ImportJob(files: files.map { ImportPlan.File($0) }, sources: files, isFolder: false)) }
        if folders.isEmpty { return }
        Task {
            let scans = await Task.detached {
                folders.map { folder in
                    let isScoped = folder.startAccessingSecurityScopedResource()
                    defer { if isScoped { folder.stopAccessingSecurityScopedResource() } }
                    let scan = FolderScan(folder)
                    return (plan: ImportPlan(folder, scan), isDepthLimited: scan.isDepthLimited)
                }
            }.value
            var notes: [String] = []
            for (plan, isDepthLimited) in scans {
                if plan.fileCount == 0 { notes.append("No MIDI files found in \u{201C}\(plan.root)\u{201D}.") }
                if isDepthLimited {
                    notes.append("MIDI files more than \(FolderScan.maximumDepth) folders deep in "
                        + "\u{201C}\(plan.root)\u{201D} are not included.")
                }
            }
            let plans = scans.map(\.plan).filter { $0.fileCount > 0 }
            if !notes.isEmpty { notice = Notice(title: "Folder Scan", message: notes.joined(separator: "\n")) }
            if !plans.isEmpty { proposal = ImportProposal(plans: plans, sources: folders) }
        }
    }

    func accept(_ proposal: ImportProposal) {
        add(ImportJob(files: proposal.plans.flatMap(\.files), sources: proposal.sources, isFolder: true))
    }

    func stopImport() { importTask?.cancel() }

    private func add(_ job: ImportJob) {
        jobs.append(job)
        progress = ImportProgress(done: progress?.done ?? 0, total: (progress?.total ?? 0) + job.files.count)
        if importTask != nil { return }
        importTask = Task {
            while !jobs.isEmpty {
                let job = jobs.removeFirst()
                await run(job)
                if Task.isCancelled { jobs = [] }
            }
            progress = nil
            importTask = nil
        }
    }

    private func run(_ job: ImportJob) async {
        guard let archive else { return }
        let scoped = job.sources.filter { $0.startAccessingSecurityScopedResource() }
        defer { scoped.forEach { $0.stopAccessingSecurityScopedResource() } }
        let sources = job.sources
        let access = await Task.detached { sources.compactMap(OriginalFiles.access) }.value
        let copying = UserDefaults.standard.object(forKey: Self.copiesFilesKey) as? Bool ?? true
        let start = progress?.done ?? 0
        let report = await archive.importFiles(job.files, copying: copying, access: access) { count in
            Task { @MainActor in
                if let done = self.progress?.done, start + count > done { self.progress?.done = start + count }
            }
        }
        progress?.done = start + job.files.count
        await reload()
        findMissing()
        if !job.isFolder, !report.songs.isEmpty { reveal(report.songs) }
        if let message = report.message(isFolder: job.isFolder) { notice = Notice(title: "Import", message: message) }
    }
}
