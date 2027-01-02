import MIDIArchivistCore
import SwiftUI

struct SidebarRow: View {
    let song: Song
    let isMissing: Bool
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 4) {
            if isPlaying { symbol("speaker.wave.2.fill", "Playing") }
            Text(song.fileName).truncationMode(.middle)
                .foregroundStyle(isMissing ? .secondary : .primary)
            Spacer(minLength: 4)
            if isMissing { symbol("questionmark.folder", "This file can't be found") }
            if song.details.needsReview { symbol("flag", "Needs review") }
            if song.facts.hasWarnings { symbol("exclamationmark.triangle", "This file has warnings") }
            if song.facts.isKaraoke { symbol("music.mic", "Karaoke file") }
            if let standard = song.facts.standard {
                StandardBadge(standard: standard, isAssumed: song.facts.isStandardAssumed)
            }
        }
        .lineLimit(1)
        .help(song.fileName)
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
