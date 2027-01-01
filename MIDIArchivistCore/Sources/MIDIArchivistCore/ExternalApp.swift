import Foundation

/// Another app that can be chosen to open files.
public struct ExternalApp: Sendable, Hashable, Codable, Identifiable {
    /// Nil if the app has none, or if the sandbox doesn't let it be read.
    public let bundleID: String?
    public let path: String

    public var id: String { bundleID ?? path }
    public var name: String { URL(filePath: path).deletingPathExtension().lastPathComponent }

    /// Returns nil if the URL isn't an app.
    public init?(_ url: URL) {
        guard url.pathExtension.lowercased() == "app" else { return nil }
        bundleID = Bundle(url: url)?.bundleIdentifier
        path = url.standardizedFileURL.path(percentEncoded: false).trimmingSuffix("/")
    }

    /// Whether these are copies of one app. The names are compared if an ID can't be read.
    public func isSame(as other: ExternalApp) -> Bool {
        if let bundleID, let otherID = other.bundleID { return bundleID == otherID }
        return name == other.name
    }

    /// The apps at some URLs, sorted by name. If there are copies of an app, the first one is used.
    public static func list(_ urls: [URL], excluding excluded: ExternalApp?) -> [ExternalApp] {
        var apps: [ExternalApp] = []
        for app in urls.compactMap(ExternalApp.init) where !(apps + [excluded].compactMap { $0 }).contains(where: app.isSame) {
            apps.append(app)
        }
        return apps.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Where the app is now, or nil if it can't be found. `locate` returns the places of a bundle ID, the best one first.
    public func location(_ locate: (String) -> [URL]) -> URL? {
        let found = bundleID.map(locate) ?? []
        if let same = found.first(where: { ExternalApp($0)?.path == path }) { return same }
        if let moved = found.first { return moved }
        return FileManager.default.fileExists(atPath: path) ? URL(filePath: path) : nil
    }
}

private extension String {
    func trimmingSuffix(_ suffix: String) -> String { hasSuffix(suffix) ? String(dropLast(suffix.count)) : self }
}
