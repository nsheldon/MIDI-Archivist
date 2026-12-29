import SwiftUI

@main
struct MIDIFileExaminerApp: App {
    @State private var library = FileLibrary()

    var body: some Scene {
        Window("MIDI File Examiner", id: "main") {
            ContentView(library: library)
                .frame(minWidth: 700, minHeight: 450)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…") { library.isImporterPresented = true }
                    .keyboardShortcut("o")
            }
        }
    }
}
