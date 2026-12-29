import MIDIExaminerCore
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var library: FileLibrary

    var body: some View {
        NavigationSplitView {
            List(library.rows, selection: $library.selection) { row in
                SidebarRow(row: row)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 240)
        } detail: {
            if let row = library.selectedRow {
                FileDetailView(url: row.url, state: library.states[row.id])
            } else {
                ContentUnavailableView("No File Selected", systemImage: "pianokeys",
                                       description: Text("Open a MIDI file or a folder, or drag one here."))
            }
        }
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

private struct SidebarRow: View {
    let row: FileLibrary.Row

    var body: some View {
        Text(row.url.lastPathComponent)
            .fontWeight(row.isFolder ? .semibold : nil)
            .foregroundStyle(row.isFolder ? .secondary : .primary)
            .padding(.leading, CGFloat(row.depth) * 14)
            .selectionDisabled(row.isFolder)
    }
}

private struct FileDetailView: View {
    let url: URL
    let state: FileLibrary.LoadState?

    var body: some View {
        switch state {
        case nil:
            ProgressView()
        case .failed(let message):
            ContentUnavailableView("Cannot Open File", systemImage: "exclamationmark.triangle",
                                   description: Text(message))
        case .loaded(let loaded):
            Form {
                Section("File") {
                    LabeledContent("Name", value: url.lastPathComponent)
                    LabeledContent("Format", value: "Type \(loaded.file.format)")
                    LabeledContent("Length", value: Duration.seconds(loaded.duration)
                        .formatted(.time(pattern: .minuteSecond(padMinuteToLength: 1, fractionalSecondsLength: 2))))
                    LabeledContent("Timing", value: loaded.file.timing.label)
                }
                StandardSection(sounds: loaded.sounds)
                if !loaded.file.repairs.isEmpty {
                    Section("Warnings") {
                        ForEach(MIDIFile.Repair.allCases.filter(loaded.file.repairs.contains), id: \.self) { repair in
                            Label(repair.label, systemImage: "exclamationmark.triangle")
                        }
                    }
                }
                if !loaded.sounds.programs.isEmpty {
                    Section("Programs") { ProgramGrid(programs: loaded.sounds.programs) }
                }
                Section("Tracks") {
                    ForEach(Array(loaded.file.tracks.enumerated()), id: \.offset) { index, track in
                        LabeledContent("Track \(index)", value: "\(track.events.count) events")
                    }
                }
            }
            .formStyle(.grouped)
        }
    }
}

private struct StandardSection: View {
    let sounds: SoundAnalysis

    var body: some View {
        Section("MIDI Standard") {
            LabeledContent("Standard") {
                VStack(alignment: .trailing) {
                    Text(sounds.standard?.rawValue ?? "Unknown")
                    if let detail {
                        Text(detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
                    }
                }
            }
            if let requirement = sounds.requirement {
                LabeledContent("Minimum module") {
                    VStack(alignment: .trailing) {
                        Text(requirement.device)
                        if !requirement.sounds.isEmpty {
                            Text("Uses \(summary(of: requirement.sounds))")
                                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
                        }
                    }
                }
            }
            if !sounds.cm64Banks.isEmpty {
                LabeledContent("CM-64 sounds", value: sounds.cm64Banks.formatted())
            }
        }
    }

    private func summary(of names: [String]) -> String {
        names.count > 4 ? names.prefix(3).joined(separator: ", ") + " and \(names.count - 3) more" : names.formatted()
    }

    private var detail: String? {
        switch sounds.basis {
        case .sysEx: "Set by SysEx"
        case .upgradedFromGM(let reason): "Upgraded from GM: \(reason)"
        case .assumed(let reason): "Assumed: \(reason)"
        case .unknown(let reason): reason
        }
    }
}

private struct ProgramGrid: View {
    let programs: [ProgramChange]

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
            GridRow {
                if hasPorts { Text("Port") }
                Text("Channel")
                Text("Bank")
                Text("Program")
                Text("Name")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            ForEach(Array(programs.enumerated()), id: \.offset) { _, program in
                GridRow {
                    if hasPorts { Text("\(program.port)") }
                    Text("\(program.channel)")
                    Text("\(program.bank.msb):\(program.bank.lsb)")
                    Text("\(program.program)")
                    HStack(spacing: 6) {
                        Text(program.name?.text ?? "Unknown")
                            .foregroundStyle(program.name == nil ? .secondary : .primary)
                        if program.isDrums { Text("Drums").foregroundStyle(.secondary) }
                        if let note = program.note { Text(note).foregroundStyle(.secondary) }
                    }
                }
                .monospacedDigit()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var hasPorts: Bool { programs.contains { $0.port != 0 } }
}

private extension ProgramChange {
    var note: String? {
        if origin == .assumed { return "(no program change)" }
        if name?.isSubstitute == true { return "(not in this bank, basic sound shown)" }
        return origin == .bankChange ? "(bank change)" : nil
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
