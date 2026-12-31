import MIDIArchivistCore
import SwiftUI

/// One line in a list of timed events.
struct EventRow: Identifiable {
    let id: Int
    let track: Int
    let tick: Int
    let position: SongPosition?
    let kind: String
    /// What the event does, if the list has a column for it.
    var meaning = ""
    /// May have several lines. The list shows them as one.
    let text: String

    var measureLabel: String { position.map { "\($0.measure)" } ?? "" }
    var beatLabel: String { position.map { $0.offset == 0 ? "\($0.beat)" : "\($0.beat) + \($0.offset)" } ?? "" }

    /// Everything there is to read or copy.
    var fullText: String { meaning.isEmpty ? text : "\(meaning)\n\(text)" }

    private static func rows(_ events: [(track: Int, tick: Int, kind: String, meaning: String, text: String)],
                             _ measures: MeasureMap?) -> [EventRow] {
        events.enumerated().sorted { ($0.element.tick, $0.offset) < ($1.element.tick, $1.offset) }
            .enumerated().map { index, item in
                let event = item.element
                return EventRow(id: index, track: event.track, tick: event.tick,
                                position: measures?.position(at: event.tick), kind: event.kind,
                                meaning: event.meaning, text: event.text)
            }
    }

    static func timing(_ details: SongDetails) -> [EventRow] {
        rows(details.timeSignatures.map { event in
            let signature = event.value
            let notes = signature.notated32ndsPerQuarter == 0 ? 8 : signature.notated32ndsPerQuarter
            return (event.track, event.tick, "Time Signature", "", "\(signature.label) "
                + "(\(signature.clocksPerClick) MIDI clocks per click, \(notes) 32nd notes per quarter note)")
        } + details.keySignatures.map { ($0.track, $0.tick, "Key Signature", "", $0.value.label) }
          + details.tempos.map {
              ($0.track, $0.tick, "Tempo", "", "\($0.value.tempoLabel) (\($0.value.formatted()) \u{00B5}s per quarter note)")
          }, details.measures)
    }

    static func texts(_ details: SongDetails) -> [EventRow] {
        rows(details.texts.map { event in
            let kind = switch event.value.kind {
            case .marker: "Marker"
            case .cuePoint: "Cue Point"
            default: "Text"
            }
            return (event.track, event.tick, kind, "", event.value.text)
        }, details.measures)
    }

    /// SysEx messages, and the RPN and NRPN changes that adjust sounds in much the same way.
    static func sysEx(_ analysis: FileAnalysis) -> [EventRow] {
        let hasPorts = analysis.parameters.contains { $0.value.port != 0 }
        return rows(analysis.details.sysEx.map { event in
            let description = SysExDescription(event.value)
            return (event.track, event.tick, description.category, description.meaning, "F0 \(hex(event.value)) F7")
        } + analysis.details.sequencerSpecific.map { ($0.track, $0.tick, "Sequencer Specific", "", hex($0.value)) }
          + analysis.parameters.map { event in
              let change = event.value
              let place = hasPorts ? "Port \(change.port) channel \(change.channel)" : "Channel \(change.channel)"
              return (event.track, event.tick, change.category,
                      "\(place): \(change.meaning(standard: analysis.sounds.standard))", change.controlChanges)
          }, analysis.details.measures)
    }

    private static func hex(_ bytes: [UInt8]) -> String {
        bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16, uppercase: true) }.joined(separator: " ")
    }
}

/// A list of timed events, with the full text of the selected ones below it.
struct EventList: View {
    let rows: [EventRow]
    let empty: String
    let translator: Translator
    var showsDetail = true
    var isMonospaced = false

    @State private var kind: String?
    @State private var selection: Set<Int> = []

    var body: some View {
        if rows.isEmpty {
            ContentUnavailableView(empty, systemImage: "doc")
        } else {
            VStack(spacing: 8) {
                if kinds.count > 1 {
                    Picker("Show", selection: $kind) {
                        Text("All").tag(String?.none)
                        ForEach(kinds, id: \.self) { Text($0).tag(Optional($0)) }
                    }
                    .fixedSize()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                table
                if showsDetail && !selection.isEmpty {
                    SelectableText(text: selectedText, isMonospaced: isMonospaced)
                        .frame(height: 120)
                }
            }
            .padding(.top, 8)
        }
    }

    private var table: some View {
        Group {
            // A column can't be optional before macOS 14.4.
            if rows.contains(where: { !$0.meaning.isEmpty }) {
                Table(shownRows, selection: $selection) {
                    timeAndKind
                    TableColumn("Meaning") { Text($0.meaning).lineLimit(1).help($0.meaning) }
                        .width(min: 150, ideal: 300)
                    contents(idealWidth: 100)
                }
            } else {
                Table(shownRows, selection: $selection) {
                    timeAndKind
                    contents(idealWidth: 160)
                }
            }
        }
        .monospacedDigit()
        .copyable([selectedText])
        .contextMenu(forSelectionType: Int.self) { ids in
            Button("Copy") {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(text(of: ids), forType: .string)
            }
            .disabled(ids.isEmpty)
        }
    }

    @TableColumnBuilder<EventRow, Never> private var timeAndKind: some TableColumnContent<EventRow, Never> {
        TableColumn("Measure", value: \.measureLabel).width(60)
        TableColumn("Beat", value: \.beatLabel).width(60)
        TableColumn("Track") { Text("\($0.track)") }.width(40)
        TableColumn("Type", value: \.kind).width(min: 80, ideal: 110, max: 180)
    }

    private func contents(idealWidth: CGFloat) -> some TableColumnContent<EventRow, Never> {
        TableColumn("Contents") { row in
            TranslatedText(row.text.singleLine, translator)
                .fontDesign(isMonospaced ? .monospaced : nil)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .width(min: 100, ideal: idealWidth)
    }

    private var kinds: [String] { Set(rows.map(\.kind)).sorted() }
    private var shownRows: [EventRow] { kind == nil ? rows : rows.filter { $0.kind == kind } }
    private var selectedText: String { text(of: selection) }

    private func text(of ids: Set<Int>) -> String {
        shownRows.filter { ids.contains($0.id) }.map(\.fullText).joined(separator: "\n")
    }
}
