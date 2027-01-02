import MIDIArchivistCore
import SwiftUI

enum DetailTab: String, CaseIterable {
    case overview = "Overview", archive = "Archive", timing = "Timing", tracks = "Tracks", programs = "Programs"
    case text = "Text", lyrics = "Lyrics", sysEx = "SysEx", statistics = "Statistics"
}

struct FileDetailView: View {
    let library: FileLibrary
    let song: Song
    let url: URL
    let loaded: FileLibrary.LoadedFile
    let translator: Translator
    @Binding var tab: DetailTab
    /// Tabs that were opened stay in the view, to keep their selection and scroll position.
    @State private var openedTabs: Set<DetailTab> = []

    private var analysis: FileAnalysis { loaded.analysis }

    var body: some View {
        VStack(spacing: 8) {
            TabBar(selection: $tab)
            ZStack {
                ForEach(DetailTab.allCases.filter { $0 == tab || openedTabs.contains($0) }, id: \.self) { item in
                    content(item)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .opacity(item == tab ? 1 : 0)
                        .disabled(item != tab)
                        .allowsHitTesting(item == tab)
                        .accessibilityHidden(item != tab)
                }
            }
        }
        .padding([.horizontal, .bottom], 12)
        .padding(.top, 8)
        .onChange(of: tab, initial: true) { openedTabs.insert(tab) }
    }

    @ViewBuilder private func content(_ tab: DetailTab) -> some View {
        switch tab {
        case .overview: OverviewTab(song: song, url: url, loaded: loaded, translator: translator)
        case .archive: ArchiveTab(library: library, songs: [song])
        case .timing: EventList(rows: EventRow.timing(analysis.details), empty: "No Timing Events",
                                 translator: translator, showsDetail: false)
        case .tracks: TracksTab(analysis: analysis, translator: translator)
        case .programs: ProgramsTab(sounds: analysis.sounds, measures: analysis.details.measures)
        case .text: EventList(rows: EventRow.texts(analysis.details), empty: "No Text", translator: translator)
        case .lyrics:
            if let lyrics = analysis.lyrics {
                SelectableText(text: lyrics.text)
            } else {
                ContentUnavailableView("No Lyrics", systemImage: "music.mic")
            }
        case .sysEx: EventList(rows: EventRow.sysEx(analysis), empty: "No SysEx or RPN Messages",
                                 translator: translator, isMonospaced: true)
        case .statistics: StatisticsTab(statistics: analysis.statistics, sounds: analysis.sounds,
                                        timing: analysis.timing)
        }
    }
}

/// Read-only text with the system's full text menu: Look Up, Translate, Services and Find.
struct SelectableText: NSViewRepresentable {
    let text: String
    var isMonospaced = false

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        let textView = scrollView.documentView as! NSTextView
        textView.isEditable = false
        textView.usesFindBar = true
        textView.textContainerInset = NSSize(width: 8, height: 8)
        textView.font = isMonospaced ? .monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
            : .systemFont(ofSize: NSFont.systemFontSize)
        textView.string = text
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        let textView = scrollView.documentView as! NSTextView
        if textView.string != text { textView.string = text }
    }
}
