import MIDIArchivistCore
import SwiftUI

/// Lyrics with the time of each syllable.
struct KaraokeTimeline {
    struct Syllable {
        let text: String
        let time: Double
    }

    struct Line: Identifiable {
        let id: Int
        /// Syllables grouped by word, so that a line doesn't break inside one.
        let words: [[(index: Int, syllable: Syllable)]]
        let startsVerse: Bool
    }

    /// Where the singer is.
    struct Cursor: Equatable {
        /// The line being sung, or the next one during a long pause.
        var line: Int
        /// The syllable being sung.
        var syllable: Int?
        /// The start and end of a long pause, such as an instrumental part.
        var pause: ClosedRange<Double>?
    }

    /// How long a syllable stays marked if nothing follows it.
    private static let longestSyllable = 4.0
    /// Shorter pauses aren't shown.
    private static let shortestPause = 3.0

    let lines: [Line]
    /// In playing order. Files with several lyric tracks have the lines of each track together.
    private let cues: [(time: Double, line: Int, syllable: Int)]

    init(_ lyrics: Lyrics, _ sequence: PlaybackSequence) {
        var lines: [Line] = [], cues: [(time: Double, line: Int, syllable: Int)] = []
        for verse in lyrics.verses {
            for (number, line) in verse.enumerated() {
                var words: [[(index: Int, syllable: Syllable)]] = [], isNewWord = true
                for (index, syllable) in line.enumerated() {
                    let time = sequence.time(of: syllable)
                    // Chinese and Japanese don't put spaces between words.
                    let isIdeographic = syllable.text.unicodeScalars.contains { $0.value >= 0x2E80 }
                    if isNewWord || isIdeographic || syllable.text.first?.isWhitespace == true { words.append([]) }
                    words[words.count - 1].append((index, Syllable(text: syllable.text, time: time)))
                    isNewWord = isIdeographic || syllable.text.last?.isWhitespace == true
                    if !syllable.text.allSatisfy(\.isWhitespace) { cues.append((time, lines.count, index)) }
                }
                lines.append(Line(id: lines.count, words: words, startsVerse: number == 0 && !lines.isEmpty))
            }
        }
        self.lines = lines
        self.cues = cues.enumerated().sorted { ($0.element.time, $0.offset) < ($1.element.time, $1.offset) }.map(\.element)
    }

    /// Nil if the first syllable is about to come.
    func cursor(at position: Double) -> Cursor? {
        var low = 0, high = cues.count
        while low < high {
            let middle = (low + high) / 2
            if cues[middle].time <= position { low = middle + 1 } else { high = middle }
        }
        if low < cues.count {
            let start = low == 0 ? 0 : cues[low - 1].time + Self.longestSyllable, end = cues[low].time
            if position >= start, end - start >= Self.shortestPause { return Cursor(line: cues[low].line, pause: start...end) }
        }
        guard low > 0 else { return nil }
        // Some files have the same words twice. Follow the first copy.
        var index = low - 1
        while index > 0, cues[index - 1].time == cues[index].time, cues[index - 1].line != cues[index].line { index -= 1 }
        let cue = cues[index]
        return Cursor(line: cue.line, syllable: position - cue.time < Self.longestSyllable ? cue.syllable : nil)
    }
}

/// Shows all the words, and marks each syllable while it is sung.
struct KaraokeView: View {
    let player: Player
    let song: Player.Song
    let timeline: KaraokeTimeline

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: !player.state.isPlaying)) { _ in
            // The words are drawn again only when the cursor moves.
            Words(player: player, url: song.url, timeline: timeline,
                  cursor: player.state.isPlaying || player.position > 0 ? timeline.cursor(at: player.position) : nil)
                .equatable()
        }
    }

    private struct Words: View, @MainActor Equatable {
        let player: Player
        let url: URL
        let timeline: KaraokeTimeline
        let cursor: KaraokeTimeline.Cursor?

        static func == (a: Words, b: Words) -> Bool { a.url == b.url && a.cursor == b.cursor }

        var body: some View {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(timeline.lines) { line in
                            let cursor = cursor?.line == line.id ? cursor : nil
                            VStack(spacing: 8) {
                                if let pause = cursor?.pause { PauseDots(player: player, pause: pause) }
                                LineView(line: line, cursor: cursor?.pause == nil ? cursor : nil)
                            }
                            .padding(.top, line.startsVerse ? 18 : 0)
                            .id(line.id)
                        }
                    }
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: cursor?.line) { _, line in
                    withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo(line ?? 0, anchor: .center) }
                }
                .onChange(of: url) { proxy.scrollTo(0, anchor: .center) }
            }
        }
    }

    /// Three dots that light up one by one until the singing goes on.
    private struct PauseDots: View {
        let player: Player
        let pause: ClosedRange<Double>
        @Environment(\.accessibilityReduceMotion) private var reducesMotion

        var body: some View {
            TimelineView(.animation(minimumInterval: 1 / 30, paused: !player.state.isPlaying)) { _ in
                let elapsed = player.position - pause.lowerBound
                let progress = elapsed / (pause.upperBound - pause.lowerBound) * 3
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { dot in
                        // The dots swell one after another.
                        let swell = reducesMotion ? 0 : max(0, sin(elapsed * 4 - Double(dot) * 0.8))
                        Circle()
                            .fill(.tint)
                            .opacity(0.35 + 0.65 * min(max(progress - Double(dot), 0), 1))
                            .frame(width: 9, height: 9)
                            .scaleEffect(1 + 0.35 * swell)
                    }
                }
            }
            .frame(height: 16)
            .accessibilityLabel("Instrumental")
        }
    }

    private struct LineView: View {
        let line: KaraokeTimeline.Line
        /// Nil unless this line is being sung.
        let cursor: KaraokeTimeline.Cursor?

        var body: some View {
            WrappingLayout {
                ForEach(line.words.indices, id: \.self) { word in
                    HStack(spacing: 0) {
                        ForEach(line.words[word], id: \.index) { item in
                            // A fixed-width space keeps its width at the end of a text.
                            Text(item.syllable.text.replacing(" ", with: "\u{00A0}"))
                                .overlay(alignment: .bottomLeading) {
                                    if cursor?.syllable == item.index {
                                        // Only under the letters, not the space after them.
                                        Text(item.syllable.text.trimmingCharacters(in: .whitespaces))
                                            .hidden()
                                            .overlay(alignment: .bottom) {
                                                Capsule().fill(.tint).frame(height: 3).offset(y: 3)
                                            }
                                    }
                                }
                        }
                    }
                }
            }
            .font(.title2)
            .foregroundStyle(cursor == nil ? .secondary : .primary)
            .padding(.horizontal, 16)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(line.words.joined().map(\.syllable.text).joined())
        }
    }
}

/// Puts views side by side in centered rows.
private struct WrappingLayout: Layout {
    private static let rowSpacing = 6.0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews, width: proposal.width ?? .infinity)
        return CGSize(width: rows.map(\.width).max() ?? 0,
                      height: rows.map(\.height).reduce(0, +) + Self.rowSpacing * Double(max(rows.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews, width: bounds.width) {
            var x = bounds.midX - row.width / 2
            for index in row.items {
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += subviews[index].sizeThatFits(.unspecified).width
            }
            y += row.height + Self.rowSpacing
        }
    }

    private func rows(_ subviews: Subviews, width: Double) -> [(items: [Int], width: Double, height: Double)] {
        var rows: [(items: [Int], width: Double, height: Double)] = []
        for index in subviews.indices {
            let size = subviews[index].sizeThatFits(.unspecified)
            // Allow for rounding, so that a line that just fits stays in one row.
            if rows.isEmpty || rows[rows.count - 1].width + size.width > width + 0.5 { rows.append(([], 0, 0)) }
            rows[rows.count - 1].items.append(index)
            rows[rows.count - 1].width += size.width
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
        }
        return rows
    }
}
