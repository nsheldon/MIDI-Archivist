import MIDIArchivistCore
import SwiftUI

struct OverviewTab: View {
    let song: Song
    let url: URL
    let loaded: FileLibrary.LoadedFile
    let translator: Translator

    private var analysis: FileAnalysis { loaded.analysis }
    private var details: SongDetails { loaded.analysis.details }
    /// Known copies outside the library, unless there is only the one that is shown.
    private var originals: [Song.Location] {
        song.libraryPath == nil ? song.locations.filter { $0.path != url.path(percentEncoded: false) } : song.locations
    }

    private static func dates(_ location: Song.Location) -> String {
        [location.created.map { "Created \($0.formatted(date: .long, time: .shortened))" },
         location.modified.map { "Modified \($0.formatted(date: .long, time: .shortened))" }]
            .compactMap { $0 }.joined(separator: "\n")
    }

    var body: some View {
        Form {
            if !analysis.warnings.isEmpty {
                Section("Warnings") {
                    ForEach(analysis.warnings, id: \.self) { warning in
                        Label(warning.label, systemImage: "exclamationmark.triangle")
                    }
                }
            }
            Section("File") {
                LabeledContent("Location", value: song.libraryPath.map { "In the library: \($0)" } ?? url.path(percentEncoded: false))
                if !originals.isEmpty {
                    LabeledContent(originals.count == 1 ? "Original" : "Originals") {
                        VStack(alignment: .trailing, spacing: 2) {
                            ForEach(originals) { Text($0.path).help(Self.dates($0)) }
                        }
                        .textSelection(.enabled)
                    }
                }
                LabeledContent("Size", value: loaded.byteCount.formatted(.byteCount(style: .file)))
                LabeledContent("Format", value: formatName)
                LabeledContent("Tracks", value: details.tracks.count.formatted())
                LabeledContent("Length", value: Duration.seconds(analysis.duration)
                    .formatted(.time(pattern: .minuteSecond(padMinuteToLength: 1, fractionalSecondsLength: 2))))
                LabeledContent("Resolution", value: analysis.timing.label)
            }
            StandardSection(sounds: analysis.sounds)
            Section("Song") {
                if let title = details.title { translated("Title", [title], translator) }
                if let copyright = details.copyright { translated("Copyright", [copyright], translator) }
                LabeledContent("Tempo", value: summary(details.tempos) { $0.tempoLabel } ?? "120 BPM (default)")
                LabeledContent("Time signature", value: summary(details.timeSignatures) { $0.label } ?? "4/4 (default)")
                if let key = summary(details.keySignatures, { $0.label }) { LabeledContent("Key", value: key) }
                if let offset = details.smpteOffset { LabeledContent("SMPTE offset", value: offset.label) }
            }
            if let karaoke = analysis.karaoke { KaraokeSection(karaoke: karaoke, translator: translator) }
        }
        .formStyle(.grouped)
        .textSelection(.enabled)
    }

    private var formatName: String {
        switch analysis.format {
        case 0: "Type 0 (single track)"
        case 1: "Type 1 (multiple tracks)"
        case 2: "Type 2 (multiple songs)"
        default: "Unknown (\(analysis.format))"
        }
    }

    /// The first value, and how many times it changes.
    private func summary<T: Equatable>(_ events: [Timed<T>], _ label: (T) -> String) -> String? {
        guard let first = events.first else { return nil }
        let changes = zip(events, events.dropFirst()).count { $0.value != $1.value }
        return label(first.value) + (changes == 0 ? "" : ", \(changes) \(changes == 1 ? "change" : "changes")")
    }
}

/// A row whose values can be in another language.
@MainActor private func translated(_ label: String, _ values: [String], _ translator: Translator) -> some View {
    LabeledContent(label) {
        VStack(alignment: .trailing, spacing: 2) {
            ForEach(values.indices, id: \.self) { TranslatedValue(text: values[$0], translator: translator) }
        }
    }
}

private struct TranslatedValue: View {
    let text: String
    let translator: Translator

    var body: some View {
        Text(text)
        if let translation = translator.translation(of: text), translation != text {
            Text(translation).foregroundStyle(.primary)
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
                    if let detail { note(detail) }
                }
            }
            if let requirement = sounds.requirement {
                LabeledContent("Minimum module") {
                    VStack(alignment: .trailing) {
                        Text(requirement.device)
                        if !requirement.sounds.isEmpty { note("Uses \(summary(of: requirement.sounds))") }
                    }
                }
            }
            if !sounds.cm64Banks.isEmpty {
                LabeledContent("CM-64 sounds", value: sounds.cm64Banks.formatted())
            }
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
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

private struct KaraokeSection: View {
    let karaoke: Karaoke
    let translator: Translator

    var body: some View {
        Section("Karaoke") {
            LabeledContent("Format", value: "Soft Karaoke" + (karaoke.version.map { " \($0)" } ?? ""))
            if !karaoke.titles.isEmpty { translated("Title", karaoke.titles, translator) }
            row("Language", karaoke.languages)
            if !karaoke.info.isEmpty { translated("Information", karaoke.info, translator) }
            row("Keywords", karaoke.keywords)
            row("Warning", karaoke.warnings)
        }
    }

    @ViewBuilder private func row(_ label: String, _ values: [String]) -> some View {
        if !values.isEmpty { LabeledContent(label, value: values.joined(separator: "\n")) }
    }
}
