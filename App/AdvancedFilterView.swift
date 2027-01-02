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
                Section("Archive") {
                    ForEach($draft.details) { $rule in
                        DetailRuleRow(rule: $rule) { draft.details.removeAll { $0.id == rule.id } }
                    }
                    Menu("Add Rule") {
                        ForEach(DetailRule.Subject.allCases, id: \.self) { subject in
                            Button(subject.title) { draft.details.append(DetailRule(subject)) }
                        }
                    }
                    .fixedSize()
                    .help("Filter by a detail or by the notes. Files must match every rule.")
                    bounds("Year", $draft.years, prompt: "1985", read: Self.count, write: String.init)
                    Picker("Rating", selection: $draft.rating) {
                        Text("Any").tag(FileFilter.Bounds<Int>())
                        Text("Not rated").tag(FileFilter.Bounds(maximum: 0))
                        ForEach(1...5, id: \.self) { stars in
                            Text(stars == 5 ? "5 stars" : stars == 1 ? "1 star or more" : "\(stars) stars or more")
                                .tag(FileFilter.Bounds(minimum: stars))
                        }
                    }
                    Picker("Date added", selection: $draft.dateAdded) {
                        Text("Any").tag(FileFilter.Age.any)
                        recentAges
                    }
                    Picker("Last played", selection: $draft.lastPlayed) {
                        Text("Any").tag(FileFilter.Age.any)
                        Text("Never").tag(FileFilter.Age.never)
                        recentAges
                        Text("Not in the last 30 days").tag(FileFilter.Age.notWithinDays(30))
                        Text("Not in the last year").tag(FileFilter.Age.notWithinDays(365))
                    }
                    dates("File created", $draft.created)
                    dates("File modified", $draft.modified)
                    Picker("Duplicates", selection: $draft.exactCopies) {
                        Text("Any").tag(FileFilter.Presence.any)
                        Text("Exact copies found").tag(FileFilter.Presence.required)
                        Text("No exact copies").tag(FileFilter.Presence.excluded)
                    }
                    .help("Exact copies are one file in the list. The Archive tab shows where each of them is.")
                }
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
                    TextField("Text", text: $draft.text, prompt: Text("Names, lyrics, details, notes\u{2026}"))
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
                    draft.details.removeAll { !$0.isComplete }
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
        cleared.needsReview = draft.needsReview
        draft = cleared
        invalidFields = []
        resets += 1
    }

    // MARK: Rows

    @ViewBuilder private var recentAges: some View {
        Text("In the last 24 hours").tag(FileFilter.Age.withinDays(1))
        Text("In the last 7 days").tag(FileFilter.Age.withinDays(7))
        Text("In the last 30 days").tag(FileFilter.Age.withinDays(30))
        Text("In the last year").tag(FileFilter.Age.withinDays(365))
    }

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

    private func dates(_ label: String, _ dates: Binding<FileFilter.Bounds<PartialDate>>) -> some View {
        bounds(label, dates, prompt: "1996-05-31", read: PartialDate.init, write: \.description)
            .help("Type a year, a month or a day, such as 1996, 1996-05 or 1996-05-31.")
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

private struct DetailRuleRow: View {
    @Binding var rule: DetailRule
    let remove: () -> Void

    var body: some View {
        LabeledContent(rule.subject.title) {
            HStack {
                Picker("Condition", selection: $rule.condition) {
                    ForEach(DetailRule.Condition.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                .fixedSize()
                if rule.condition.needsText {
                    TextField(rule.subject.title, text: $rule.text).textFieldStyle(.roundedBorder).frame(width: 180)
                }
                Button("Remove Rule", systemImage: "minus.circle", action: remove).labelStyle(.iconOnly).buttonStyle(.borderless)
                    .help("Remove this rule")
            }
            .labelsHidden()
        }
    }
}

private extension DetailRule.Subject {
    var title: String {
        switch self {
        case .detail(let field): field.title
        case .notes: "Notes"
        }
    }
}

private extension DetailRule.Condition {
    var title: String {
        switch self {
        case .contains: "contains"
        case .excludes: "doesn\u{2019}t contain"
        case .equals: "is"
        case .isEmpty: "is empty"
        case .isNotEmpty: "isn\u{2019}t empty"
        }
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
