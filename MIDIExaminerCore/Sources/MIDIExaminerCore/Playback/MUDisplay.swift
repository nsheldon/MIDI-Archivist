import Foundation

/// What a song shows on a Yamaha MU module: two lines of 16 letters and a 16 x 16 dot picture, sent as XG SysEx.
public struct MUDisplay: Sendable {
    public struct Content: Sendable, Equatable {
        /// 32 ASCII codes, or nil while the module shows its level bars.
        public var letters: [UInt8]?
        /// 16 rows from the top, with the leftmost dot in the highest bit.
        public var picture: [UInt16]?

        /// The two lines as one text.
        public var text: String {
            guard let letters else { return "" }
            return [letters.prefix(16), letters.suffix(16)]
                .map { String(decoding: $0, as: UTF8.self).trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }.joined(separator: " ")
        }
    }

    /// How long a message stays, in seconds. Yamaha's manuals don't say. Songs repeat a message
    /// after up to 3 seconds to keep it on the screen.
    static let displayTime = 3.2

    public let hasPictures: Bool
    private var letters: [(time: Double, value: [UInt8]?)] = []
    private var pictures: [(time: Double, value: [UInt16]?)] = []

    /// Returns nil if the song shows nothing.
    public init?(_ sequence: PlaybackSequence) {
        var dots = [UInt8](repeating: 0, count: 48)
        for event in sequence.events {
            guard case .sysEx(let data) = event.message else { continue }
            if SysExMessage.isReset(data) {
                letters.append((event.time, nil))
                pictures.append((event.time, nil))
                continue
            }
            // 43 1n 4C address (3 bytes) values
            guard data.count > 6, data[0] == 0x43, data[1] >> 4 == 1, data[2] == 0x4C, data[4] == 0 else { continue }
            let start = Int(data[5]), values = data[6...]
            switch data[3] {
            case 6 where start < 32:
                // Every message replaces the whole text, so songs can move a word by changing its address.
                let text = values.prefix(32 - start).map { 0x20...0x7E ~= $0 ? $0 : 0x20 }
                let before = [UInt8](repeating: 0x20, count: start)
                letters.append((event.time, before + text + [UInt8](repeating: 0x20, count: 32 - start - text.count)))
            case 7 where start < 48:
                // Other dots stay as they were.
                for (index, value) in zip(start..<48, values) { dots[index] = value }
                pictures.append((event.time, Self.rows(dots)))
            default: continue
            }
        }
        hasPictures = pictures.contains { $0.value != nil }
        guard hasPictures || letters.contains(where: { $0.value?.contains { $0 != 0x20 } ?? false }) else { return nil }
    }

    /// What the display shows at a time in seconds.
    public func content(at position: Double) -> Content {
        func current<T>(_ items: [(time: Double, value: T?)]) -> T? {
            SignalActivity.last(items, at: position, \.time).flatMap { position < $0.time + Self.displayTime ? $0.value : nil }
        }
        return Content(letters: current(letters), picture: current(pictures))
    }

    /// Each byte has seven dots, and each group of 16 bytes is a column. The last column is two dots wide.
    private static func rows(_ dots: [UInt8]) -> [UInt16] {
        (0..<16).map { row in
            let columns = (0..<3).map { UInt16(dots[row + 16 * $0] & 0x7F) }
            return columns[0] << 9 | columns[1] << 2 | columns[2] >> 5
        }
    }
}
