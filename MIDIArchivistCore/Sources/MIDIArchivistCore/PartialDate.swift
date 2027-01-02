import Foundation

/// A year, a month or a day.
public struct PartialDate: Sendable, Hashable, Comparable, CustomStringConvertible {
    /// The year, and maybe the month and the day.
    private let parts: [Int]

    /// Reads a date such as 1996, 1996-05 or 1996-05-31.
    public init?(_ text: String) {
        guard let match = text.wholeMatch(of: /([0-9]{4})(?:[-\/.]([0-9]{1,2})(?:[-\/.]([0-9]{1,2}))?)?/), let year = Int(match.1) else { return nil }
        let parts = [year] + [match.2, match.3].compactMap { $0 }.compactMap { Int($0) }
        let components = DateComponents(year: year, month: parts.count > 1 ? parts[1] : 1, day: parts.count > 2 ? parts[2] : 1)
        guard year > 0, components.isValidDate(in: Calendar(identifier: .gregorian)) else { return nil }
        self.parts = parts
    }

    public var description: String {
        parts.enumerated().map { String(format: $0 == 0 ? "%04d" : "%02d", $1) }.joined(separator: "-")
    }

    public static func < (a: Self, b: Self) -> Bool { a.parts.lexicographicallyPrecedes(b.parts) }

    /// -1 if a date is before all of this year, month or day, 0 if it is in it, and 1 if it is after it.
    fileprivate func position(of date: [Int]) -> Int {
        let date = Array(date.prefix(parts.count))
        return date == parts ? 0 : date.lexicographicallyPrecedes(parts) ? -1 : 1
    }
}

extension FileFilter.Bounds<PartialDate> {
    /// The maximum includes its whole year, month or day.
    func contains(_ date: Date?, in calendar: Calendar) -> Bool {
        if !isSet { return true }
        guard let date else { return false }
        let found = calendar.dateComponents([.year, .month, .day], from: date), parts = [found.year!, found.month!, found.day!]
        return minimum.map { $0.position(of: parts) >= 0 } ?? true && maximum.map { $0.position(of: parts) <= 0 } ?? true
    }
}
