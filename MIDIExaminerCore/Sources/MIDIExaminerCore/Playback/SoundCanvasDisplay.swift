import Foundation

/// What a song shows on a Roland Sound Canvas: text and 16 x 16 dot pictures sent as SysEx.
public struct SoundCanvasDisplay: Sendable {
    public struct Content: Sendable, Equatable {
        public var text = ""
        /// 16 rows from the top, with the leftmost dot in the highest bit. Nil while the module shows its level bars.
        public var picture: [UInt16]?
    }

    private struct Frame {
        var time: Double
        var message: String?
        /// The GS Patch Name, which the module shows when there is no message.
        var patchName: String?
        var picture: [UInt16]?
        var pictureStart = 0.0
        /// How long a picture stays, in seconds. The module's default is 2.88.
        var pictureLength = 6 * Self.timeUnit

        static let timeUnit = 0.48
    }

    private var frames: [Frame] = []

    /// Returns nil if the song shows nothing.
    public init?(_ sequence: PlaybackSequence) {
        var frame = Frame(time: 0), letters: [UInt8] = []
        var pages = [[UInt8]](repeating: [UInt8](repeating: 0, count: 64), count: 10)
        for event in sequence.events {
            guard case .sysEx(let data) = event.message else { continue }
            frame.time = event.time
            if SysExMessage.isReset(data) {
                frame.patchName = nil
                frames.append(frame)
                continue
            }
            // 41 device model 12 address (3 bytes) values checksum
            guard data.count > 8, data[0] == 0x41, data[3] == 0x12 else { continue }
            let values = data[7..<data.count - 1]
            switch (data[2], data[4], data[5]) {
            case (0x42, 0x40, 0x01) where data[6] == 0:
                frame.patchName = Self.text(values.prefix(16))
            case (0x45, 0x10, _):
                for (offset, value) in values.enumerated() {
                    let address = Int(data[5]) << 7 + Int(data[6]) + offset
                    switch (address >> 7, address & 0x7F) {
                    case (0, let index) where index < 32:
                        // A message from the first letter on replaces the old one.
                        if index == 0 { letters = [] }
                        while letters.count <= index { letters.append(0x20) }
                        letters[index] = value
                        frame.message = Self.text(letters[...])
                    case (let block, let index) where 1...5 ~= block:
                        let page = (block - 1) * 2 + index / 64
                        pages[page][index % 64] = value
                        // Only the first page is shown as soon as it arrives.
                        if page == 0 { (frame.picture, frame.pictureStart) = (Self.rows(pages[0]), event.time) }
                    case (0x20, 0) where value <= 10:
                        frame.picture = value == 0 ? nil : Self.rows(pages[Int(value) - 1])
                        frame.pictureStart = event.time
                    case (0x20, 1): frame.pictureLength = Double(value & 0x0F) * Frame.timeUnit
                    default: break
                    }
                }
            default: continue
            }
            frames.append(frame)
        }
        guard frames.contains(where: { $0.picture != nil || !($0.message ?? $0.patchName ?? "").isEmpty }) else { return nil }
    }

    /// What the display shows at a time in seconds.
    public func content(at position: Double) -> Content {
        var low = 0, high = frames.count
        while low < high {
            let middle = (low + high) / 2
            if frames[middle].time <= position { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return Content() }
        let frame = frames[low - 1]
        return Content(text: frame.message ?? frame.patchName ?? "",
                       picture: position < frame.pictureStart + frame.pictureLength ? frame.picture : nil)
    }

    private static func text(_ letters: ArraySlice<UInt8>) -> String {
        String(decoding: letters.map { 0x20...0x7E ~= $0 ? $0 : 0x20 }, as: UTF8.self).trimmingCharacters(in: .whitespaces)
    }

    /// Each byte has five dots, and each group of 16 bytes is a column. The last column is one dot wide.
    private static func rows(_ page: [UInt8]) -> [UInt16] {
        (0..<16).map { row in
            let columns = (0..<4).map { UInt16(page[row + 16 * $0] & 0x1F) }
            return columns[0] << 11 | columns[1] << 6 | columns[2] << 1 | columns[3] >> 4
        }
    }
}
