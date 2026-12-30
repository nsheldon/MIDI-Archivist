/// The song's words, in lines and verses.
public struct Lyrics: Sendable, Equatable {
    /// Each paragraph is a list of lines.
    public private(set) var paragraphs: [[String]] = []

    public var text: String {
        paragraphs.map { $0.joined(separator: "\n") }.joined(separator: "\n\n")
    }

    /// Returns nil if the file has no lyrics.
    init?(_ details: SongDetails, isKaraoke: Bool) {
        let lyrics = details.lyrics.map(\.value)
        if Self.hasBreaks(lyrics) {
            assemble(lyrics)
        } else if !lyrics.isEmpty || isKaraoke {
            // Karaoke files keep the words in text events, and their lyric events may lack line breaks.
            assemble(Self.karaokeSyllables(details))
        }
        if paragraphs.isEmpty { groupByMeasure(details) }
        if paragraphs.isEmpty { return nil }
    }

    /// Karaoke files start a verse with "\" and a line with "/". Other files end a line with
    /// a carriage return and a verse with a line feed.
    private static func hasBreaks(_ syllables: [String]) -> Bool {
        syllables.contains { $0.hasPrefix("\\") || $0.hasPrefix("/") || $0.contains(where: \.isNewline) }
    }

    /// Text from the tracks that have line breaks, so that credits in other tracks are left out.
    private static func karaokeSyllables(_ details: SongDetails) -> [String] {
        let texts = details.texts.filter { $0.value.kind == .text }
        let tracks = Set(texts.filter { $0.value.text.hasPrefix("\\") || $0.value.text.hasPrefix("/") }.map(\.track))
        return texts.filter { tracks.contains($0.track) && !$0.value.text.hasPrefix("@") }.map(\.value.text)
    }

    private mutating func assemble(_ syllables: [String]) {
        var line = "", lines: [String] = []
        func trimmed(_ text: String) -> String { String(text.reversed().drop(while: \.isWhitespace).reversed()) }
        func endLine() {
            if !line.allSatisfy(\.isWhitespace) { lines.append(trimmed(line)) }
            line = ""
        }
        func endParagraph() {
            endLine()
            if !lines.isEmpty { paragraphs.append(lines) }
            lines = []
        }
        for syllable in syllables {
            var rest = Substring(syllable)
            if rest.hasPrefix("\\") {
                endParagraph()
                rest.removeFirst()
            } else if rest.hasPrefix("/") {
                endLine()
                rest.removeFirst()
            }
            for character in rest {
                switch character {
                // Many files end every line with a line feed, so only a second break ends the verse.
                case _ where character.isNewline:
                    if line.allSatisfy(\.isWhitespace) { endParagraph() } else { endLine() }
                default: line.append(character)
                }
            }
        }
        endParagraph()
    }

    /// Without line breaks, each measure becomes a line.
    private mutating func groupByMeasure(_ details: SongDetails) {
        var lines: [String] = [], line = "", current: Int?
        for lyric in details.lyrics {
            let measure = details.measures?.position(at: lyric.tick).measure
            if measure != current {
                lines.append(line)
                (line, current) = ("", measure)
            }
            // A hyphen or underscore continues the word.
            let joins = line.isEmpty || line.hasSuffix("-") || line.hasSuffix("_") || line.hasSuffix(" ")
                || lyric.value.hasPrefix(" ")
            line += (joins ? "" : " ") + lyric.value
        }
        lines.append(line)
        lines = lines.map(\.singleLine).filter { !$0.isEmpty }
        if !lines.isEmpty { paragraphs = [lines] }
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
