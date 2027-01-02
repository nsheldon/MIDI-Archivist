import Foundation

/// A filter rule for a detail or the notes of a song.
public struct DetailRule: Sendable, Equatable, Identifiable {
    public enum Subject: Sendable, Hashable {
        case detail(DetailField)
        case notes

        public static let allCases = DetailField.allCases.map(Subject.detail) + [.notes]
    }

    public enum Condition: Sendable, CaseIterable {
        case contains, excludes
        /// For a field with several names, one of them is enough.
        case equals
        case isEmpty, isNotEmpty

        public var needsText: Bool { self != .isEmpty && self != .isNotEmpty }
    }

    public let id = UUID()
    public var subject: Subject
    public var condition: Condition
    public var text: String

    public init(_ subject: Subject, _ condition: Condition = .contains, _ text: String = "") {
        (self.subject, self.condition, self.text) = (subject, condition, text)
    }

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// A rule without the text that it needs matches every song.
    public var isComplete: Bool { !condition.needsText || !trimmed.isEmpty }

    func matches(_ song: Song) -> Bool {
        guard isComplete else { return true }
        let values = switch subject {
        case .detail(let field): field.values(of: song)
        case .notes: [song.notes].filter { !$0.isEmpty }
        }
        let text = trimmed
        return switch condition {
        case .contains: values.contains { $0.hasText(text) }
        case .excludes: !values.contains { $0.hasText(text) }
        case .equals: values.contains { $0.nameKey == text.nameKey }
        case .isEmpty: values.isEmpty
        case .isNotEmpty: !values.isEmpty
        }
    }
}

extension String {
    /// Upper and lower case match each other.
    func hasText(_ text: String) -> Bool { range(of: text, options: .caseInsensitive) != nil }
}
