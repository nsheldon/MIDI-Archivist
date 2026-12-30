import SwiftUI

@main
struct MIDIFileExaminerApp: App {
    @State private var library = FileLibrary()
    @State private var player = Player()
    @State private var translator = Translator()

    var body: some Scene {
        Window("MIDI File Examiner", id: "main") {
            ContentView(library: library, player: player)
                .frame(minWidth: 860, minHeight: 500)
                .environment(translator)
        }
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open…") { library.isImporterPresented = true }
                    .keyboardShortcut("o")
            }
            PlaybackCommands(library: library, player: player)
        }

        Window("Player", id: "player") {
            PlayerView(player: player)
                .environment(translator)
        }
        .defaultSize(width: 580, height: 620)
        .defaultPosition(.topTrailing)
        .windowResizability(.contentMinSize)

        Settings { SettingsView(devices: player.devices) }
    }
}

private struct PlaybackCommands: Commands {
    let library: FileLibrary
    let player: Player
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandMenu("Playback") {
            Button("Play Selected File") {
                guard let file = library.selectedFile else { return }
                openWindow(id: "player")
                player.play(file.url, file.analysis)
            }
            .keyboardShortcut(.return)
            .disabled(library.selectedFile == nil)
            Divider()
            Button(player.state.isPlaying ? "Pause" : "Resume") { player.playOrPause() }
                .keyboardShortcut("p", modifiers: [.command, .option])
                .disabled(player.song == nil || player.outputName == nil)
            Button("Stop") { player.stop() }
                .keyboardShortcut(".")
                .disabled(player.song == nil)
        }
    }
}
