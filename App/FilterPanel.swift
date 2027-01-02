import MIDIArchivistCore
import SwiftUI

/// The filter controls above the file list.
struct FilterPanel: View {
    @Binding var filter: FileFilter
    @State private var isAdvancedPresented = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(FileFilter.Standard.allCases, id: \.self) { standard in
                    Toggle(standard.rawValue, isOn: $filter.standards.contains(standard))
                        .help("Show \(standard.rawValue) files. Choose several to show them all.")
                }
            }
            HStack(spacing: 4) {
                PresenceButton(presence: $filter.assumedStandard, symbol: "questionmark", name: "files with an assumed standard")
                PresenceButton(presence: $filter.warnings, symbol: "exclamationmark.triangle", name: "files with warnings")
                PresenceButton(presence: $filter.karaoke, symbol: "music.mic", name: "karaoke files")
                PresenceButton(presence: $filter.needsReview, symbol: "flag", name: "files that need review")
                Spacer()
                Button("Reset") { filter = FileFilter() }
                    .disabled(!filter.isActive)
                    .help("Clear all filters")
                Button { isAdvancedPresented = true } label: {
                    Text(filter.hasAdvancedRules ? "Advanced \u{25CF}" : "Advanced\u{2026}").fixedSize()
                }
                .help(filter.hasAdvancedRules ? "Advanced filters are on" : "Filter by details, length, notes, tempo and more")
            }
            SearchField(text: $filter.text, prompt: "Search names, lyrics, details and notes")
        }
        .toggleStyle(.button)
        .controlSize(.small)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.bar)
        .sheet(isPresented: $isAdvancedPresented) { AdvancedFilterView(filter: $filter) }
    }
}

/// Each click moves to the next state: off, show only these files, hide these files.
private struct PresenceButton: View {
    @Binding var presence: FileFilter.Presence
    let symbol: String
    let name: String

    var body: some View {
        // A toggle draws the "on" look, and its action is replaced with the three-way cycle.
        Toggle(isOn: Binding(get: { presence != .any }, set: { _ in advance() })) {
            Image(systemName: symbol)
                .frame(width: 14, height: 14)
                .overlay {
                    if presence == .excluded {
                        Capsule().frame(width: 20, height: 1.5).rotationEffect(.degrees(45))
                    }
                }
        }
        .tint(presence == .excluded ? .red : nil)
        .help("\(state). Click to change.")
        .accessibilityLabel("Filter \(name)")
        .accessibilityValue(state)
    }

    private var state: String {
        switch presence {
        case .any: "Not filtering \(name)"
        case .required: "Showing only \(name)"
        case .excluded: "Hiding \(name)"
        }
    }

    private func advance() {
        presence = switch presence {
        case .any: .required
        case .required: .excluded
        case .excluded: .any
        }
    }
}

/// The file count below the file list, and the progress of an import.
struct SidebarFooter: View {
    let library: FileLibrary

    var body: some View {
        HStack {
            if let progress = library.progress {
                ProgressView(value: Double(progress.done), total: Double(max(progress.total, 1))).frame(width: 60)
                Text("Importing \(progress.total.formatted())\u{2026}")
                Spacer()
                Button("Stop") { library.stopImport() }
                    .controlSize(.small)
                    .help("Stop the import. Files that are already in the library stay there.")
            } else {
                Text(count)
                Spacer()
            }
        }
        .font(.caption).foregroundStyle(.secondary).monospacedDigit()
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(.bar)
    }

    private var count: String {
        let total = library.songs.count, visible = library.visibleSongs.count
        let files = "\(total.formatted()) \(total == 1 ? "file" : "files")"
        return visible == total ? files : "\(visible.formatted()) of \(files)"
    }
}

extension Binding {
    /// Whether the set contains a value.
    func contains<Element: Sendable>(_ element: Element) -> Binding<Bool> where Value == Set<Element> {
        Binding<Bool>(get: { wrappedValue.contains(element) },
                      set: { if $0 { wrappedValue.insert(element) } else { wrappedValue.remove(element) } })
    }
}
