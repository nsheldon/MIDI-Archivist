import AppKit
import MIDIArchivistCore

/// Changes to the details and notes of songs.
extension FileLibrary {
    /// Text that the user is typing in a field, which isn't saved yet.
    struct Draft {
        let field: DetailField
        let ids: [Song.ID]
        /// What the field had before.
        let old: String
        let text: String
    }

    var selectedSongs: [Song] { songs.filter { selection.contains($0.id) } }

    func names(_ level: LibraryBrowser.Level, in songs: [Song]) -> [String] {
        Self.unique(songs.compactMap(level.name))
    }
    var keywords: [String] { Self.unique(songs.flatMap(\.details.keywords)) }

    private static func unique(_ names: [String]) -> [String] {
        Set(names).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Saves what the user typed so far.
    func commitEdits() {
        noteEditor.flush()
        guard let draft else { return }
        self.draft = nil
        if draft.text == draft.old { return }
        edit(draft.ids, "Edit Details", following: draft.ids) {
            try await $0.set(draft.field, to: draft.text, replacing: draft.old, of: draft.ids)
        }
    }

    func finishEdits() async {
        commitEdits()
        await editTask?.value
    }

    func change(_ ids: [Song.ID], _ name: String, _ change: @escaping @Sendable (inout ArchiveDetails) -> Void) {
        edit(ids, name) { try await $0.update(ids, change) }
    }

    func useFileValue(_ field: DetailField, of ids: [Song.ID]) {
        draft = nil
        edit(ids, "Use File\u{2019}s Value") { try await $0.useFileValue(field, of: ids) }
    }

    /// Moves songs that were dropped on an item in a column. If one of them is selected, the whole selection moves.
    func move(_ dropped: [Song.ID], to choice: LibraryBrowser.Choice, in level: LibraryBrowser.Level) -> Bool {
        guard !dropped.isEmpty, let destination = browser.destination(choice, in: level) else { return false }
        commitEdits()
        let ids = selection.isDisjoint(with: dropped) ? dropped : Array(selection.union(dropped))
        change(ids, ids.count == 1 ? "Move File" : "Move Files", destination.move)
        return true
    }

    func rename(_ choice: LibraryBrowser.Choice, in level: LibraryBrowser.Level, to name: String) {
        commitEdits()
        let field: DetailField = switch level {
        case .genre: .genre
        case .subGenre: .subGenre
        case .album: .album
        }
        let ids = browser.contents(of: choice, in: level)
        edit(ids, "Rename \(level.title)", following: browser.contents) { try await $0.set(field, to: name, replacing: "", of: ids) }
    }

    struct Keyword: Identifiable {
        let name: String
        let count: Int
        var id: String { name }
    }

    /// Every keyword in the library, with the number of songs that have it.
    var keywordCounts: [Keyword] {
        let songs = Dictionary(grouping: songs.flatMap(\.details.keywords), by: \.self)
        return keywords.map { Keyword(name: $0, count: songs[$0]!.count) }
    }

    func songs(withKeywords names: Set<String>) -> [Song] { songs.filter { !names.isDisjoint(with: $0.details.keywords) } }

    /// Renames or merges keywords, or removes them from all songs if there is no new name.
    func replaceKeywords(_ names: Set<String>, with new: String?) {
        commitEdits()
        let ids = songs(withKeywords: names).map(\.id), old = Array(names)
        let action = new == nil ? "Delete" : names.count == 1 ? "Rename" : "Merge"
        edit(ids, "\(action) \(names.count == 1 ? "Keyword" : "Keywords")") { try await $0.update(ids) { $0.replaceKeywords(old, with: new) } }
    }

    func showSongs(withKeyword name: String) {
        place = LibraryBrowser.Place()
        filter = FileFilter()
        filter.details = [DetailRule(.detail(.keywords), .equals, name)]
    }

    /// Runs one change after the other. The columns go along with the songs in `followed`.
    private func edit(_ ids: [Song.ID], _ name: String, following followed: [Song.ID] = [], isUndo: Bool = false,
                      _ change: @escaping @Sendable (Archive) async throws -> [ArchiveProblem]) {
        enqueueEdit { [self] archive in
            let old = details(of: ids)
            do {
                if let problem = try await change(archive).first {
                    notice = Notice(title: "Can\u{2019}t Move File", message: "\(problem.fileName): \(problem.message)")
                }
            } catch {
                notice = Notice(title: "Can\u{2019}t Save Changes", message: error.localizedDescription)
            }
            await reload(following: followed)
            guard !isUndo, archive === self.archive else { return }
            let new = details(of: ids), changed = old.filter { new[$0.key] != $0.value }
            if !changed.isEmpty { registerUndo(changed, name, followed) }
        }
    }

    private func details(of ids: some Sequence<Song.ID>) -> [Song.ID: ArchiveDetails] {
        let ids = Set(ids)
        return Dictionary(uniqueKeysWithValues: songs.lazy.filter { ids.contains($0.id) }.map { ($0.id, $0.details) })
    }

    private func registerUndo(_ details: [Song.ID: ArchiveDetails], _ name: String, _ followed: [Song.ID]) {
        registerUndo(name) { library in
            // Redo must be registered right away, before the change is made.
            library.registerUndo(library.details(of: details.keys), name, followed)
            library.edit(Array(details.keys), name, following: followed, isUndo: true) { try await $0.restore(details) }
        }
    }

    /// Says that two songs aren't related, or takes that back.
    func setDismissed(_ isDismissed: Bool, _ a: Song.ID, _ b: Song.ID) {
        commitEdits()
        enqueueEdit { [self] archive in
            do {
                try await archive.setDismissed(isDismissed, a, b)
            } catch {
                notice = Notice(title: "Can\u{2019}t Save Changes", message: error.localizedDescription)
            }
            await reload()
        }
        registerUndo("Change Match") { $0.setDismissed(!isDismissed, a, b) }
    }

    private func registerUndo(_ name: String, _ action: @escaping @MainActor @Sendable (FileLibrary) -> Void) {
        guard let undoManager else { return }
        // Edits finish after the event that started them, and the undo manager would join them with the next one.
        let isAlone = undoManager.groupingLevel == 0
        if isAlone {
            undoManager.groupsByEvent = false
            undoManager.beginUndoGrouping()
        }
        defer {
            if isAlone {
                undoManager.endUndoGrouping()
                undoManager.groupsByEvent = true
            }
        }
        undoManager.registerUndo(withTarget: self) { library in
            MainActor.assumeIsolated {
                library.commitEdits()
                action(library)
            }
        }
        undoManager.setActionName(name)
    }

    func saveNotes(_ rtf: Data?, _ plain: String, of id: Song.ID) {
        enqueueEdit { [self] archive in
            do {
                try await archive.setNotes(rtf: rtf, plain: plain, of: id)
                if let song = try await archive.song(id), archive === self.archive { replace(song) }
            } catch {
                notice = Notice(title: "Can\u{2019}t Save Notes", message: error.localizedDescription)
            }
        }
    }

    func notes(of id: Song.ID) async -> NSAttributedString {
        await editTask?.value
        guard let archive else { return NSAttributedString() }
        if let rtf = try? await archive.formattedNotes(of: id), let text = NSAttributedString(rtf: rtf, documentAttributes: nil) {
            return text
        }
        return NSAttributedString(string: song(id)?.notes ?? "", attributes: NoteEditor.defaultAttributes)
    }
}

extension LibraryBrowser.Level {
    var title: String {
        switch self {
        case .genre: "Genre"
        case .subGenre: "Sub-Genre"
        case .album: "Album"
        }
    }
}
