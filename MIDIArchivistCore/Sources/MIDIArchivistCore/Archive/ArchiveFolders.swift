import Foundation

/// The folder and file names inside a library: Genre/Sub-Genre/Album/song.mid, without the levels that aren't known.
enum ArchiveFolders {
    /// For songs without a genre.
    static let unsorted = "Unsorted"

    static func folder(for details: ArchiveDetails) -> String {
        ([details.genre ?? unsorted] + [details.subGenre, details.album].compactMap { $0 }).map(component).joined(separator: "/")
    }

    /// A name that can be used for a file or folder. Only the name on the disk changes, not the one the app shows.
    static func component(_ name: String) -> String {
        var name = String(name.precomposedStringWithCanonicalMapping.unicodeScalars.map { scalar in
            // The Finder and the file system use these to separate folders.
            if scalar == "/" || scalar == ":" { return "-" }
            return CharacterSet.controlCharacters.contains(scalar) ? " " : Character(scalar)
        })
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        // A name that begins with a dot is hidden.
        if name.hasPrefix(".") { name = "_" + name.dropFirst() }
        // File systems allow 255 bytes. Leave room for a number and an extension.
        while name.utf8.count > 200 { name.removeLast() }
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? "Untitled" : name
    }

    /// The name for a file, with a number if `isTaken` says that it can't be used.
    static func fileName(_ original: String, isTaken: (String) -> Bool) -> String {
        let name = original as NSString
        let stem = component(name.deletingPathExtension)
        let suffix = name.pathExtension.isEmpty ? "" : "." + component(name.pathExtension)
        var number = 1
        while true {
            let candidate = stem + (number == 1 ? "" : " \(number)") + suffix
            if !isTaken(candidate) { return candidate }
            number += 1
        }
    }
}
