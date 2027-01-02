import Foundation

/// A file that something went wrong with.
public struct ArchiveProblem: Sendable, Equatable {
    public let fileName: String
    public let message: String
}

public struct ImportReport: Sendable, Equatable {
    public enum StopReason: Sendable, Equatable { case user, error(String) }

    public var added: [Song.ID] = []
    /// Songs that were already in the library and now have another known location.
    public var merged: [Song.ID] = []
    /// Songs whose original changed since the last import. The library had no copy of the old version.
    public var updated: [Song.ID] = []
    /// Songs whose files were imported before and haven't changed.
    public var known: [Song.ID] = []
    public var problems: [ArchiveProblem] = []
    /// Why the rest of the files weren't imported, for example because the disk is full.
    public var stopReason: StopReason?

    /// Every song that the imported files belong to.
    public var songs: [Song.ID] { added + merged + updated + known }

    /// What to tell the user after an import. Nil if it went as expected.
    public func message(isFolder: Bool) -> String? {
        var lines: [String] = []
        if case .error(let reason) = stopReason { lines.append("The import stopped. \(reason)") }
        if !problems.isEmpty {
            let shown = problems.prefix(5).map { "\u{2022} \($0.fileName): \($0.message)" }
            lines.append("\(Self.count(problems.count, "file")) had a problem:\n" + shown.joined(separator: "\n"))
            if problems.count > shown.count { lines.append("And \((problems.count - shown.count).formatted()) more.") }
        }
        if isFolder || !lines.isEmpty {
            if !merged.isEmpty {
                lines.append("\(Self.count(merged.count, "file")) had the same contents as a song in the library. "
                    + "The library keeps one entry and lists every location.")
            }
            if !known.isEmpty { lines.append("\(Self.count(known.count, "file")) had been imported before.") }
            if !updated.isEmpty { lines.append("\(Self.count(updated.count, "song")) had changed and \(updated.count == 1 ? "was" : "were") updated.") }
        }
        if lines.isEmpty { return nil }
        return (["\(Self.count(added.count, "new song")) added."] + lines).joined(separator: "\n\n")
    }

    private static func count(_ count: Int, _ noun: String) -> String { "\(count.formatted()) \(noun)\(count == 1 ? "" : "s")" }
}
