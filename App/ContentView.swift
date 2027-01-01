import MIDIArchivistCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var library: FileLibrary
    let player: Player
    @Bindable var opener: FileOpener
    @Bindable var translator: Translator
    @Environment(\.openWindow) private var openWindow
    /// Kept here so that the same tab stays open while moving from file to file.
    @State private var tab = DetailTab.overview

    var body: some View {
        NavigationSplitView {
            List(library.visibleRows, selection: $library.selection) { row in
                SidebarRow(row: row, state: library.states[row.id], isPlaying: player.state.isPlaying && player.song?.url == row.url)
            }
            .contextMenu(forSelectionType: FileLibrary.Row.ID.self) { ids in
                if let row = ids.first.flatMap(library.row) {
                    if !row.isFolder {
                        Button("Play") { play(row.id) }.disabled(library.file(row.id) == nil)
                    }
                    Button("Show in Finder") { FileOpener.showInFinder(row.url) }
                }
            } primaryAction: { ids in
                if let app = opener.app, let row = ids.first.flatMap(library.row), !row.isFolder {
                    opener.open(row.url, in: app)
                } else {
                    play(ids.first)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) { FilterPanel(filter: $library.filter) }
            .safeAreaInset(edge: .bottom, spacing: 0) { SidebarFooter(library: library) }
            .navigationSplitViewColumnWidth(min: 270, ideal: 290)
        } detail: {
            if let row = library.selectedRow {
                switch library.states[row.id] {
                case nil:
                    ProgressView()
                case .failed(let message):
                    ContentUnavailableView("Cannot Open File", systemImage: "exclamationmark.triangle",
                                           description: Text(message))
                case .loaded(let loaded):
                    FileDetailView(url: row.url, loaded: loaded, translator: translator, tab: $tab)
                        .id(row.id)
                }
            } else {
                ContentUnavailableView("No File Selected", systemImage: "pianokeys",
                                       description: Text(library.rows.isEmpty
                                                         ? "Open a MIDI file or a folder, or drag one here."
                                                         : "Choose a file in the list."))
            }
        }
        .navigationTitle(library.selectedRow?.url.lastPathComponent ?? "MIDI Archivist")
        .toolbar {
            Button("Play", systemImage: "play.fill") { play(library.selectedRow?.id) }
                .disabled(library.selectedFile == nil)
                .help("Play this file on a MIDI device")
            Button("Open…", systemImage: "folder") { library.isImporterPresented = true }
            if Translator.isAvailable {
                Toggle("Translate", systemImage: "character.bubble", isOn: $translator.isOn)
                    .help("Show titles and other text in your language")
            }
        }
        .translates(with: translator)
        .task(id: TranslationRequest(isOn: translator.isOn, file: library.selectedFile?.url)) {
            if let file = library.selectedFile { await translator.translate(file.analysis) }
        }
        .fileImporter(isPresented: $library.isImporterPresented, allowedContentTypes: [.midi, .folder],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { library.open(urls) }
        }
        .dropDestination(for: URL.self) { urls, _ in
            let accepted = urls.filter(FileLibrary.canOpen)
            library.open(accepted)
            return !accepted.isEmpty
        }
        .onOpenURL { library.open([$0]) }
        .alert("Folder Scan", isPresented: Binding(get: { library.notice != nil },
                                                   set: { if !$0 { library.notice = nil } })) {
            Button("OK") {}
        } message: {
            Text(library.notice ?? "")
        }
        .alert("Can\u{2019}t Open File", isPresented: Binding(get: { opener.problem != nil },
                                                         set: { if !$0 { opener.problem = nil } })) {
            if let file = opener.problem?.file {
                Button("Show in Finder") { FileOpener.showInFinder(file) }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(opener.problem?.message ?? "")
        }
    }

    private struct TranslationRequest: Equatable {
        let isOn: Bool
        let file: URL?
    }

    private func play(_ id: FileLibrary.Row.ID?) {
        guard let id, let file = library.file(id) else { return }
        openWindow(id: "player")
        player.play(file.url, file.analysis)
    }
}
