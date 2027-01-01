import Foundation
import Testing
import MIDIArchivistCore

@Suite struct ExternalAppTests {
    /// Makes apps in a temporary folder, from paths and bundle IDs.
    private func withApps(_ apps: [(path: String, id: String?)], _ body: ([URL]) throws -> Void) throws {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try body(apps.map { app in
            let url = root.appending(path: app.path, directoryHint: .isDirectory)
            let contents = url.appending(path: "Contents")
            try FileManager.default.createDirectory(at: contents, withIntermediateDirectories: true)
            if let id = app.id {
                let info = try PropertyListSerialization.data(fromPropertyList: ["CFBundleIdentifier": id], format: .xml, options: 0)
                try info.write(to: contents.appending(path: "Info.plist"))
            }
            return url
        })
    }

    @Test func onlyAppsAreAccepted() throws {
        #expect(ExternalApp(URL(filePath: "/tmp/song.mid")) == nil)
        try withApps([("My Player.app", "test.player")]) { urls in
            let app = try #require(ExternalApp(urls[0]))
            #expect(app.name == "My Player")
            #expect(app.id == "test.player")
            #expect(!app.path.hasSuffix("/"))
        }
    }

    @Test func listLeavesOutCopiesAndThisApp() throws {
        try withApps([("b.app", "test.b"), ("A.app", "test.a"), ("Copy/b.app", "test.b"), ("Self.app", "test.self"),
                      ("No ID.app", nil)]) { urls in
            let apps = ExternalApp.list(urls, excluding: ExternalApp(urls[3]))
            #expect(apps.map(\.name) == ["A", "b", "No ID"])
            #expect(apps[1].path == ExternalApp(urls[0])?.path)
        }
    }

    /// The sandbox hides the bundle IDs of many apps.
    @Test func appsWithoutAnIDAreComparedByName() throws {
        try withApps([("Self.app", "test.self"), ("Copy/Self.app", nil), ("P.app", "test.p"), ("Copy/P.app", nil), ("Q.app", nil),
                      ("Other/P.app", "test.other")]) { urls in
            let apps = ExternalApp.list(Array(urls.dropFirst()), excluding: ExternalApp(urls[0]))
            #expect(apps.map(\.bundleID) == ["test.p", "test.other", nil])
            #expect(apps.last?.name == "Q")
        }
    }

    @Test func findsTheChosenCopyOrOneThatMoved() throws {
        try withApps([("Old/P.app", "test.p"), ("New/P.app", "test.p")]) { urls in
            let app = try #require(ExternalApp(urls[1]))
            #expect(app.location { _ in urls } == urls[1])
            #expect(app.location { _ in [urls[0]] } == urls[0])
            // An app that macOS doesn't know about yet.
            #expect(app.location { _ in [] } != nil)
            try FileManager.default.removeItem(at: urls[1])
            #expect(app.location { _ in [] } == nil)
        }
    }

    @Test func canBeSaved() throws {
        try withApps([("P.app", "test.p")]) { urls in
            let app = try #require(ExternalApp(urls[0]))
            #expect(try JSONDecoder().decode(ExternalApp.self, from: JSONEncoder().encode(app)) == app)
        }
    }
}

@Suite struct MIDIOutputTests {
    private final class Reports: @unchecked Sendable { var values: [Bool] = [] }

    @Test func sendingToNothingIsReportedOnce() {
        let reports = Reports()
        let output = MIDIOutput(onDevicesChange: {}, onFailure: { reports.values.append($0) })
        output.send([0x80, 60, 64], to: 0, at: output.now)
        output.send([0x80, 60, 64], to: 0, at: output.now)
        #expect(reports.values == [true])
        // A new connection starts with a clean slate.
        output.connect(main: nil, second: nil)
        #expect(reports.values == [true, false])
    }

    @Test func missingSecondPortIsNotAFailure() {
        let reports = Reports()
        let output = MIDIOutput(onDevicesChange: {}, onFailure: { reports.values.append($0) })
        output.send([0x80, 60, 64], to: 1, at: output.now)
        #expect(reports.values.isEmpty)
    }
}
