import MIDIExaminerCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var library: FileLibrary
    /// Kept here so that the same tab stays open while moving from file to file.
    @State private var tab = DetailTab.overview

    var body: some View {
        NavigationSplitView {
            List(library.visibleRows, selection: $library.selection) { row in
                SidebarRow(row: row, state: library.states[row.id])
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
                    FileDetailView(url: row.url, loaded: loaded, tab: $tab)
                        .id(row.id)
                }
            } else {
                ContentUnavailableView("No File Selected", systemImage: "pianokeys",
                                       description: Text(library.rows.isEmpty
                                                         ? "Open a MIDI file or a folder, or drag one here."
                                                         : "Choose a file in the list."))
            }
        }
        .navigationTitle(library.selectedRow?.url.lastPathComponent ?? "MIDI File Examiner")
        .toolbar {
            Button("Open…", systemImage: "folder") { library.isImporterPresented = true }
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
    }
}
