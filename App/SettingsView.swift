import MIDIArchivistCore
import SwiftUI
import UniformTypeIdentifiers

enum SettingsTab: String {
    case general, midi

    /// Where the chosen tab is saved, so that other windows can open Settings at a certain tab.
    static let key = "SettingsTab"
}

struct SettingsView: View {
    let library: FileLibrary
    let devices: MIDIDevices
    let opener: FileOpener
    @AppStorage(SettingsTab.key) private var tab = SettingsTab.general

    var body: some View {
        TabView(selection: $tab) {
            GeneralSettings(library: library, opener: opener)
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(SettingsTab.general)
            MIDISettings(devices: devices)
                .tabItem { Label("MIDI", systemImage: "pianokeys") }
                .tag(SettingsTab.midi)
        }
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct GeneralSettings: View {
    let library: FileLibrary
    @AppStorage(FileLibrary.copiesFilesKey) private var copiesFiles = true
    let opener: FileOpener
    @State private var isChoosingApp = false

    private enum Choice: Hashable { case builtIn, app(ExternalApp.ID), other }

    var body: some View {
        Form {
            Section {
                LabeledContent("Library") {
                    if let url = library.url {
                        Text(library.name).help(url.path(percentEncoded: false))
                        Button("Show in Finder") { FileOpener.showInFinder(url) }
                    } else {
                        Text("None")
                    }
                }
                Toggle("Copy files into the library", isOn: $copiesFiles)
            } footer: {
                SettingsNote(copiesFiles ? "Imported files are copied, and your own files don\u{2019}t change."
                             : "Imported files stay where they are, and the library points to them. They can\u{2019}t be played if you "
                                + "move or delete them. Files that were copied before stay in the library.")
            }
            Section {
                Picker("Double-clicking a file", selection: selection) {
                    Text("Plays it in MIDI Archivist").tag(Choice.builtIn)
                    Divider()
                    ForEach(apps) { app in
                        let location = opener.location(of: app)
                        Label {
                            Text(location == nil ? "\(app.name) (not found)" : "Opens it in \(app.name)")
                        } icon: {
                            if let location { Image(nsImage: Self.icon(location)) }
                        }
                        .tag(Choice.app(app.id))
                    }
                    Divider()
                    Text("Other App\u{2026}").tag(Choice.other)
                }
            } footer: {
                if let app = opener.app, !opener.isSuggested(app), opener.location(of: app) != nil {
                    SettingsNote("\(app.name) doesn\u{2019}t say that it opens MIDI files, so macOS may not let "
                        + "MIDI Archivist send files to it.")
                } else {
                    SettingsNote("The list has the apps that say they open MIDI files. Choose Other App to use another one.")
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { opener.refreshSuggestions() }
        .fileImporter(isPresented: $isChoosingApp, allowedContentTypes: [.applicationBundle]) { result in
            if case .success(let url) = result {
                let isScoped = url.startAccessingSecurityScopedResource()
                opener.choose(url)
                if isScoped { url.stopAccessingSecurityScopedResource() }
            }
        }
        .fileDialogDefaultDirectory(URL(filePath: "/Applications"))
        .fileDialogMessage("Choose the app that opens a file when you double-click it.")
        .fileDialogConfirmationLabel("Choose")
    }

    /// The suggestions, and the chosen app if it isn't one of them.
    private var apps: [ExternalApp] {
        guard let app = opener.app else { return opener.suggestions }
        guard opener.isSuggested(app) else { return opener.suggestions + [app] }
        return opener.suggestions.map { app.isSame(as: $0) ? app : $0 }
    }

    private var selection: Binding<Choice> {
        Binding {
            opener.app.map { .app($0.id) } ?? .builtIn
        } set: { choice in
            switch choice {
            case .builtIn: opener.app = nil
            case .app(let id): opener.app = apps.first { $0.id == id }
            case .other: isChoosingApp = true
            }
        }
    }

    private static func icon(_ app: URL) -> NSImage {
        let icon = NSWorkspace.shared.icon(forFile: app.path(percentEncoded: false))
        icon.size = NSSize(width: 16, height: 16)
        return icon
    }
}

struct MIDISettings: View {
    @Bindable var devices: MIDIDevices

    var body: some View {
        Form {
            Section {
                picker("MIDI output", $devices.main, none: "None")
            } footer: {
                SettingsNote("The synth or sound module that plays your files.")
            }
            Section {
                picker("Second port", $devices.second, none: "Same as MIDI output")
            } footer: {
                SettingsNote("Some files use two MIDI ports to play more than 16 channels. "
                    + "Choose another output here if your synth has a second port.")
            }
        }
        .formStyle(.grouped)
    }

    private func picker(_ title: String, _ choice: Binding<MIDIDevices.Choice?>, none: String) -> some View {
        // Show the saved choice even if it isn't connected or has a new ID.
        let device = devices.device(for: choice.wrappedValue)
        let selection = Binding(get: { device.map { MIDIDevices.Choice(id: $0.id, name: $0.name) } ?? choice.wrappedValue },
                                set: { choice.wrappedValue = $0 })
        return Picker(title, selection: selection) {
            Text(none).tag(MIDIDevices.Choice?.none)
            Divider()
            ForEach(devices.connected) { Text($0.name).tag(Optional(MIDIDevices.Choice(id: $0.id, name: $0.name))) }
            if device == nil, let missing = choice.wrappedValue {
                Text("\(missing.name) (not connected)").tag(Optional(missing))
            }
        }
    }
}

private struct SettingsNote: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.callout).foregroundStyle(.secondary)
            .multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
    }
}
