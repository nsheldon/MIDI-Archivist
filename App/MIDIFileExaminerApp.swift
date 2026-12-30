import SwiftUI

@main
struct MIDIFileExaminerApp: App {
    @State private var library = FileLibrary()

    var body: some Scene {
        Window("MIDI File Examiner", id: "main") {
            ContentView(library: library)
                .frame(minWidth: 860, minHeight: 500)
        }
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…") { library.isImporterPresented = true }
                    .keyboardShortcut("o")
            }
        }
    }
}
