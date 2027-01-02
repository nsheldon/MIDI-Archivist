import SwiftUI

/// Gets the files that the Finder opens. SwiftUI's `onOpenURL` leaves some out if there are several.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let library = FileLibrary()
    /// Set by the main window, which may be closed when files arrive.
    var showMainWindow: (() -> Void)?
    private(set) lazy var keywords = KeywordsWindow(library: library) { [weak self] in self?.showMainWindow?() }

    func application(_ application: NSApplication, open urls: [URL]) {
        library.receive(urls)
        showMainWindow?()
    }

    /// Waits until the last edits are saved.
    func applicationShouldTerminate(_ application: NSApplication) -> NSApplication.TerminateReply {
        library.commitEdits()
        guard library.editTask != nil else { return .terminateNow }
        Task {
            await library.finishEdits()
            application.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }
}

@main
struct MIDIArchivistApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @State private var player = Player()
    @State private var opener = FileOpener()
    @State private var translator = Translator()

    private var library: FileLibrary { delegate.library }

    var body: some Scene {
        Window("MIDI Archivist", id: "main") {
            ContentView(library: library, player: player, opener: opener, translator: translator)
                .frame(minWidth: 860, minHeight: 500)
                .background(MainWindowOpener(delegate: delegate))
        }
        .defaultSize(width: 1100, height: 720)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Library…") { library.chooseNew() }.disabled(library.isImporting)
                Button("Open Library…") { library.chooseExisting() }.disabled(library.isImporting)
                Divider()
                Button("Import…") { library.chooseFiles() }
                    .keyboardShortcut("i", modifiers: [.command, .shift])
                    .disabled(!library.isOpen)
            }
            CommandGroup(before: .windowList) {
                Button("Keywords") { delegate.keywords.show() }
                    .keyboardShortcut("k", modifiers: [.command, .option])
                    .disabled(!library.isOpen)
            }
            PlaybackCommands(library: library, player: player)
        }

        Window("Player", id: "player") {
            PlayerView(player: player, translator: translator)
        }
        .defaultSize(width: 580, height: 620)
        .defaultPosition(.topTrailing)
        .windowResizability(.contentMinSize)

        Settings { SettingsView(library: library, devices: player.devices, opener: opener) }
    }
}

private struct MainWindowOpener: View {
    let delegate: AppDelegate
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Color.clear.onAppear { delegate.showMainWindow = { openWindow(id: "main") } }
    }
}

private struct PlaybackCommands: Commands {
    let library: FileLibrary
    let player: Player
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        CommandMenu("Playback") {
            Button("Play Selected File") {
                guard library.selectedFile != nil, let id = library.selection.first else { return }
                Task {
                    guard let file = await library.fileToPlay(id) else { return }
                    openWindow(id: "player")
                    player.play(file.url, file.analysis)
                }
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
