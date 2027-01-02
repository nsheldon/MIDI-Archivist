import MIDIArchivistCore
import SwiftUI

/// Asks what the folders around the imported files are, and shows what the result will be.
struct ImportSheet: View {
    @State var proposal: FileLibrary.ImportProposal
    let accept: (FileLibrary.ImportProposal) -> Void
    @State private var genreForAll = ""
    @AppStorage(FileLibrary.copiesFilesKey) private var copiesFiles = true
    @Environment(\.dismiss) private var dismiss

    private var usesFolderNames: Bool { proposal.plans[0].usesFolderNames }
    private var fileCount: Int { proposal.plans.reduce(0) { $0 + $1.fileCount } }

    var body: some View {
        VStack(spacing: 0) {
            Text("Import \(fileCount.formatted()) MIDI \(fileCount == 1 ? "file" : "files")")
                .font(.headline).frame(maxWidth: .infinity, alignment: .leading).padding([.horizontal, .top], 20)
            Form {
                Section {
                    Toggle("Use folder names as genres, sub-genres and albums", isOn: all(\.usesFolderNames))
                    if usesFolderNames {
                        if proposal.plans.contains(where: \.hasUnderscores) {
                            Toggle("Change underscores in names to spaces", isOn: all(\.replacesUnderscores))
                        }
                    } else {
                        TextField("Genre for all files", text: $genreForAll, prompt: Text("Unsorted"))
                    }
                } footer: {
                    Text(copiesFiles ? "The files are copied into the library. Your own files and folders don\u{2019}t change."
                         : "The files stay where they are, and the library points to them. You can change this in Settings.")
                        .font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if usesFolderNames {
                    ForEach(proposal.plans.indices, id: \.self) { PlanSection(plan: $proposal.plans[$0]) }
                }
            }
            .formStyle(.grouped)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Import") {
                    for index in proposal.plans.indices { proposal.plans[index].genreForAll = genreForAll }
                    accept(proposal)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
            .padding([.horizontal, .bottom], 20)
            .padding(.top, 8)
        }
        .frame(width: 560, height: usesFolderNames ? 560 : 300)
    }

    /// One switch for every folder that is imported.
    private func all(_ key: WritableKeyPath<ImportPlan, Bool>) -> Binding<Bool> {
        Binding(get: { proposal.plans[0][keyPath: key] },
                set: { value in for index in proposal.plans.indices { proposal.plans[index][keyPath: key] = value } })
    }
}

private struct PlanSection: View {
    @Binding var plan: ImportPlan

    var body: some View {
        Section {
            Picker("\u{201C}\(plan.root)\u{201D} is", selection: $plan.isRootGenre) {
                Text("A folder of genres").tag(false)
                Text("A genre").tag(true)
            }
            ForEach(plan.genres) { genre in
                LabeledContent {
                    if !genre.folders.isEmpty {
                        Picker("Folders inside \(plan.name(genre.name))", selection: level(genre)) {
                            Text("Sub-genres").tag(ImportPlan.SecondLevel.subGenre)
                            Text("Albums").tag(ImportPlan.SecondLevel.album)
                        }
                        .labelsHidden().fixedSize()
                    }
                } label: {
                    Text("\(plan.name(genre.name))  \(Text(genre.fileCount.formatted()).foregroundStyle(.secondary))")
                    if !genre.folders.isEmpty {
                        Text(genre.folders.map(plan.name).joined(separator: ", ")).lineLimit(1)
                            .help(genre.folders.map(plan.name).joined(separator: "\n"))
                    }
                }
            }
            if unsorted > 0 {
                LabeledContent("Not in a genre\u{2019}s folder", value: "\(unsorted.formatted()) in Unsorted")
            }
        } header: {
            Text("Genres in \u{201C}\(plan.root)\u{201D}")
        } footer: {
            if plan.genres.contains(where: { !$0.folders.isEmpty }) {
                Text("Choose what the folders inside each genre are. Folders inside a sub-genre become albums.")
                    .font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var unsorted: Int { plan.fileCount - plan.genres.reduce(0) { $0 + $1.fileCount } }

    private func level(_ genre: ImportPlan.Genre) -> Binding<ImportPlan.SecondLevel> {
        Binding(get: { genre.secondLevel }, set: { plan.setSecondLevel($0, of: genre.name) })
    }
}
