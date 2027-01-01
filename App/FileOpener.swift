import AppKit
import MIDIArchivistCore
import Observation
import UniformTypeIdentifiers

/// Opens files in the app that the user chose for double-clicking, and shows them in the Finder.
@MainActor @Observable
final class FileOpener {
    struct Problem {
        let message: String
        /// Set if the user can open the file from the Finder instead.
        var file: URL?
    }

    /// Nil means the built-in player.
    var app: ExternalApp? = load() {
        didSet { UserDefaults.standard.set(app.flatMap { try? JSONEncoder().encode($0) }, forKey: Self.key) }
    }
    /// Apps that say they can open MIDI files.
    private(set) var suggestions: [ExternalApp] = []
    /// Why the last file couldn't be opened.
    var problem: Problem?

    private static let key = "DoubleClickApp"
    private static let thisApp = ExternalApp(Bundle.main.bundleURL)

    private static func load() -> ExternalApp? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(ExternalApp.self, from: $0) }
    }

    func refreshSuggestions() {
        suggestions = ExternalApp.list(NSWorkspace.shared.urlsForApplications(toOpen: UTType.midi), excluding: Self.thisApp)
    }

    /// Whether macOS lists the app as one that opens MIDI files.
    func isSuggested(_ app: ExternalApp) -> Bool { suggestions.contains(where: app.isSame) }

    /// Uses any app, or the built-in player if the user picked this app itself.
    func choose(_ url: URL) {
        guard let choice = ExternalApp(url) else { return }
        app = Self.thisApp?.isSame(as: choice) == true ? nil : choice
    }

    func location(of app: ExternalApp) -> URL? {
        app.location { NSWorkspace.shared.urlsForApplications(withBundleIdentifier: $0) }
    }

    func open(_ file: URL, in app: ExternalApp) {
        guard let location = location(of: app) else {
            problem = Problem(message: "\(app.name) can\u{2019}t be found. Choose another app in Settings.")
            return
        }
        // The other app gets access to the file from this one.
        let isScoped = file.startAccessingSecurityScopedResource()
        Task {
            defer { if isScoped { file.stopAccessingSecurityScopedResource() } }
            do {
                _ = try await NSWorkspace.shared.open([file], withApplicationAt: location, configuration: .init())
            } catch where Self.isTypeRefused(error) {
                problem = Problem(message: "\(app.name) doesn\u{2019}t say that it opens MIDI files, so macOS doesn\u{2019}t let "
                    + "MIDI Archivist send it \u{201C}\(file.lastPathComponent)\u{201D}. You can show the file in the Finder and "
                    + "drag it to \(app.name) from there, or choose another app in Settings.", file: file)
            } catch {
                problem = Problem(message: "\u{201C}\(file.lastPathComponent)\u{201D} couldn\u{2019}t be opened in \(app.name). "
                    + error.localizedDescription, file: file)
            }
        }
    }

    /// A sandboxed app can only send a file to an app that declares the file's type.
    private nonisolated static func isTypeRefused(_ error: any Error) -> Bool {
        (error as NSError).underlyingErrors.contains { ($0 as NSError).code == kLSAppDoesNotClaimTypeErr }
    }

    static func showInFinder(_ url: URL) { NSWorkspace.shared.activateFileViewerSelecting([url]) }
}
