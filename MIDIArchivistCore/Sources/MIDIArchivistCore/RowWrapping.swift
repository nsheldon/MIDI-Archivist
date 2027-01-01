/// Arranges items in rows, like words in a paragraph.
public enum RowWrapping {
    /// The items in each row. An item that is wider than the limit gets its own row.
    public static func rows(of widths: [Double], spacing: Double, limit: Double) -> [Range<Int>] {
        var rows: [Range<Int>] = []
        var start = 0, width = 0.0
        for (index, item) in widths.enumerated() {
            if index > start, width + spacing + item > limit {
                rows.append(start..<index)
                start = index
            }
            width = index == start ? item : width + spacing + item
        }
        if start < widths.count { rows.append(start..<widths.count) }
        return rows
    }
}
