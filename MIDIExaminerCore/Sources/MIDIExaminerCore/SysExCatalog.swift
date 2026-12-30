import Foundation

/// Names for SysEx messages and for registered and non-registered parameters.
struct SysExCatalog: Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case maker, model, universal, gs, xg, rpn
        case nrpnGS = "nrpn-gs", nrpnXG = "nrpn-xg"
    }

    private struct Entry: Sendable {
        /// Each byte has a mask, which is 0 for the hex digits that can be anything.
        let bytes: [(value: UInt8, mask: UInt8)]
        let name: String

        func matches(_ data: ArraySlice<UInt8>) -> Bool {
            data.count >= bytes.count && zip(data, bytes).allSatisfy { $0 & $1.mask == $1.value }
        }
    }

    static let shared = SysExCatalog()

    /// Grouped by first byte, with the most specific entries first.
    private var entries: [Kind: [UInt8: [Entry]]] = [:]

    private init() {
        guard let url = Bundle.module.url(forResource: "SysExNames", withExtension: "tsv"),
              let text = try? String(contentsOf: url, encoding: .utf8) else {
            fatalError("SysExNames.tsv is missing from the app")
        }
        for line in text.split(separator: "\n") where !line.hasPrefix("#") {
            let fields = line.split(separator: "\t")
            let bytes = fields[1].split(separator: " ").map { digits in
                (value: UInt8(digits.replacing("*", with: "0"), radix: 16)!,
                 mask: digits.reduce(UInt8(0)) { $0 << 4 | ($1 == "*" ? 0 : 0xF) })
            }
            // A wildcard in the first byte covers up to 16 groups.
            for first in UInt8(0)...127 where first & bytes[0].mask == bytes[0].value {
                entries[Kind(rawValue: String(fields[0]))!, default: [:]][first, default: []]
                    .append(Entry(bytes: bytes, name: String(fields[2])))
            }
        }
        func specificity(_ entry: Entry) -> Int { entry.bytes.reduce(0) { $0 + $1.mask.nonzeroBitCount } }
        for (kind, groups) in entries {
            entries[kind] = groups.mapValues { $0.sorted { specificity($0) > specificity($1) } }
        }
    }

    /// The most specific name for data that starts with a known pattern.
    func name(_ kind: Kind, _ data: ArraySlice<UInt8>) -> String? {
        data.first.flatMap { entries[kind]?[$0]?.first { $0.matches(data) }?.name }
    }

    func name(_ kind: Kind, _ data: [UInt8]) -> String? { name(kind, data[...]) }
}
