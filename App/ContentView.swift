import MIDIExaminerCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var library: FileLibrary

    var body: some View {
        NavigationSplitView {
            List(library.entries, selection: $library.selection) { entry in
                Text(entry.url.lastPathComponent)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 240)
        } detail: {
            if let entry = library.selectedEntry {
                FileDetailView(entry: entry)
            } else {
                ContentUnavailableView("No File Selected", systemImage: "pianokeys",
                                       description: Text("Open a MIDI file or drag one here."))
            }
        }
        .toolbar {
            Button("Open…", systemImage: "folder") { library.isImporterPresented = true }
        }
        .fileImporter(isPresented: $library.isImporterPresented, allowedContentTypes: [.midi],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { library.open(urls) }
        }
        .dropDestination(for: URL.self) { urls, _ in
            let midiFiles = urls.filter { ["mid", "midi"].contains($0.pathExtension.lowercased()) }
            library.open(midiFiles)
            return !midiFiles.isEmpty
        }
        .onOpenURL { library.open([$0]) }
    }
}

private struct FileDetailView: View {
    let entry: FileLibrary.Entry

    var body: some View {
        switch entry.state {
        case .loading:
            ProgressView()
        case .failed(let message):
            ContentUnavailableView("Cannot Open File", systemImage: "exclamationmark.triangle",
                                   description: Text(message))
        case .loaded(let file, let duration):
            Form {
                Section("File") {
                    LabeledContent("Name", value: entry.url.lastPathComponent)
                    LabeledContent("Format", value: "Type \(file.format)")
                    LabeledContent("Length", value: Duration.seconds(duration)
                        .formatted(.time(pattern: .minuteSecond(padMinuteToLength: 1, fractionalSecondsLength: 2))))
                    LabeledContent("Timing", value: file.timing.label)
                }
                if !file.repairs.isEmpty {
                    Section("Warnings") {
                        ForEach(MIDIFile.Repair.allCases.filter(file.repairs.contains), id: \.self) { repair in
                            Label(repair.label, systemImage: "exclamationmark.triangle")
                        }
                    }
                }
                Section("Tracks") {
                    ForEach(Array(file.tracks.enumerated()), id: \.offset) { index, track in
                        LabeledContent("Track \(index)", value: "\(track.events.count) events")
                    }
                }
            }
            .formStyle(.grouped)
        }
    }
}

private extension MIDIFile.Timing {
    var label: String {
        switch self {
        case .ticksPerQuarter(let ticks): "\(ticks) ticks per quarter note"
        case .smpte(let fps, let ticks): "SMPTE, \(fps) fps, \(ticks) ticks per frame"
        }
    }
}

private extension MIDIFile.Repair {
    var label: String {
        switch self {
        case .clampedDataBytes: "Out-of-range data bytes were clipped to the valid range."
        case .defaultedSMPTEFrameRate: "An unrecognized SMPTE frame rate was read as 24 fps."
        case .trimmedTrackChunks: "Malformed track data was trimmed or dropped."
        case .replacedKeySignature: "An invalid key signature was replaced."
        }
    }
}
