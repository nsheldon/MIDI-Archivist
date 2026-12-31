import MIDIArchivistCore
import SwiftUI

/// The part of a Sound Canvas display that songs can draw on.
struct SoundCanvasView: View {
    let player: Player
    let display: SoundCanvasDisplay
    let activity: SignalActivity

    private static let ink = Color(red: 0.16, green: 0.08, blue: 0.02)

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 15, paused: !player.state.isPlaying)) { _ in
            let position = player.position, content = display.content(at: position)
            HStack(spacing: 14) {
                Text(content.text)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(Self.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, alignment: .leading)
                dots(content.picture ?? bars(at: position))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Color(red: 0.98, green: 0.62, blue: 0.20), in: .rect(cornerRadius: 6))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Sound Canvas display")
            .accessibilityValue(content.text)
        }
        .frame(maxWidth: 400)
    }

    private func dots(_ rows: [UInt16]) -> some View {
        Canvas { context, size in
            let width = size.width / 16, height = size.height / 16
            var lit = Path(), unlit = Path()
            for row in 0..<16 {
                for column in 0..<16 {
                    let dot = CGRect(x: Double(column) * width, y: Double(row) * height, width: width - 1, height: height - 1)
                    if rows[row] >> (15 - column) & 1 == 1 { lit.addRect(dot) } else { unlit.addRect(dot) }
                }
            }
            context.fill(unlit, with: .color(Self.ink.opacity(0.07)))
            context.fill(lit, with: .color(Self.ink))
        }
        .frame(width: 96, height: 64)
    }

    /// The level of each channel, which the module shows when there is no picture.
    private func bars(at position: Double) -> [UInt16] {
        var rows = [UInt16](repeating: 0, count: 16)
        // The lowest dots are always on.
        rows[15] = .max
        guard player.state.isPlaying else { return rows }
        for channel in 1...16 {
            let height = Int(activity.level(channel: channel, at: position, mix: player.mix) * 15)
            for row in 0..<height { rows[14 - row] |= 1 << (16 - channel) }
        }
        return rows
    }
}

/// Lights up while a track or channel sends MIDI. It is gray for one that isn't heard.
struct SignalLight: View {
    enum Source {
        case track(Int)
        /// Counts from 1.
        case channel(Int)
        case sysEx
    }

    let player: Player
    let activity: SignalActivity
    let source: Source

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 15, paused: !player.state.isPlaying)) { _ in
            let signal = player.state.isPlaying ? signal(at: player.position) : (0, true)
            Circle()
                .fill(.quaternary)
                .overlay { Circle().fill(signal.1 ? Color.green : .gray).opacity(signal.0) }
                .frame(width: 9, height: 9)
        }
        .help("Lights up when MIDI is sent. It is gray if this is muted or turned off.")
        .accessibilityHidden(true)
    }

    private func signal(at position: Double) -> (level: Double, isSent: Bool) {
        switch source {
        case .track(let track): activity.signal(track: track, at: position, mix: player.mix)
        case .channel(let channel): activity.signal(channel: channel, at: position, mix: player.mix)
        case .sysEx: activity.signal(channel: nil, at: position, mix: player.mix)
        }
    }
}
