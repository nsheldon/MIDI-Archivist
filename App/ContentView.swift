import MIDIArchivistCore
import SwiftUI

struct ContentView: View {
    @Bindable var library: FileLibrary
    let player: Player
    @Bindable var opener: FileOpener
    @Bindable var translator: Translator
    @Environment(\.openWindow) private var openWindow
    @Environment(\.undoManager) private var undoManager
    /// Kept here so that the same tab stays open while moving from file to file.
    @State private var tab = DetailTab.overview
    @AppStorage("ColumnsHeight") private var columnsHeight = 200.0
    /// Songs that the user is asked about before they are removed.
    @State private var removing: Set<Song.ID> = []

    var body: some View {
        Group {
            switch library.phase {
            case .opening: ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            case .closed(let problem): SetupView(library: library, problem: problem)
            case .open: browser
            }
        }
        .task { library.start() }
        .onChange(of: undoManager, initial: true) { library.undoManager = undoManager }
        // The scene phase doesn't change when the user switches between apps.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in library.findMissing() }
        .dropDestination(for: URL.self) { urls, _ in
            // Songs from the list are in the library already.
            if !SongDrag.current.isEmpty { return false }
            let accepted = urls.filter(FileLibrary.canImport)
            library.importItems(accepted)
            return !accepted.isEmpty
        }
        .sheet(item: $library.proposal) { ImportSheet(proposal: $0, accept: library.accept) }
        .alert(library.notice?.title ?? "", isPresented: isSet($library.notice)) {
            Button("OK") {}
        } message: {
            Text(library.notice?.message ?? "")
        }
        .alert("Can\u{2019}t Open File", isPresented: isSet($opener.problem)) {
            if let file = opener.problem?.file {
                Button("Show in Finder") { FileOpener.showInFinder(file) }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(opener.problem?.message ?? "")
        }
    }

    private var browser: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                FilterPanel(filter: $library.filter)
                Divider()
                GeometryReader { proxy in
                    let limits = 70...max(Double(proxy.size.height) - 120, 70)
                    let height = min(max(columnsHeight, limits.lowerBound), limits.upperBound)
                    VStack(spacing: 0) {
                        LibraryColumns(library: library)
                            .frame(height: height)
                        ResizeHandle(name: "columns", height: height, limits: limits) { columnsHeight = $0 }
                        fileList
                    }
                }
                Divider()
                SidebarFooter(library: library)
            }
            .navigationSplitViewColumnWidth(min: 290, ideal: 330)
        } detail: {
            detail
        }
        .navigationTitle(library.shown?.song.fileName ?? "MIDI Archivist")
        .navigationSubtitle(library.name)
        .toolbar {
            Button("Play", systemImage: "play.fill") { play(library.selection.first) }
                .disabled(library.selectedFile == nil)
                .help("Play this file on a MIDI device")
            Button("Import…", systemImage: "square.and.arrow.down") { library.chooseFiles() }
                .help("Add MIDI files or folders to the library")
            if Translator.isAvailable {
                Toggle("Translate", systemImage: "character.bubble", isOn: $translator.isOn)
                    .help("Show titles and other text in your language")
            }
        }
        .translates(with: translator)
        .task(id: TranslationRequest(isOn: translator.isOn, file: library.selectedFile?.url)) {
            if let file = library.selectedFile { await translator.translate(file.analysis) }
        }
        .confirmationDialog(removing.count == 1 ? "Remove this file from the library?"
                            : "Remove \(removing.count.formatted()) files from the library?",
                            isPresented: Binding(get: { !removing.isEmpty }, set: { if !$0 { removing = [] } })) {
            Button("Remove", role: .destructive) { library.remove(removing) }
        } message: {
            Text("Copies in the library go to the Trash. Your original files don\u{2019}t change.")
        }
        .alert("Use a Different File?", isPresented: isSet($library.replacement), presenting: library.replacement) { item in
            Button("Use This File") { library.use(item.url, for: item.song, acceptingChanges: true) }
            Button("Cancel", role: .cancel) {}
        } message: { item in
            Text("\u{201C}\(item.url.lastPathComponent)\u{201D} isn\u{2019}t the same as the file that was imported. "
                + "It may be a newer version of it.")
        }
    }

    private var fileList: some View {
        ScrollViewReader { reader in
            songList.onChange(of: library.revealed) { _, revealed in
                // The list may still have to add the song, if a filter was hiding it.
                if let revealed { Task { reader.scrollTo(revealed.song) } }
            }
        }
    }

    private var songList: some View {
        List(library.visibleSongs, selection: $library.selection) { song in
            SidebarRow(song: song, isMissing: library.missing.contains(song.id),
                       isPlaying: player.state.isPlaying && library.playedSong(player.song?.url) == song.id)
        }
        .listStyle(.sidebar)
        .background { SongDragSource(library: library) }
        .contextMenu(forSelectionType: Song.ID.self) { ids in
            if let id = ids.first {
                if ids.count == 1 {
                    Button("Play") { play(id) }
                    Button("Show in Finder") { showInFinder { await library.file(id) } }
                    if let song = library.song(id), song.libraryPath != nil, !song.locations.isEmpty {
                        Button("Show Original in Finder") { showInFinder { await library.original(id) } }
                    }
                    Divider()
                }
                Button("Remove from Library…") { removing = ids }
            }
        } primaryAction: { ids in
            guard let id = ids.first, ids.count == 1 else { return }
            if let app = opener.app {
                Task { if let url = await library.file(id) { opener.open(url, in: app) } }
            } else {
                play(id)
            }
        }
        .onDeleteCommand { removing = library.selection }
    }

    @ViewBuilder private var detail: some View {
        if library.selection.count > 1 {
            VStack(spacing: 0) {
                Text("\(library.selection.count.formatted()) Files Selected").font(.headline).padding(.top, 12)
                ArchiveTab(library: library, songs: library.selectedSongs).id(library.selection)
            }
        } else if library.selection.isEmpty {
            ContentUnavailableView(library.songs.isEmpty ? "No Files Yet" : "No File Selected", systemImage: "pianokeys",
                                   description: Text(library.songs.isEmpty
                                                     ? "Import MIDI files or a folder, or drag them here."
                                                     : "Choose a file in the list."))
        } else if let shown = library.shown {
            switch shown.state {
            case .missing:
                ContentUnavailableView {
                    Label("File Not Found", systemImage: "questionmark.folder")
                } description: {
                    Text(FileLibrary.missingMessage(shown.song)
                        + " If you moved a whole folder, import it again to find all of its files.")
                } actions: {
                    Button("Locate…") { library.chooseFile(for: shown.song) }
                }
            case .failed(let message):
                ContentUnavailableView("Cannot Open File", systemImage: "exclamationmark.triangle", description: Text(message))
            case .loaded(let loaded):
                if let url = shown.url {
                    FileDetailView(library: library, song: shown.song, url: url, loaded: loaded, translator: translator, tab: $tab)
                        .id(shown.song.id)
                }
            }
        } else {
            ProgressView()
        }
    }

    private struct TranslationRequest: Equatable {
        let isOn: Bool
        let file: URL?
    }

    private func isSet<Value>(_ value: Binding<Value?>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue != nil }, set: { if !$0 { value.wrappedValue = nil } })
    }

    private func showInFinder(_ find: @escaping () async -> URL?) {
        Task { if let url = await find() { FileOpener.showInFinder(url) } }
    }

    private func play(_ id: Song.ID?) {
        guard let id else { return }
        Task {
            guard let file = await library.fileToPlay(id) else { return }
            openWindow(id: "player")
            player.play(file.url, file.analysis)
        }
    }
}
