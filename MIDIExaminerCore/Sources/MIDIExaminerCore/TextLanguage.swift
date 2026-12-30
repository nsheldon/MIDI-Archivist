import NaturalLanguage

/// Finds text that the user may want translated.
public enum TextLanguage {
    /// Groups the texts that aren't in the reader's language by language, such as "ja".
    ///
    /// Pass all the text of one file together: a title in Chinese characters is Japanese if other text has kana.
    public static func foreignTexts(in texts: some Sequence<String>, reader: String) -> [String: [String]] {
        let texts = Set(texts), hasKana = texts.contains { $0.unicodeScalars.contains(where: isKana) }
        var result: [String: [String]] = [:]
        for text in texts {
            guard let language = language(of: text, hasKana: hasKana),
                  language.prefix(2) != reader.prefix(2) else { continue }
            result[language, default: []].append(text)
        }
        return result.mapValues { $0.sorted() }
    }

    private static func language(of text: String, hasKana: Bool) -> String? {
        var ideographs = 0, latin = 0, other = 0
        for scalar in text.unicodeScalars where scalar.properties.isAlphabetic {
            if isKana(scalar) { return "ja" }
            switch scalar.value {
            case 0xAC00...0xD7A3: return "ko"
            case 0x3400...0x9FFF, 0xF900...0xFAFF: ideographs += 1
            case 0..<0x250, 0x1E00...0x1EFF, 0xFF21...0xFF5A: latin += 1
            default: other += 1
            }
        }
        // A lone ideograph between Latin letters is more likely a wrongly read accent.
        if ideographs > 1 || (ideographs == 1 && latin == 0) {
            if hasKana { return "ja" }
            let recognizer = NLLanguageRecognizer()
            recognizer.languageConstraints = [.japanese, .simplifiedChinese, .traditionalChinese]
            // MIDI files with Chinese characters are mostly Japanese.
            recognizer.languageHints = [.japanese: 0.8, .simplifiedChinese: 0.1, .traditionalChinese: 0.1]
            recognizer.processString(text)
            return recognizer.dominantLanguage?.rawValue ?? "ja"
        }
        let recognizer = NLLanguageRecognizer()
        if other > 1 {
            recognizer.processString(text)
            return recognizer.dominantLanguage?.rawValue
        }
        // Short names such as "Piano" look the same in many languages, and abbreviations mislead the recognizer.
        let words = text.split { !$0.isLetter && $0 != "'" }.filter { $0.count > 1 && $0 != $0.uppercased() }
        guard words.count >= 3 else { return nil }
        recognizer.processString(text)
        return recognizer.languageHypotheses(withMaximum: 1).first { $0.value >= 0.92 }?.key.rawValue
    }

    /// Includes half-width katakana.
    private static func isKana(_ scalar: Unicode.Scalar) -> Bool {
        0x3041...0x30FF ~= scalar.value && scalar.value != 0x30FB || 0xFF66...0xFF9D ~= scalar.value
    }
}
