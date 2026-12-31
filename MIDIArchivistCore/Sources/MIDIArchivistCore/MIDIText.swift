import Foundation

/// Decodes text in MIDI files, which don't say which encoding they use.
public enum MIDIText {
    /// Tries ASCII, UTF-8, Japanese and DOS encodings, then falls back to Latin-1.
    /// Control characters other than tab, line feed and carriage return are removed.
    public static func decode(_ bytes: [UInt8]) -> String {
        sanitize(rawText(bytes))
    }

    private static func rawText(_ bytes: [UInt8]) -> String {
        let latin1 = String(String.UnicodeScalarView(bytes.map { Unicode.Scalar($0) }))
        if bytes.allSatisfy({ $0 < 0x80 }) { return latin1 }
        if let utf8 = String(bytes: bytes, encoding: .utf8) { return utf8 }
        if let japanese = japanese(bytes, skippingErrors: false) { return japanese }
        if let dos = dosLatin(bytes) { return dos }
        // A fixed-width field can cut a two-byte character in half.
        return japanese(bytes, skippingErrors: true) ?? latin1
    }

    /// Shift-JIS needs two Japanese characters to count, because a European letter and the
    /// character after it can look like one.
    private static func japanese(_ bytes: [UInt8], skippingErrors: Bool) -> String? {
        if let katakana = halfWidthKatakana(bytes) { return katakana }
        for (encoding, minimum) in [(shiftJIS, 2), (.japaneseEUC, 1)] {
            if let text = decodeMultibyte(bytes, encoding, skippingErrors: skippingErrors),
               text.unicodeScalars.lazy.filter(isJapanese).prefix(minimum).count == minimum {
                return text
            }
        }
        return nil
    }

    /// Text in half-width katakana, which is also valid EUC but reads there as random Chinese characters.
    private static func halfWidthKatakana(_ bytes: [UInt8]) -> String? {
        let special = bytes.filter { $0 >= 0x80 }
        // Look for a word of three different letters, because these bytes are symbols and accents in other encodings.
        guard special.allSatisfy({ 0xA1...0xDF ~= $0 }),
              bytes.split(whereSeparator: { !(0xA6...0xDF ~= $0) }).contains(where: { Set($0).count >= 3 }),
              // Real EUC text nearly always has kana, which start with these bytes.
              decodeMultibyte(bytes, .japaneseEUC, skippingErrors: false)?.unicodeScalars
                  .contains(where: { 0x3041...0x30FA ~= $0.value }) != true else { return nil }
        return decodeMultibyte(bytes, shiftJIS, skippingErrors: false)
    }

    private static func dosLatin(_ bytes: [UInt8]) -> String? {
        guard let text = String(data: Data(bytes), encoding: dosLatinUS) else { return nil }
        // Accept it only if every special character is an accented letter.
        let isEuropean = text.unicodeScalars.allSatisfy { $0.value <= 0x7E || 0xC0...0x24F ~= $0.value }
        return isEuropean ? text : nil
    }

    /// Half-width katakana doesn't count, because those bytes are symbols such as © in Latin-1.
    private static func isJapanese(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x3040...0x30FF, 0x31F0...0x31FF, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xF900...0xFAFF,
             0xFF01...0xFF60, 0xFFE0...0xFFE6: true
        default: false
        }
    }

    /// Decodes one character at a time, so that a bad byte can be skipped or reported.
    private static func decodeMultibyte(_ bytes: [UInt8], _ encoding: String.Encoding, skippingErrors: Bool) -> String? {
        var text = "", index = 0
        while index < bytes.count {
            if bytes[index] < 0x80 {
                text.unicodeScalars.append(Unicode.Scalar(bytes[index]))
                index += 1
                continue
            }
            let match = (1...3).lazy.compactMap { length -> (String, Int)? in
                guard index + length <= bytes.count,
                      // The system's EUC decoder accepts ASCII as a second byte, which isn't valid.
                      encoding != .japaneseEUC || bytes[index..<index + length].allSatisfy({ $0 >= 0x80 }),
                      let character = String(data: Data(bytes[index..<index + length]), encoding: encoding),
                      !character.isEmpty, !character.unicodeScalars.contains("\u{FFFD}") else { return nil }
                return (character, length)
            }.first
            if let (character, length) = match {
                text += character
                index += length
            } else if skippingErrors {
                index += 1
            } else {
                return nil
            }
        }
        return text
    }

    private static func sanitize(_ text: String) -> String {
        var result = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x09, 0x0A, 0x0D, 0x20...0x7E, 0xA0...: result.append(scalar)
            default: break
            }
        }
        return String(result)
    }

    private static let shiftJIS = encoding(.dosJapanese)
    private static let dosLatinUS = encoding(.dosLatinUS)

    private static func encoding(_ encoding: CFStringEncodings) -> String.Encoding {
        String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(encoding.rawValue)))
    }
}

extension String {
    /// The text on one line, for lists and labels.
    public var singleLine: String {
        split(whereSeparator: \.isNewline).joined(separator: " ").trimmingCharacters(in: .whitespaces)
    }
}
