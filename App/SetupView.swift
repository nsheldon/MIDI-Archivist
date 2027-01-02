import SwiftUI

/// Shown when no library is open: at the first launch, or if the last one can't be found.
struct SetupView: View {
    let library: FileLibrary
    let problem: String?

    var body: some View {
        VStack(spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96)
            Text(problem == nil ? "Welcome to MIDI Archivist" : "No Library Open").font(.title.bold())
            Text(problem ?? "MIDI Archivist keeps your MIDI files in a library. Choose where to keep it, such as your Music folder.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth: 420)
            HStack {
                Button("Open Library\u{2026}") { library.chooseExisting() }
                Button("New Library\u{2026}") { library.chooseNew() }.keyboardShortcut(.defaultAction)
            }
            .controlSize(.large)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
