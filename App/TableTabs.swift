import MIDIArchivistCore
import SwiftUI

struct TracksTab: View {
    private struct Row: Identifiable {
        let id: Int
        let track: SongDetails.Track
        let counts: EventStatistics.Counts

        var details: String {
            (track.instruments.map { "Instrument: \($0)" } + track.programNames.map { "Program: \($0)" }
                + track.devices.map { "Device: \($0)" } + track.ports.map { "Port \($0)" }).joined(separator: ", ")
        }
    }

    let analysis: FileAnalysis
    let translator: Translator

    var body: some View {
        let rows = zip(analysis.details.tracks, analysis.statistics.tracks).enumerated()
            .map { Row(id: $0.offset, track: $0.element.0, counts: $0.element.1) }
        Table(rows) {
            TableColumn("Track") { Text("\($0.id)") }.width(40)
            TableColumn("Name") { TranslatedText($0.track.name ?? "", translator) }.width(min: 100, ideal: 300)
            TableColumn("Events") { CountText($0.track.eventCount) }.width(50)
            TableColumn("Notes") { CountText($0.counts.notes) }.width(50)
            TableColumn("Controls") { CountText($0.counts.controlChanges) }.width(55)
            TableColumn("Bends") { CountText($0.counts.pitchBends) }.width(50)
            TableColumn("Aftertouch") { CountText($0.counts.aftertouch + $0.counts.polyAftertouch) }.width(65)
            TableColumn("SysEx") { CountText($0.counts.sysEx) }.width(45)
            TableColumn("Details") { Text($0.details).help($0.details) }
        }
        .monospacedDigit()
        .textSelection(.enabled)
        .padding(.top, 8)
    }
}

struct ProgramsTab: View {
    /// One sound on one channel, however many times the file selects it.
    private struct Row: Identifiable {
        let id: Int
        let program: ProgramChange
        let uses: Int
    }

    private struct Key: Hashable {
        let port, channel, program: Int
        let bank: Bank
        let isDrums: Bool
    }

    private let rows: [Row]
    private let bankValues: [SoundAnalysis.BankValues]
    private let hasPorts: Bool
    private let measures: MeasureMap?

    init(sounds: SoundAnalysis, measures: MeasureMap?) {
        let groups = Dictionary(grouping: sounds.programs) {
            Key(port: $0.port, channel: $0.channel, program: $0.program, bank: $0.bank, isDrums: $0.isDrums)
        }
        rows = groups.values.map { ($0.min { $0.tick < $1.tick }!, $0.count) }
            .sorted { ($0.0.port, $0.0.channel, $0.0.tick, $0.0.program) < ($1.0.port, $1.0.channel, $1.0.tick, $1.0.program) }
            .enumerated().map { Row(id: $0.offset, program: $0.element.0, uses: $0.element.1) }
        bankValues = sounds.bankValues
        hasPorts = sounds.programs.contains { $0.port != 0 }
        self.measures = measures
    }

    var body: some View {
        if rows.isEmpty && bankValues.isEmpty {
            ContentUnavailableView("No Program Changes", systemImage: "pianokeys")
        } else {
            VSplitView {
                Table(rows) {
                    TableColumn("Channel") { Text($0.program.channelLabel(showsPort: hasPorts)) }
                        .width(hasPorts ? 80 : 55)
                    TableColumn("Bank") { Text("\($0.program.bank.msb):\($0.program.bank.lsb)") }.width(60)
                    TableColumn("Program") { Text("\($0.program.program)") }.width(55)
                    TableColumn("Name") { row in
                        Text(row.program.name?.text ?? "Unknown")
                            .foregroundStyle(row.program.name == nil ? .secondary : .primary)
                    }
                    .width(min: 120, ideal: 150, max: 220)
                    TableColumn("Kind") { Text($0.program.isDrums ? "Drums" : "") }.width(45)
                    TableColumn("Measure") { row in
                        Text(measures.map { "\($0.position(at: row.program.tick).measure)" } ?? "")
                    }
                    .width(55)
                    TableColumn("Uses") { CountText($0.uses) }.width(35)
                    TableColumn("Note") { Text($0.program.note).foregroundStyle(.secondary).help($0.program.noteHelp) }
                        .width(min: 150)
                }
                .frame(minHeight: 150)
                if !bankValues.isEmpty {
                    Table(of: SoundAnalysis.BankValues.self) {
                        TableColumn("Channel") { Text("\($0.channel)") }.width(55)
                        TableColumn("Bank Select MSB values") { Text(list($0.msbs)) }
                        TableColumn("Bank Select LSB values") { Text(list($0.lsbs)) }
                    } rows: {
                        ForEach(bankValues) { TableRow($0) }
                    }
                    .frame(minHeight: 80, idealHeight: 140)
                }
            }
            .monospacedDigit()
            .textSelection(.enabled)
            .padding(.top, 8)
        }
    }

    private func list(_ values: [Int]) -> String { values.map(String.init).joined(separator: ", ") }
}

extension SoundAnalysis.BankValues: @retroactive Identifiable {
    public var id: Int { channel }
}

private extension ProgramChange {
    var note: String {
        if origin == .assumed { return "Assumed default" }
        if name?.isSubstitute == true { return "Basic sound" }
        return origin == .bankChange ? "Bank change only" : ""
    }

    var noteHelp: String {
        if origin == .assumed { return "This channel plays notes without a program change, so it uses program 0." }
        if name?.isSubstitute == true { return "This bank has no such sound, so the module plays the basic one." }
        return origin == .bankChange ? "The bank changed without a new program change." : ""
    }
}

struct StatisticsTab: View {
    private struct ChannelRow: Identifiable {
        let id: Int
        let channel: EventStatistics.Channel
        let label: String
        let isDrums: Bool
    }

    private struct ControllerRow: Identifiable {
        let id: Int
        let channel: String
        let number: Int
        let count: Int
    }

    let statistics: EventStatistics
    let sounds: SoundAnalysis
    let timing: MIDIFile.Timing

    @State private var selection: Set<Int> = []

    var body: some View {
        if statistics.totals.total == 0 {
            ContentUnavailableView("No Events", systemImage: "chart.bar")
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text(totals).foregroundStyle(.secondary).textSelection(.enabled)
                VSplitView {
                    channelTable.frame(minHeight: 150)
                    controllerTable.frame(minHeight: 100)
                }
            }
            .monospacedDigit()
            .padding(.top, 8)
        }
    }

    private var channelTable: some View {
        Table(channels, selection: $selection) {
            TableColumn("Channel") { Text($0.label + ($0.isDrums ? " Drums" : "")) }.width(75)
            TableColumn("Notes") { CountText($0.channel.noteCount) }.width(50)
            TableColumn("Pitch") { row in
                Text(range(row.channel.pitch, MIDINames.note))
            }
            .width(min: 60, ideal: 70)
            TableColumn("Velocity") { row in
                Text(range(row.channel.velocity) { "\($0)" } + average(row.channel.velocity, digits: 0))
            }
            .width(min: 100, ideal: 130)
            TableColumn(lengthTitle) { row in
                Text(range(row.channel.length, length) + (row.channel.length.count == 0 ? ""
                    : " (avg \(length(Int(row.channel.length.average.rounded()))))"))
            }
            .width(min: 130, ideal: 160)
            TableColumn("Peak notes") { CountText($0.channel.peakPolyphony) }.width(65)
            TableColumn("Pitch bend") { Text(events($0.channel.pitchBend)) }.width(min: 80, ideal: 130)
            TableColumn("Aftertouch") { row in
                Text([events(row.channel.aftertouch), row.channel.polyAftertouch.count == 0 ? ""
                    : "\(row.channel.polyAftertouch.count.formatted()) per-note"]
                    .filter { !$0.isEmpty }.joined(separator: ", "))
            }
            .width(min: 65, ideal: 110)
        }
    }

    /// Controllers of the selected channels, or of all channels.
    @ViewBuilder private var controllerTable: some View {
        let shown = channels.filter { selection.isEmpty || selection.contains($0.id) }
        let rows = shown.flatMap { row in
            row.channel.controllers.sorted { $0.key < $1.key }.map { (row.label, $0.key, $0.value) }
        }.enumerated().map { ControllerRow(id: $0.offset, channel: $0.element.0, number: $0.element.1, count: $0.element.2) }
        Table(rows) {
            TableColumn("Channel", value: \.channel).width(75)
            TableColumn("Controller") { Text("\($0.number)") }.width(60)
            TableColumn("Name") { Text(MIDINames.controller($0.number) ?? "") }
            TableColumn("Events") { CountText($0.count) }.width(60)
        }
    }

    private var channels: [ChannelRow] {
        let hasPorts = statistics.channels.contains { $0.port != 0 }
        let drums = Set(sounds.programs.filter(\.isDrums).map { [$0.port, $0.channel] })
        return statistics.channels.enumerated().map { index, channel in
            ChannelRow(id: index, channel: channel,
                       label: hasPorts ? "\(channel.channel) (port \(channel.port))" : "\(channel.channel)",
                       isDrums: drums.contains([channel.port, channel.channel]))
        }
    }

    private var totals: String {
        let totals = statistics.totals
        return [("notes", totals.notes), ("note offs", totals.noteOffs), ("control changes", totals.controlChanges),
                ("program changes", totals.programChanges), ("pitch bends", totals.pitchBends),
                ("aftertouch", totals.aftertouch), ("per-note aftertouch", totals.polyAftertouch),
                ("SysEx", totals.sysEx), ("notes at once", statistics.peakPolyphony)]
            .filter { $0.1 > 0 }
            .map { $0.0 == "notes at once" ? "up to \($0.1) \($0.0)" : "\($0.1.formatted()) \($0.0)" }
            .joined(separator: "  \u{00B7}  ")
    }

    private func range(_ spread: EventStatistics.Spread, _ label: (Int) -> String) -> String {
        if spread.count == 0 { return "" }
        let low = label(spread.minimum), high = label(spread.maximum)
        return low == high ? low : "\(low) \u{2013} \(high)"
    }

    private func average(_ spread: EventStatistics.Spread, digits: Int) -> String {
        spread.count == 0 ? "" : " (avg \(spread.average.formatted(.number.precision(.fractionLength(digits)))))"
    }

    private func events(_ spread: EventStatistics.Spread) -> String {
        spread.count == 0 ? "" : "\(spread.count.formatted()) (\(spread.minimum) to \(spread.maximum))"
    }

    private var lengthTitle: String {
        if case .smpte = timing { "Length (seconds)" } else { "Length (beats)" }
    }

    /// Note lengths in quarter notes, or in seconds for files with SMPTE timing.
    private func length(_ ticks: Int) -> String {
        let unit = switch timing {
        case .ticksPerQuarter(let count): Double(count)
        case .smpte(let fps, let count): MIDIFile.Timing.smpteTicksPerSecond(fps, count)
        }
        return (Double(ticks) / max(unit, 1)).formatted(.number.precision(.fractionLength(2)))
    }
}

/// A number that is blank when it is zero, to keep tables easy to scan.
private struct CountText: View {
    let count: Int

    init(_ count: Int) { self.count = count }

    var body: some View { Text(count == 0 ? "" : count.formatted()) }
}
