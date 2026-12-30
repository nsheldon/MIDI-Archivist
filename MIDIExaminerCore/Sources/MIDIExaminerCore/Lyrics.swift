/// The song's words, in lines and verses.
public struct Lyrics: Sendable, Equatable {
    /// The part of the words that one event in the file holds.
    public struct Syllable: Sendable, Equatable {
        public var text: String
        public var track: Int
        public var tick: Int
    }

    public typealias Line = [Syllable]

    /// Each verse is a list of lines.
    public private(set) var verses: [[Line]] = []

    /// Each paragraph is a list of lines.
    public var paragraphs: [[String]] { verses.map { $0.map { $0.map(\.text).joined() } } }

    public var text: String {
        paragraphs.map { $0.joined(separator: "\n") }.joined(separator: "\n\n")
    }

    /// Returns nil if the file has no lyrics.
    init?(_ details: SongDetails, isKaraoke: Bool) {
        if Self.hasBreaks(details.lyrics.map(\.value)) {
            assemble(details.lyrics)
        } else if !details.lyrics.isEmpty || isKaraoke {
            // Karaoke files keep the words in text events, and their lyric events may lack line breaks.
            assemble(Self.karaokeSyllables(details))
        }
        if verses.isEmpty { groupByMeasure(details) }
        if verses.isEmpty { return nil }
    }

    /// Karaoke files start a verse with "\" and a line with "/". Other files end a line with
    /// a carriage return and a verse with a line feed.
    private static func hasBreaks(_ syllables: [String]) -> Bool {
        syllables.contains { $0.hasPrefix("\\") || $0.hasPrefix("/") || $0.contains(where: \.isNewline) }
    }

    /// Text from the tracks that have line breaks, so that credits in other tracks are left out.
    private static func karaokeSyllables(_ details: SongDetails) -> [Timed<String>] {
        let texts = details.texts.filter { $0.value.kind == .text }
        let tracks = Set(texts.filter { $0.value.text.hasPrefix("\\") || $0.value.text.hasPrefix("/") }.map(\.track))
        return texts.filter { tracks.contains($0.track) && !$0.value.text.hasPrefix("@") }
            .map { Timed(track: $0.track, tick: $0.tick, value: $0.value.text) }
    }

    private mutating func assemble(_ events: [Timed<String>]) {
        var line: Line = [], lines: [Line] = []
        func isBlank(_ line: Line) -> Bool { line.allSatisfy { $0.text.allSatisfy(\.isWhitespace) } }
        func endLine() {
            if !isBlank(line) { lines.append(Self.trimmingEnd(line)) }
            line = []
        }
        func endVerse() {
            endLine()
            if !lines.isEmpty { verses.append(lines) }
            lines = []
        }
        for event in events {
            var rest = Substring(event.value)
            if rest.hasPrefix("\\") {
                endVerse()
                rest.removeFirst()
            } else if rest.hasPrefix("/") {
                endLine()
                rest.removeFirst()
            }
            var syllable = Syllable(text: "", track: event.track, tick: event.tick)
            for character in rest {
                if character.isNewline {
                    if !syllable.text.isEmpty { line.append(syllable) }
                    syllable.text = ""
                    // Many files end every line with a line feed, so only a second break ends the verse.
                    if isBlank(line) { endVerse() } else { endLine() }
                } else {
                    syllable.text.append(character)
                }
            }
            if !syllable.text.isEmpty { line.append(syllable) }
        }
        endVerse()
    }

    private static func trimmingEnd(_ line: Line) -> Line {
        var line = line
        while let last = line.last {
            let text = String(last.text.reversed().drop(while: \.isWhitespace).reversed())
            line[line.count - 1].text = text
            if !text.isEmpty { break }
            line.removeLast()
        }
        return line
    }

    /// Without line breaks, each measure becomes a line.
    private mutating func groupByMeasure(_ details: SongDetails) {
        var lines: [Line] = [], line: Line = [], current: Int?
        for lyric in details.lyrics {
            let measure = details.measures?.position(at: lyric.tick).measure
            if measure != current {
                lines.append(line)
                (line, current) = ([], measure)
            }
            if lyric.value.isEmpty { continue }
            // A hyphen or underscore continues the word.
            if let last = line.last?.text, !last.hasSuffix("-"), !last.hasSuffix("_"), !last.hasSuffix(" "),
               !lyric.value.hasPrefix(" ") {
                line[line.count - 1].text += " "
            }
            line.append(Syllable(text: lyric.value, track: lyric.track, tick: lyric.tick))
        }
        lines.append(line)
        lines = lines.map { line in
            var line = Self.trimmingEnd(line)
            while let first = line.first {
                line[0].text = String(first.text.drop(while: \.isWhitespace))
                if !line[0].text.isEmpty { break }
                line.removeFirst()
            }
            return line
        }.filter { !$0.isEmpty }
        if !lines.isEmpty { verses = [lines] }
    }
}

/// Information from a Soft Karaoke (.kar) file.
public struct Karaoke: Sendable, Equatable {
    public private(set) var version: String?
    public private(set) var titles: [String] = []
    public private(set) var languages: [String] = []
    public private(set) var info: [String] = []
    public private(set) var keywords: [String] = []
    public private(set) var warnings: [String] = []

    /// Returns nil if the file isn't in Soft Karaoke format.
    init?(_ details: SongDetails) {
        let texts = details.texts.filter { $0.value.kind == .text }.map(\.value.text.singleLine)
        let marker = "@KMIDI KARAOKE FILE"
        guard texts.contains(where: { $0.hasPrefix(marker) }) else { return nil }
        for text in texts where text.hasPrefix("@") && !text.hasPrefix(marker) {
            let value = String(text.dropFirst(2)).singleLine
            switch text.dropFirst().first {
            case "V": version = value
            case "T": titles.append(value)
            case "L": languages.append(value)
            case "I": info.append(value)
            case "K": keywords.append(value)
            case "W": warnings.append(value)
            default: break
            }
        }
    }
}
