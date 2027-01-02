import AppKit
import MIDIArchivistCore
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static let midiArchiveSong = UTType(exportedAs: "com.nathansheldon.midi-archivist.song")
}

/// Songs that are dragged from the list onto a column, or onto another app.
@MainActor enum SongDrag {
    fileprivate static var songs: [Song.ID] = []

    /// The songs of the last drag. Empty if it came from another app.
    static var current: [Song.ID] {
        NSPasteboard(name: .drag).types?.contains(Item.marker) == true ? songs : []
    }

    /// Other apps get the file. The marker only tells this app where the drag comes from.
    fileprivate final class Item: NSObject, NSPasteboardWriting {
        static let marker = NSPasteboard.PasteboardType(UTType.midiArchiveSong.identifier)
        let file: NSURL?

        init(_ file: URL?) { self.file = file as NSURL? }

        func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
            (file?.writableTypes(for: pasteboard) ?? []) + [Self.marker]
        }

        func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
            type == Self.marker ? Data() : file?.pasteboardPropertyList(forType: type)
        }
    }
}

/// Starts drags from the list of songs behind which it lies. SwiftUI's own way to drag files copies each of them
/// several times, never deletes the copies, and fails with a few hundred songs.
struct SongDragSource: NSViewRepresentable {
    let library: FileLibrary

    func makeNSView(context: Context) -> SourceView { SourceView(library: library) }
    func updateNSView(_ view: SourceView, context: Context) { view.library = library }

    final class SourceView: NSView, NSDraggingSource {
        var library: FileLibrary
        private var monitor: Any?
        private var hasFiles = false

        init(library: FileLibrary) {
            self.library = library
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            super.viewWillMove(toWindow: newWindow)
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = newWindow == nil ? nil : NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
                MainActor.assumeIsolated { self?.startsDrag(event) ?? false } ? nil : event
            }
        }

        /// Waits until the mouse moves or its button is released. A plain click goes on to the list.
        private func startsDrag(_ down: NSEvent) -> Bool {
            guard let window, down.window === window, down.clickCount == 1,
                  down.modifierFlags.isDisjoint(with: [.command, .shift, .control]),
                  bounds.contains(convert(down.locationInWindow, from: nil)), let table = table(at: down) else { return false }
            let songs = library.visibleSongs, row = table.row(at: table.convert(down.locationInWindow, from: nil))
            guard songs.indices.contains(row), table.numberOfRows == songs.count else { return false }
            if !library.selection.contains(songs[row].id) {
                window.makeFirstResponder(table)
                library.selection = [songs[row].id]
            }
            let events: NSEvent.EventTypeMask = [.leftMouseDragged, .leftMouseUp]
            while let next = window.nextEvent(matching: events, until: .distantFuture, inMode: .eventTracking, dequeue: false) {
                // The list needs this event too, so it stays in the queue.
                if next.type == .leftMouseUp { return false }
                _ = window.nextEvent(matching: .leftMouseDragged, until: .distantPast, inMode: .eventTracking, dequeue: true)
                let start = down.locationInWindow, now = next.locationInWindow
                if hypot(now.x - start.x, now.y - start.y) > 4 { break }
            }
            drag(songs, from: row, in: table, down)
            return true
        }

        private func table(at event: NSEvent) -> NSTableView? {
            var view = window?.contentView?.superview?.hitTest(event.locationInWindow)
            while let current = view, !(current is NSTableView) { view = current.superview }
            return view as? NSTableView
        }

        private func drag(_ songs: [Song], from row: Int, in table: NSTableView, _ event: NSEvent) {
            // The song under the mouse comes first.
            let dragged = [songs[row]] + songs.filter { $0.id != songs[row].id && library.selection.contains($0.id) }
            SongDrag.songs = dragged.map(\.id)
            let files: [(String, URL?)] = dragged.compactMap { song in library.fileToDrag(song).map { (song.fileName, $0) } }
            hasFiles = !files.isEmpty
            let frame = table.convert(table.rect(ofRow: row), to: self)
            let items = (hasFiles ? files : [(songs[row].fileName, nil)]).enumerated().map { index, file in
                let item = NSDraggingItem(pasteboardWriter: SongDrag.Item(file.1))
                // More pictures than this can't be told apart.
                let image = index < 8 ? Self.image(file.0) : nil
                item.setDraggingFrame(NSRect(origin: frame.origin, size: image?.size ?? NSSize(width: 1, height: 1)), contents: image)
                return item
            }
            beginDraggingSession(with: items, event: event, source: self).draggingFormation = .pile
        }

        private static func image(_ name: String) -> NSImage {
            let text = NSAttributedString(string: name, attributes: [
                .font: NSFont.systemFont(ofSize: NSFont.systemFontSize), .foregroundColor: NSColor.labelColor,
            ])
            let size = text.size()
            return NSImage(size: NSSize(width: ceil(size.width) + 12, height: ceil(size.height) + 6), flipped: false) { rect in
                NSColor.windowBackgroundColor.withAlphaComponent(0.85).setFill()
                NSBezierPath(roundedRect: rect, xRadius: 5, yRadius: 5).fill()
                text.draw(at: NSPoint(x: 6, y: 3))
                return true
            }
        }

        /// Other apps may only copy, so that the Finder can't move a file out of the library.
        func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
            context == .withinApplication || hasFiles ? .copy : []
        }

        func ignoreModifierKeys(for session: NSDraggingSession) -> Bool { true }
    }
}
