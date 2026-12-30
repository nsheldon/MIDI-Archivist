import MIDIExaminerCore
import SwiftUI

struct SidebarRow: View {
    let row: FileLibrary.Row
    let state: FileLibrary.LoadState?

    var body: some View {
        HStack(spacing: 4) {
            Text(row.url.lastPathComponent)
                .fontWeight(row.isFolder ? .semibold : nil)
                .foregroundStyle(row.isFolder ? .secondary : .primary)
                .truncationMode(.middle)
            Spacer(minLength: 4)
            switch state {
            case .loaded(let loaded): badges(loaded.analysis)
            case .failed: symbol("xmark.octagon", "This file can't be opened")
            case nil: EmptyView()
            }
        }
        .lineLimit(1)
        .padding(.leading, CGFloat(row.depth) * 14)
        .help(row.url.lastPathComponent)
        .selectionDisabled(row.isFolder)
    }

    @ViewBuilder private func badges(_ analysis: FileAnalysis) -> some View {
        if !analysis.warnings.isEmpty { symbol("exclamationmark.triangle", "This file has warnings") }
        if analysis.karaoke != nil { symbol("music.mic", "Karaoke file") }
        if let standard = analysis.sounds.standard {
            StandardBadge(standard: standard, isAssumed: analysis.sounds.basis.isAssumed)
        }
    }

    private func symbol(_ name: String, _ label: String) -> some View {
        Image(systemName: name)
            .imageScale(.small)
            .foregroundStyle(.secondary)
            .help(label)
            .accessibilityLabel(label)
    }
}

struct StandardBadge: View {
    let standard: MIDIStandard
    let isAssumed: Bool

    var body: some View {
        Text(standard.rawValue + (isAssumed ? "?" : ""))
            .font(.caption2.bold())
            .foregroundStyle(standard == .xg ? .white : .black)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(color, in: .capsule)
            .fixedSize()
            .help(isAssumed ? "\(standard.rawValue), assumed from the file's contents" : standard.rawValue)
    }

    private var color: Color {
        switch standard {
        case .gm: Color(red: 0.13, green: 0.55, blue: 0.13)
        case .gm2: Color(red: 0.24, green: 0.67, blue: 0.24)
        case .gs: Color(red: 0.95, green: 0.40, blue: 0.13)
        case .xg: Color(red: 0.29, green: 0.15, blue: 0.53)
        }
    }
}

extension SoundAnalysis.Basis {
    var isAssumed: Bool {
        if case .assumed = self { true } else { false }
    }
}
