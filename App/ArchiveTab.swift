import MIDIArchivistCore
import SwiftUI

/// The details and notes that the user keeps about one song, or about several at once.
struct ArchiveTab: View {
    let library: FileLibrary
    let songs: [Song]

    private var ids: [Song.ID] { songs.map(\.id) }

    var body: some View {
        Form {
            Section("Place in the Library") {
                row(.genre, suggestions: library.names(.genre, in: library.songs))
                row(.subGenre, suggestions: library.names(.subGenre, in: related(\.genre)))
                row(.album, suggestions: library.names(.album, in: related(\.genre)))
                row(.trackNumber)
            }
            Section("Song") {
                row(.title)
                row(.originalArtist)
                row(.performers)
                row(.writers)
                row(.lyricists)
                row(.arrangers)
                row(.transcribers)
                row(.publisher)
                row(.year)
                row(.catalogNumber)
                row(.language)
                row(.copyright)
                row(.license)
            }
            Section("MIDI File") {
                row(.instruments)
                row(.madeFor, prompt: "Such as SC-88 or MU80")
                row(.madeWith, prompt: "Sequencer software")
                row(.version)
                row(.source, prompt: "Where the file came from")
                if songs.count == 1, songs[0].locations.count == 1 {
                    LabeledContent("File created", value: Self.date(songs[0].locations[0].created))
                    LabeledContent("File modified", value: Self.date(songs[0].locations[0].modified))
                }
            }
            if songs.count == 1, songs[0].locations.count > 1 { copies }
            if songs.count == 1, !songs[0].matches.isEmpty { MatchSection(library: library, song: songs[0]) }
            Section("Organizing") {
                row(.keywords, prompt: "Put commas between keywords", suggestions: library.keywords)
                LabeledContent("Rating") {
                    RatingControl(rating: songs.allSatisfy { $0.details.rating == songs[0].details.rating } ? songs[0].details.rating : nil) { rating in
                        library.change(ids, "Change Rating") { $0.rating = rating }
                    }
                }
                Toggle(sources: reviewSources, isOn: \.self) { Text("Needs review") }
                    .toggleStyle(.checkbox)
                if songs.count == 1 {
                    LabeledContent("Date added", value: Self.date(songs[0].dateAdded))
                    LabeledContent("Last played", value: songs[0].lastPlayed?.formatted(date: .long, time: .shortened) ?? "Never")
                }
            }
            if songs.count == 1 {
                Section("Notes") { NoteEditorView(editor: library.noteEditor, id: songs[0].id) }
            }
        }
        .formStyle(.grouped)
        .onDisappear { library.commitEdits() }
    }

    /// Exact copies of the song can have different dates. The oldest one comes first.
    private var copies: some View {
        Section("Dates of the Original Files") {
            ForEach(songs[0].locations.sorted { $0.modified ?? .distantFuture < $1.modified ?? .distantFuture }) { copy in
                LabeledContent {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Created \(Self.date(copy.created))")
                        Text("Modified \(Self.date(copy.modified))")
                    }
                } label: {
                    Text(copy.path).truncationMode(.middle).lineLimit(2).help(copy.path)
                }
            }
        }
    }

    private static func date(_ date: Date?) -> String { date?.formatted(date: .long, time: .shortened) ?? "Unknown" }

    private func row(_ field: DetailField, prompt: String = "", suggestions: [String] = []) -> some View {
        DetailRow(library: library, field: field, label: field.title, prompt: prompt, ids: ids, value: field.shared(by: songs),
                  replacesFileValue: songs.contains(where: field.replacesFileValue), suggestions: suggestions)
    }

    /// Songs that share a value with the ones that are edited.
    private func related(_ path: KeyPath<ArchiveDetails, String?>) -> [Song] {
        let values = Set(songs.map { $0.details[keyPath: path] })
        return library.songs.filter { values.contains($0.details[keyPath: path]) }
    }

    /// Two values that differ give the checkbox its mixed state. Only the first one makes the change.
    private var reviewSources: [Binding<Bool>] {
        let count = songs.count { $0.details.needsReview }, ids = ids
        let first = Binding(get: { count > 0 }, set: { new in
            library.change(ids, new ? "Mark for Review" : "Mark as Reviewed") { $0.needsReview = new }
        })
        return [first, .init(get: { count == songs.count }, set: { _ in })]
    }
}

private struct DetailRow: View {
    let library: FileLibrary
    let field: DetailField
    let label: String
    let prompt: String
    let ids: [Song.ID]
    let value: DetailField.Shared
    let replacesFileValue: Bool
    let suggestions: [String]
    @State private var text = ""
    @FocusState private var isFocused: Bool

    private struct Source: Equatable {
        let value: DetailField.Shared
        let editCount: Int
    }

    var body: some View {
        LabeledContent(label) {
            HStack(spacing: 4) {
                TextField(label, text: $text, prompt: Text(placeholder), axis: .vertical)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.leading)
                    .lineLimit(1...6)
                    .frame(maxWidth: 400)
                    .focused($isFocused)
                    .onSubmit { library.commitEdits() }
                if replacesFileValue {
                    button("Use the file\u{2019}s own value", "arrow.uturn.backward") { library.useFileValue(field, of: ids) }
                }
                if value.isMixed && field != .keywords {
                    button("Clear this for all selected files", "xmark.circle") { commit(" ") }
                }
                if !suggestions.isEmpty { suggestionMenu }
            }
        }
        // This also runs after an edit that changed nothing, such as a track number that isn't a number.
        .onChange(of: Source(value: value, editCount: library.editCount), initial: true) {
            if library.draft?.field != field { text = value.text }
        }
        .onChange(of: text) {
            if text != value.text {
                if let draft = library.draft, draft.field != field { library.commitEdits() }
                library.draft = .init(field: field, ids: ids, old: value.text, text: text)
            } else if library.draft?.field == field {
                library.draft = nil
            }
        }
        .onChange(of: isFocused) { if !isFocused { library.commitEdits() } }
    }

    private var placeholder: String {
        if !value.isMixed { return field.isPeople ? "Put semicolons between names" : prompt }
        return field == .keywords ? "Add keywords to all" : "Multiple Values"
    }

    private var suggestionMenu: some View {
        Menu {
            ForEach(suggestions, id: \.self) { name in
                Button(name) {
                    commit(field == .keywords && !text.isEmpty ? "\(text), \(name)" : name)
                }
            }
        } label: {
            Label("Choose \(label)", systemImage: "chevron.down")
        }
        .labelStyle(.iconOnly)
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(field == .keywords ? "Add a keyword that is already in the library" : "Choose one that is already in the library")
    }

    private func commit(_ text: String) {
        library.draft = .init(field: field, ids: ids, old: value.text, text: text)
        library.commitEdits()
    }

    private func button(_ name: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(name, systemImage: symbol, action: action).labelStyle(.iconOnly).buttonStyle(.borderless).help(name)
    }
}

/// Five stars. A click on the current rating removes it.
private struct RatingControl: View {
    /// Nil if the songs have different ratings.
    let rating: Int?
    let change: (Int) -> Void

    var body: some View {
        HStack(spacing: 2) {
            if rating == nil { Text("Multiple Values").foregroundStyle(.tertiary) }
            ForEach(1...5, id: \.self) { star in
                Button { change(star == rating ? 0 : star) } label: {
                    Image(systemName: star <= rating ?? 0 ? "star.fill" : "star")
                        .foregroundStyle(star <= rating ?? 0 ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
            }
        }
        .help("Click a star to rate. Click the same star again to remove the rating.")
        .accessibilityElement()
        .accessibilityLabel("Rating")
        .accessibilityValue(rating.map { "\($0) of 5 stars" } ?? "Multiple values")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change(min((rating ?? 0) + 1, 5))
            case .decrement: change(max((rating ?? 0) - 1, 0))
            @unknown default: break
            }
        }
    }
}

extension DetailField {
    var title: String {
        switch self {
        case .genre: "Genre"
        case .subGenre: "Sub-Genre"
        case .album: "Album"
        case .trackNumber: "Track number"
        case .title: "Title"
        case .originalArtist: "Original artist"
        case .performers: "Performers"
        case .writers: "Writers"
        case .lyricists: "Lyricists"
        case .arrangers: "Arrangers"
        case .transcribers: "Transcribers"
        case .publisher: "Publisher"
        case .year: "Year"
        case .catalogNumber: "Opus or catalog number"
        case .language: "Language"
        case .copyright: "Copyright"
        case .license: "License"
        case .instruments: "Instruments needed"
        case .madeFor: "Made for"
        case .madeWith: "Made with"
        case .version: "Version"
        case .source: "Source"
        case .keywords: "Keywords"
        }
    }
}
