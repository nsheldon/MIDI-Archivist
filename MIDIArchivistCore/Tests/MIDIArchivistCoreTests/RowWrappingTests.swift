import Testing
import MIDIArchivistCore

@Suite struct RowWrappingTests {
    private func rows(_ widths: [Double], _ limit: Double) -> [Range<Int>] {
        RowWrapping.rows(of: widths, spacing: 2, limit: limit)
    }

    @Test func staysInOneRowWhileItFits() {
        #expect(rows([10, 10, 10], 34) == [0..<3])
        #expect(rows([10, 10, 10], .infinity) == [0..<3])
        #expect(rows([], 34).isEmpty)
    }

    @Test func wrapsWhenTooNarrow() {
        #expect(rows([10, 10, 10], 33.9) == [0..<2, 2..<3])
        #expect(rows([10, 10, 10, 10, 10], 22) == [0..<2, 2..<4, 4..<5])
    }

    @Test func wideItemsGetTheirOwnRow() {
        #expect(rows([10, 50, 10], 22) == [0..<1, 1..<2, 2..<3])
        #expect(rows([10, 20], 0) == [0..<1, 1..<2])
    }
}
