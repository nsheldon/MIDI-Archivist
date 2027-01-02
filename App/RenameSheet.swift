import MIDIArchivistCore
import SwiftUI

/// Renames a genre, sub-genre or album, or merges it with another one.
struct RenameSheet: View {
    struct Item: Identifiable {
        let level: LibraryBrowser.Level
        let choice: LibraryBrowser.Choice
        let name: String
        var id: LibraryBrowser.Choice { choice }
    }

    let library: FileLibrary
    let item: Item
    @State private var name = ""
    @Environment(\.dismiss) private var dismiss

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var merged: String? { library.browser.merges(item.choice, in: item.level, into: name) }

    var body: some View {
        let count = library.browser.contents(of: item.choice, in: item.level).count
        let files = "\(count.formatted()) \(count == 1 ? "file" : "files")"
        VStack(alignment: .leading, spacing: 12) {
            Text("Rename \(item.level.title) \u{201C}\(item.name)\u{201D}").font(.headline)
            TextField("Name", text: $name).onSubmit(rename)
            Text(merged.map { "\u{201C}\($0)\u{201D} already exists. \(count == 1 ? "1 file joins" : "\(files) join") it." }
                 ?? "This changes \(files). Library folders are renamed too, but your original files don\u{2019}t change.")
                .font(.callout)
                .foregroundStyle(merged == nil ? .secondary : .primary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button(merged == nil ? "Rename" : "Merge", action: rename)
                    .keyboardShortcut(.defaultAction)
                    .disabled(trimmed.isEmpty || trimmed == item.name)
            }
        }
        .padding(20)
        .frame(width: 380)
        .onAppear { name = item.name }
    }

    private func rename() {
        if trimmed.isEmpty || trimmed == item.name { return }
        library.rename(item.choice, in: item.level, to: trimmed)
        dismiss()
    }
}
