import MIDIArchivistCore
import SwiftUI

/// Other songs in the library that may have the same music.
struct MatchSection: View {
    let library: FileLibrary
    let song: Song
    @State private var showsDismissed = false

    var body: some View {
        let dismissed = song.matches.filter(\.isDismissed)
        Section("Similar Files in the Library") {
            ForEach(SongMatch.Kind.allCases, id: \.self) { kind in
                let matches = song.matches.filter { $0.kind == kind && !$0.isDismissed }
                if !matches.isEmpty {
                    Text(kind.title).font(.callout.weight(.semibold)).help(kind.explanation)
                    ForEach(matches, id: \.id) { row($0) }
                }
            }
            if !dismissed.isEmpty {
                DisclosureGroup(isExpanded: $showsDismissed) {
                    ForEach(dismissed, id: \.id) { row($0) }
                } label: {
                    Text("Marked as not related (\(dismissed.count.formatted()))")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                        .onTapGesture { showsDismissed.toggle() }
                }
            }
        }
    }

    @ViewBuilder private func row(_ match: SongMatch) -> some View {
        if let other = library.song(match.id) {
            LabeledContent {
                HStack {
                    Button("Show") { library.reveal([other.id]) }
                        .help("Select this file in the list")
                    Button(match.isDismissed ? "Restore" : "Not Related") { library.setDismissed(!match.isDismissed, song.id, other.id) }
                        .help(match.isDismissed ? "List this file as a match again" : "Stop listing these two files as a match")
                }
                .controlSize(.small)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(other.fileName).lineLimit(1).truncationMode(.middle)
                    Text(match.evidence.text).font(.caption).foregroundStyle(.secondary)
                    Text(Self.summary(other)).font(.caption).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(other.fileName)
        }
    }

    /// What helps to tell two files apart.
    private static func summary(_ song: Song) -> String {
        let length = Duration.seconds(song.facts.duration).formatted(.time(pattern: .minuteSecond))
        return ([song.details.genre, song.details.album, length, song.facts.standard?.rawValue].compactMap(\.self)
            + [song.byteCount.formatted(.byteCount(style: .file))]).joined(separator: " \u{00B7} ")
    }
}

private extension SongMatch.Kind {
    var title: String {
        switch self {
        case .probablySame: "Probably the Same"
        case .related: "Related Versions"
        case .derivative: "Possible Derivative Works"
        }
    }

    var explanation: String {
        switch self {
        case .probablySame: "Nearly all of the notes are the same."
        case .related: "A large part of the notes is the same, as in an excerpt or another arrangement."
        case .derivative: "Some of the notes, a melody in any key, or the words are the same."
        }
    }
}

private extension SongMatch.Evidence {
    var text: String {
        switch self {
        case .sameNotes: "Every note is the same"
        case .sharedNotes(let percent): "\(percent)% of the note patterns are the same"
        case .melody(let count, let isTransposed, let hasSameName):
            (hasSameName ? "Same name, and both" : "Both") + " have a melody of \(count.formatted()) notes"
                + (isTransposed ? ", in different keys" : "")
        case .lyrics(let percent): "\(percent)% of the words are the same"
        }
    }
}
