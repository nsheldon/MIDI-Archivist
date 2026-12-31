import MIDIArchivistCore
import SwiftUI

/// Edits a copy of the filter, and applies it when the user clicks Apply.
struct AdvancedFilterView: View {
    @Binding var filter: FileFilter
    @State private var draft: FileFilter
    /// Labels of the fields whose text can't be read.
    @State private var invalidFields: Set<String> = []
    /// Changes on Reset, to build the text fields again.
    @State private var resets = 0
    @Environment(\.dismiss) private var dismiss

    init(filter: Binding<FileFilter>) {
        _filter = filter
        _draft = State(initialValue: filter.wrappedValue)
    }

    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section("File") {
                    bounds("Length", $draft.duration, prompt: "m:ss", read: FileFilter.duration, write: Self.duration)
                    choices("Format", [(0, "Type 0"), (1, "Type 1"), (2, "Type 2")], $draft.formats)
                    bounds("Tracks", $draft.trackCount, read: Self.count, write: String.init)
                    choices("Sound Canvas needed", SoundCanvas.allCases.map { ($0, $0.name) }, $draft.soundCanvases)
                    choices("XG level needed", [(1, "Level 1"), (2, "Level 2"), (3, "Level 3")], $draft.xgLevels)
                }
                Section("Notes") {
                    bounds("Note range", $draft.pitch, prompt: "C4 or 60", read: FileFilter.note, write: MIDINames.note)
                    bounds("Velocity range", $draft.velocity, prompt: "1\u{2013}127", read: Self.velocity, write: String.init)
                    bounds("Notes at once", $draft.peakPolyphony, read: Self.count, write: String.init)
                    keys("Major keys", KeySignature.names(isMinor: false))
                    keys("Minor keys", KeySignature.names(isMinor: true))
                }
                Section("Timing and events") {
                    Picker("Timing", selection: $draft.usesSMPTETiming) {
                        Text("Any").tag(Bool?.none)
                        Text("Ticks per quarter note").tag(Bool?.some(false))
                        Text("SMPTE").tag(Bool?.some(true))
                    }
                    field("Time signature", $draft.timeSignature, prompt: "6/8", read: FileFilter.meter) {
                        "\($0.numerator)/\($0.denominator)"
                    }
                    bounds("Tempo (BPM)", $draft.tempo, read: FileFilter.number, write: Self.number)
                    field("Controllers", $draft.controllers.nonEmpty, prompt: "7, 10, 64", read: FileFilter.controllers) {
                        $0.sorted().map(String.init).joined(separator: ", ")
                    }
                    presence("Channel aftertouch", $draft.aftertouch)
                    presence("Per-note aftertouch", $draft.polyAftertouch)
                }
                Section("Search") {
                    TextField("Text", text: $draft.text, prompt: Text("Lyrics, track names, patch names\u{2026}"))
                    field("SysEx bytes", $draft.sysEx.nonEmpty, prompt: "41 10 42", read: FileFilter.bytes) {
                        $0.map { ($0 < 16 ? "0" : "") + String($0, radix: 16, uppercase: true) }.joined(separator: " ")
                    }
                }
            }
            .formStyle(.grouped)
            .id(resets)
            Divider()
            HStack {
                Button("Reset") { reset() }
                .help("Clear everything in this window")
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Apply") {
                    filter = draft
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!invalidFields.isEmpty)
            }
            .padding(12)
        }
        .frame(width: 600, height: 640)
    }

    /// Keeps the choices made in the sidebar.
    private func reset() {
        var cleared = FileFilter()
        cleared.standards = draft.standards
        cleared.assumedStandard = draft.assumedStandard
        cleared.warnings = draft.warnings
        cleared.karaoke = draft.karaoke
        draft = cleared
        invalidFields = []
        resets += 1
    }

    // MARK: Rows

    private func bounds<Value>(_ label: String, _ bounds: Binding<FileFilter.Bounds<Value>>, prompt: String = "",
                               read: @escaping (String) -> Value?, write: @escaping (Value) -> String) -> some View {
        LabeledContent(label) {
            HStack {
                ParsedField(label: "Minimum \(label)", value: bounds.minimum, prompt: prompt, read: read, write: write,
                            invalidFields: $invalidFields)
                Text("to")
                ParsedField(label: "Maximum \(label)", value: bounds.maximum, prompt: prompt, read: read, write: write,
                            invalidFields: $invalidFields)
            }
            .frame(width: 220)
        }
    }

    private func field<Value>(_ label: String, _ value: Binding<Value?>, prompt: String,
                              read: @escaping (String) -> Value?, write: @escaping (Value) -> String) -> some View {
        LabeledContent(label) {
            ParsedField(label: label, value: value, prompt: prompt, read: read, write: write, invalidFields: $invalidFields)
                .frame(width: 220)
        }
    }

    private func choices<Value: Hashable & Sendable>(_ label: String, _ values: [(Value, String)],
                                                     _ selection: Binding<Set<Value>>) -> some View {
        LabeledContent(label) {
            HStack {
                ForEach(values, id: \.0) { value, name in
                    Toggle(name, isOn: selection.contains(value))
                }
            }
            .toggleStyle(.button)
        }
    }

    private func keys(_ label: String, _ names: [String]) -> some View {
        LabeledContent(label) {
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(46), spacing: 4), count: 8), alignment: .leading, spacing: 4) {
                ForEach(names, id: \.self) { name in
                    Toggle(isOn: $draft.keys.contains(name)) { Text(name).frame(width: 30) }
                }
            }
            .toggleStyle(.button)
            .controlSize(.small)
            .frame(width: 400)
        }
    }

    private func presence(_ label: String, _ presence: Binding<FileFilter.Presence>) -> some View {
        Picker(label, selection: presence) {
            Text("Any").tag(FileFilter.Presence.any)
            Text("Used").tag(FileFilter.Presence.required)
            Text("Not used").tag(FileFilter.Presence.excluded)
        }
    }

    // MARK: Values

    private static func count(_ text: String) -> Int? { Int(text).flatMap { $0 >= 0 ? $0 : nil } }
    private static func velocity(_ text: String) -> Int? { Int(text).flatMap { 1...127 ~= $0 ? $0 : nil } }

    /// Doesn't group digits, so that the text can be read back.
    private static func number(_ value: Double) -> String { String(format: "%.10g", value) }

    private static func duration(_ seconds: Double) -> String {
        let minutes = Int(seconds / 60)
        let rest = seconds - Double(minutes) * 60
        return "\(minutes):" + (rest < 10 ? "0" : "") + number(rest)
    }
}

/// A text field for an optional value. It turns red while the text can't be read.
private struct ParsedField<Value>: View {
    let label: String
    @Binding var value: Value?
    let prompt: String
    let read: (String) -> Value?
    @Binding var invalidFields: Set<String>
    @State private var text: String

    init(label: String, value: Binding<Value?>, prompt: String, read: @escaping (String) -> Value?,
         write: (Value) -> String, invalidFields: Binding<Set<String>>) {
        self.label = label
        self.prompt = prompt
        self.read = read
        _value = value
        _invalidFields = invalidFields
        _text = State(initialValue: value.wrappedValue.map(write) ?? "")
    }

    var body: some View {
        TextField(label, text: $text, prompt: Text(prompt))
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .foregroundStyle(invalidFields.contains(label) ? .red : .primary)
            .onChange(of: text) {
                let trimmed = text.trimmingCharacters(in: .whitespaces)
                value = read(trimmed)
                if trimmed.isEmpty || value != nil { invalidFields.remove(label) } else { invalidFields.insert(label) }
            }
    }
}

private extension Binding where Value: Collection & ExpressibleByArrayLiteral & Sendable {
    /// Nil in place of an empty collection.
    var nonEmpty: Binding<Value?> {
        Binding<Value?>(get: { wrappedValue.isEmpty ? nil : wrappedValue }, set: { wrappedValue = $0 ?? [] })
    }
}
