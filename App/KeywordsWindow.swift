import AppKit
import MIDIArchivistCore
import SwiftUI

/// Uses the main window's undo manager, because SwiftUI gives each window its own. With two of them, an older edit in one
/// window could be undone after a newer one in the other, and bring back details from before both.
@MainActor
final class KeywordsWindow: NSObject, NSWindowDelegate {
    private let library: FileLibrary
    private let showMainWindow: () -> Void
    private var window: NSWindow?

    init(library: FileLibrary, showMainWindow: @escaping () -> Void) {
        (self.library, self.showMainWindow) = (library, showMainWindow)
    }

    func show() {
        if window == nil {
            let window = NSWindow(contentViewController: NSHostingController(
                rootView: KeywordsView(library: library) { [showMainWindow, library] in
                    library.showSongs(withKeyword: $0)
                    showMainWindow()
                }))
            window.title = "Keywords"
            window.isReleasedWhenClosed = false
            // The Window menu has a command for it.
            window.isExcludedFromWindowsMenu = true
            window.delegate = self
            window.setContentSize(NSSize(width: 380, height: 460))
            window.center()
            window.setFrameAutosaveName("Keywords")
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
    }

    func windowWillReturnUndoManager(_ window: NSWindow) -> UndoManager? { library.undoManager }
}

/// Lists the library's keywords, to rename, merge or delete them.
struct KeywordsView: View {
    let library: FileLibrary
    let showSongs: (String) -> Void
    @State private var selection: Set<String> = []
    @State private var order = [KeyPathComparator(\FileLibrary.Keyword.name, comparator: .localizedStandard)]
    @State private var renaming: KeywordSheet.Item?
    @State private var deleting: Set<String> = []

    var body: some View {
        let keywords = library.keywordCounts
        VStack(spacing: 0) {
            Table(keywords.sorted(using: order), selection: $selection, sortOrder: $order) {
                TableColumn("Keyword", value: \.name)
                TableColumn("Files", value: \.count) { Text($0.count.formatted()).monospacedDigit() }
                    .width(70)
            }
            .contextMenu(forSelectionType: String.self) { names in
                if !names.isEmpty { actions(names) }
            } primaryAction: { names in
                if let name = names.first, names.count == 1 { showSongs(name) }
            }
            .onDeleteCommand { deleting = selection }
            .overlay {
                if keywords.isEmpty {
                    ContentUnavailableView("No Keywords", systemImage: "tag",
                                           description: Text("Add keywords to files in the Archive tab."))
                }
            }
            Divider()
            HStack { actions(selection).disabled(selection.isEmpty) }
                .padding(10)
        }
        .frame(minWidth: 340, minHeight: 240)
        .onChange(of: keywords.map(\.name)) { _, names in selection.formIntersection(names) }
        .sheet(item: $renaming) { item in
            KeywordSheet(library: library, item: item) { selection = [$0] }
        }
        .confirmationDialog(deleting.count == 1 ? "Delete the keyword \u{201C}\(deleting.first!)\u{201D}?"
                            : "Delete \(deleting.count.formatted()) keywords?",
                            isPresented: Binding(get: { !deleting.isEmpty }, set: { if !$0 { deleting = [] } })) {
            Button("Delete", role: .destructive) { library.replaceKeywords(deleting, with: nil) }
        } message: {
            let count = library.songs(withKeywords: deleting).count
            Text("This removes \(deleting.count == 1 ? "it" : "them") from \(count.formatted()) \(count == 1 ? "file" : "files"). "
                + "No files are removed from the library.")
        }
    }

    @ViewBuilder private func actions(_ names: Set<String>) -> some View {
        Button("Show Files") { if let name = names.first { showSongs(name) } }
            .disabled(names.count != 1)
            .help("Show only the files with this keyword")
        Button(names.count > 1 ? "Merge\u{2026}" : "Rename\u{2026}") { renaming = .init(names: names) }
        Button("Delete\u{2026}") { deleting = names }
    }
}

/// Gives one keyword a new name, or puts one in the place of several.
struct KeywordSheet: View {
    struct Item: Identifiable {
        let names: Set<String>
        var id: Set<String> { names }
    }

    let library: FileLibrary
    let item: Item
    /// Gets the new name.
    let finish: (String) -> Void
    @State private var name = ""
    @Environment(\.dismiss) private var dismiss

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    /// A keyword that isn't one of the chosen ones, but has the new name.
    private var merged: String? {
        library.keywords.first { !item.names.contains($0) && $0.caseInsensitiveCompare(trimmed) == .orderedSame }
    }
    private var hasSeparator: Bool { trimmed.contains { $0 == "," || $0 == ";" } }
    private var canFinish: Bool { !trimmed.isEmpty && !hasSeparator && item.names != [trimmed] }

    var body: some View {
        let count = library.songs(withKeywords: item.names).count
        let files = "\(count.formatted()) \(count == 1 ? "file" : "files")"
        VStack(alignment: .leading, spacing: 12) {
            Text(item.names.count == 1 ? "Rename Keyword \u{201C}\(item.names.first!)\u{201D}"
                 : "Merge \(item.names.count.formatted()) Keywords").font(.headline)
            TextField("Name", text: $name).onSubmit(rename)
            Text(hasSeparator ? "A keyword can\u{2019}t have a comma or a semicolon in it."
                 : merged.map { "\u{201C}\($0)\u{201D} already exists. \(files) will have it instead." } ?? "This changes \(files).")
                .font(.callout)
                .foregroundStyle(hasSeparator || merged != nil ? .primary : .secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button(merged == nil && item.names.count == 1 ? "Rename" : "Merge", action: rename)
                    .keyboardShortcut(.defaultAction)
                    .disabled(!canFinish)
            }
        }
        .padding(20)
        .frame(width: 360)
        .onAppear {
            // Start with the one that most files have.
            name = library.keywordCounts.filter { item.names.contains($0.name) }.max { $0.count < $1.count }?.name ?? ""
        }
    }

    private func rename() {
        guard canFinish else { return }
        let name = merged ?? trimmed
        library.replaceKeywords(item.names, with: name)
        finish(name)
        dismiss()
    }
}
