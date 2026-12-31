import Foundation
import Testing
import MIDIArchivistCore

@Suite struct FolderScanTests {
    private func scan(_ paths: [String]) throws -> FolderScan {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for path in paths {
            let url = root.appending(path: path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data().write(to: url)
        }
        return FolderScan(root)
    }

    @Test func filesComeBeforeSubfoldersInAlphabeticalOrder() throws {
        let scan = try scan(["b.MID", "A.midi", "notes.txt", ".hidden.mid", "Z/1.mid", "a/sub/2.mid"])
        #expect(scan.items.map { ($0.folders + [$0.url.lastPathComponent]).joined(separator: "/") }
            == ["A.midi", "b.MID", "a/sub/2.mid", "Z/1.mid"])
        #expect(!scan.isDepthLimited)
    }

    @Test func stopsAfterSixLevels() throws {
        let scan = try scan(["1/2/3/4/5/6/in.mid", "1/2/3/4/5/6/7/out.mid"])
        #expect(scan.items.map(\.url.lastPathComponent) == ["in.mid"])
        #expect(scan.isDepthLimited)
    }

    @Test func emptyFolder() throws {
        #expect(try scan(["readme.txt"]).items.isEmpty)
    }
}
