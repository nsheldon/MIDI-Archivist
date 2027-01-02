import AppKit
import MIDIArchivistCore
import SwiftUI

/// The formatted notes of a song. They are saved shortly after the typing stops.
struct NoteEditorView: View {
    let editor: NoteEditor
    let id: Song.ID

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FormatBar(editor: editor)
            NoteTextView(editor: editor, id: id)
                .frame(height: 220)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(nsColor: .separatorColor)))
        }
    }
}

/// The library keeps this, so that it can save the notes before the song or the library changes.
@MainActor @Observable
final class NoteEditor {
    /// The color of the selected text, or of what is typed next.
    private(set) var color = NSColor.textColor
    @ObservationIgnored private weak var library: FileLibrary?
    @ObservationIgnored private weak var textView: NSTextView?
    @ObservationIgnored private var id: Song.ID?
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var isLoading = false

    static var defaultAttributes: [NSAttributedString.Key: Any] {
        [.font: NSFont.systemFont(ofSize: NSFont.systemFontSize), .foregroundColor: NSColor.textColor]
    }

    init(_ library: FileLibrary) { self.library = library }

    fileprivate func show(_ id: Song.ID, in textView: NSTextView) {
        flush()
        (self.id, self.textView) = (id, textView)
        textView.isEditable = false
        loadTask?.cancel()
        loadTask = Task {
            guard let text = await library?.notes(of: id), !Task.isCancelled else { return }
            isLoading = true
            textView.textStorage?.setAttributedString(text)
            isLoading = false
            textView.typingAttributes = Self.defaultAttributes
            textView.undoManager?.removeAllActions()
            textView.isEditable = true
            updateColor()
        }
    }

    fileprivate func updateColor() {
        let current = current(.foregroundColor) as? NSColor ?? .textColor
        if current != color { color = current }
    }

    fileprivate func textChanged() {
        if isLoading { return }
        saveTask?.cancel()
        saveTask = Task {
            guard (try? await Task.sleep(for: .milliseconds(500))) != nil else { return }
            flush()
        }
    }

    /// Saves now, if something changed.
    func flush() {
        guard saveTask != nil else { return }
        saveTask?.cancel()
        saveTask = nil
        guard let id, let storage = textView?.textStorage else { return }
        let rtf = storage.length == 0 ? nil
            : storage.rtf(from: NSRange(location: 0, length: storage.length), documentAttributes: [.documentType: NSAttributedString.DocumentType.rtf])
        library?.saveNotes(rtf, storage.string, of: id)
    }

    // MARK: Formatting

    private func font(_ value: Any?) -> NSFont { value as? NSFont ?? .systemFont(ofSize: NSFont.systemFontSize) }

    /// Changes the selected text, or what is typed next if nothing is selected.
    private func change(_ key: NSAttributedString.Key, _ transform: (Any?) -> Any?) {
        guard let textView, textView.isEditable, let storage = textView.textStorage else { return }
        let ranges = textView.selectedRanges.map(\.rangeValue).filter { $0.length > 0 }
        if ranges.isEmpty {
            textView.typingAttributes[key] = transform(textView.typingAttributes[key])
            updateColor()
            return
        }
        guard textView.shouldChangeText(inRanges: ranges as [NSValue], replacementStrings: nil) else { return }
        storage.beginEditing()
        for range in ranges {
            storage.enumerateAttribute(key, in: range) { value, part, _ in
                if let new = transform(value) { storage.addAttribute(key, value: new, range: part) } else { storage.removeAttribute(key, range: part) }
            }
        }
        storage.endEditing()
        textView.didChangeText()
        // For text that is typed over the selection.
        textView.typingAttributes[key] = transform(textView.typingAttributes[key])
        updateColor()
    }

    private func current(_ key: NSAttributedString.Key) -> Any? {
        guard let textView else { return nil }
        let range = textView.selectedRange()
        return range.length > 0 ? textView.textStorage?.attribute(key, at: range.location, effectiveRange: nil) : textView.typingAttributes[key]
    }

    func changeFont(_ transform: (NSFont) -> NSFont) { change(.font) { transform(font($0)) } }

    func toggle(_ trait: NSFontTraitMask) {
        let manager = NSFontManager.shared, isOn = manager.traits(of: font(current(.font))).contains(trait)
        changeFont { isOn ? manager.convert($0, toNotHaveTrait: trait) : manager.convert($0, toHaveTrait: trait) }
    }

    func toggleUnderline() {
        let isOn = (current(.underlineStyle) as? Int ?? 0) != 0
        change(.underlineStyle) { _ in isOn ? nil : NSUnderlineStyle.single.rawValue }
    }

    func setColor(_ color: NSColor) { change(.foregroundColor) { _ in color } }
}

private struct FormatBar: View {
    let editor: NoteEditor
    private static let sizes: [CGFloat] = [9, 10, 11, 12, 13, 14, 16, 18, 20, 24, 28, 36]

    var body: some View {
        HStack(spacing: 6) {
            Menu {
                Button("System Font") { editor.changeFont { .systemFont(ofSize: $0.pointSize) } }
                Divider()
                ForEach(NSFontManager.shared.availableFontFamilies, id: \.self) { family in
                    Button(family) { editor.changeFont { NSFontManager.shared.convert($0, toFamily: family) } }
                }
            } label: { Label("Font", systemImage: "textformat") }
                .help("Font")
            Menu {
                ForEach(Self.sizes, id: \.self) { size in
                    Button("\(Int(size)) pt") { editor.changeFont { NSFontManager.shared.convert($0, toSize: size) } }
                }
            } label: { Label("Size", systemImage: "textformat.size") }
                .help("Size")
            TextColorWell(color: editor.color, change: editor.setColor)
                .fixedSize()
                .help("Text color")
            Divider().frame(height: 16)
            button("Bold", "bold") { editor.toggle(.boldFontMask) }
            button("Italic", "italic") { editor.toggle(.italicFontMask) }
            button("Underline", "underline") { editor.toggleUnderline() }
            Spacer()
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .menuStyle(.borderlessButton)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func button(_ name: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(name, systemImage: symbol, action: action).help(name)
    }
}

/// Shows the color of the text, and changes it. SwiftUI's color picker can't tell a color that the user picks from one
/// that it was only given to show, so selecting text while the color panel is open would change its color.
private struct TextColorWell: NSViewRepresentable {
    let color: NSColor
    let change: (NSColor) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(change) }

    func makeNSView(context: Context) -> NSColorWell {
        let well = NSColorWell()
        well.supportsAlpha = false
        well.target = context.coordinator
        well.action = #selector(Coordinator.pick)
        well.setAccessibilityLabel("Text Color")
        return well
    }

    func sizeThatFits(_ proposal: ProposedViewSize, nsView: NSColorWell, context: Context) -> CGSize? { CGSize(width: 38, height: 20) }

    func updateNSView(_ well: NSColorWell, context: Context) {
        context.coordinator.change = change
        if well.color == color { return }
        context.coordinator.isShowing = true
        well.color = color
        context.coordinator.isShowing = false
    }

    @MainActor final class Coordinator: NSObject {
        var change: (NSColor) -> Void
        /// True while the well gets a color to show.
        var isShowing = false

        init(_ change: @escaping (NSColor) -> Void) { self.change = change }

        @objc func pick(_ well: NSColorWell) { if !isShowing { change(well.color) } }
    }
}

/// The color well handles the color panel, which also tells the text view about colors that were only shown.
private final class NoteText: NSTextView {
    override func changeColor(_ sender: Any?) {}
}

/// AppKit's text view, because SwiftUI can't edit formatted text on macOS 14.
private struct NoteTextView: NSViewRepresentable {
    let editor: NoteEditor
    let id: Song.ID

    func makeCoordinator() -> Coordinator { Coordinator(editor) }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NoteText.scrollableTextView()
        let textView = scrollView.documentView as! NSTextView
        textView.isRichText = true
        textView.importsGraphics = false
        textView.allowsUndo = true
        // Otherwise selecting text while the color panel is open would change its color.
        textView.usesFontPanel = false
        textView.usesAdaptiveColorMappingForDarkAppearance = true
        textView.textContainerInset = NSSize(width: 4, height: 6)
        textView.delegate = context.coordinator
        // This also reports Undo and Redo, which `textDidChange` leaves out.
        textView.textStorage?.delegate = context.coordinator
        textView.setAccessibilityLabel("Notes")
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        guard context.coordinator.id != id else { return }
        context.coordinator.id = id
        editor.show(id, in: scrollView.documentView as! NSTextView)
    }

    @MainActor final class Coordinator: NSObject, NSTextViewDelegate, NSTextStorageDelegate {
        private let editor: NoteEditor
        /// Separate from the window's, so that undoing other changes doesn't get mixed up with typing.
        private let undoManager = UndoManager()
        var id: Song.ID?

        init(_ editor: NoteEditor) { self.editor = editor }

        func undoManager(for view: NSTextView) -> UndoManager? { undoManager }

        nonisolated func textStorage(_ textStorage: NSTextStorage, didProcessEditing editedMask: NSTextStorageEditActions,
                                     range editedRange: NSRange, changeInLength delta: Int) {
            MainActor.assumeIsolated { editor.textChanged() }
        }

        func textViewDidChangeSelection(_ notification: Notification) { editor.updateColor() }
        func textViewDidChangeTypingAttributes(_ notification: Notification) { editor.updateColor() }
        func textDidEndEditing(_ notification: Notification) { editor.flush() }
    }
}
