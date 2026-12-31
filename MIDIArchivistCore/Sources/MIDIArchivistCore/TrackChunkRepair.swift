/// Fixes two kinds of damage seen in real files:
///
/// 1. Bytes after the End of Track marker (e.g. The 7th Guest). They are
///    removed and the chunk length is corrected.
/// 2. A track whose declared length runs past the end of the file (e.g. Doom
///    E3M5). It is cut at its last End of Track marker, or dropped if it has
///    none, and the header's track count is corrected.
enum TrackChunkRepair {
    private static let endOfTrack: [UInt8] = [0xFF, 0x2F, 0x00]

    /// Returns a corrected copy, or nil if there was nothing to correct.
    static func patch(_ bytes: [UInt8]) -> [UInt8]? {
        guard bytes.count >= 14, bytes.starts(with: Array("MThd".utf8)) else { return nil }

        var position = 8 + bigEndian(bytes[4..<8])
        guard position <= bytes.count else { return nil }

        var output = Array(bytes[..<position])
        var trackCount = 0
        var changed = false

        while position + 8 <= bytes.count, Array(bytes[position..<position + 4]) == Array("MTrk".utf8) {
            let start = position + 8
            let declaredEnd = start + bigEndian(bytes[position + 4..<start])
            let isTruncated = declaredEnd > bytes.count
            let chunk = bytes[start..<min(declaredEnd, bytes.count)]
            let trimmedEnd = endOfLastMarker(in: chunk)

            if isTruncated {
                if let trimmedEnd {
                    appendTrack(bytes[start..<trimmedEnd], to: &output)
                    trackCount += 1
                }
                output[10] = UInt8(truncatingIfNeeded: trackCount >> 8)
                output[11] = UInt8(truncatingIfNeeded: trackCount)
                return output
            }

            let end = trimmedEnd ?? declaredEnd
            if end < declaredEnd { changed = true }
            appendTrack(bytes[start..<end], to: &output)
            trackCount += 1
            position = declaredEnd
        }

        guard changed else { return nil }
        return output + bytes[position...]
    }

    private static func appendTrack(_ body: ArraySlice<UInt8>, to output: inout [UInt8]) {
        output += Array("MTrk".utf8)
        output += [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: body.count >> $0) }
        output += body
    }

    private static func endOfLastMarker(in chunk: ArraySlice<UInt8>) -> Int? {
        var index = chunk.endIndex - endOfTrack.count
        while index >= chunk.startIndex {
            if chunk[index] == endOfTrack[0], chunk[index + 1] == endOfTrack[1], chunk[index + 2] == endOfTrack[2] {
                return index + endOfTrack.count
            }
            index -= 1
        }
        return nil
    }

    private static func bigEndian(_ bytes: ArraySlice<UInt8>) -> Int {
        bytes.reduce(0) { $0 << 8 | Int($1) }
    }
}
