import Foundation
import MIDIExaminerCore
import Observation

/// The files shown in the sidebar.
@MainActor @Observable
final class FileLibrary {
    struct Entry: Identifiable {
        enum State {
            case loading
            case loaded(MIDIFile, duration: Double)
            case failed(String)
        }

        let url: URL
        var state: State = .loading
        var id: URL { url }
    }

    private(set) var entries: [Entry] = []
    var selection: URL?
    var isImporterPresented = false

    var selectedEntry: Entry? {
        entries.first { $0.id == selection }
    }

    func open(_ urls: [URL]) {
        for url in urls.map(\.standardizedFileURL) {
            if !entries.contains(where: { $0.id == url }) {
                entries.append(Entry(url: url))
                Task { await load(url) }
            }
            selection = url
        }
    }

    private func load(_ url: URL) async {
        let state = await Task.detached { Self.read(url) }.value
        if let index = entries.firstIndex(where: { $0.id == url }) {
            entries[index].state = state
        }
    }

    private nonisolated static func read(_ url: URL) -> Entry.State {
        // Needed in the sandbox for files chosen in the open panel.
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let file = try MIDIFile(contentsOf: url)
            return .loaded(file, duration: file.duration)
        } catch {
            return .failed(error.localizedDescription)
        }
    }
}
