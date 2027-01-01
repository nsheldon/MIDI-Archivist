import MIDIArchivistCore
import SwiftUI

/// The tabs above a file's details. The system's tab bar turns into a menu when it doesn't fit, but this one wraps.
struct TabBar: View {
    @Binding var selection: DetailTab

    var body: some View {
        WrappingRows(spacing: 2) {
            ForEach(DetailTab.allCases, id: \.self) { tab in
                let isSelected = tab == selection
                Button { selection = tab } label: {
                    Text(tab.rawValue)
                        .lineLimit(1)
                        .fixedSize()
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .foregroundStyle(isSelected ? .white : .primary)
                        .background(isSelected ? Color.accentColor : .clear, in: .rect(cornerRadius: 6))
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(2)
        .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: 8))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}

/// Centered rows that take as many items as fit.
private struct WrappingRows: Layout {
    let spacing: Double

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews, limit: proposal.width ?? .infinity)
        return CGSize(width: rows.map(\.size.width).max() ?? 0,
                      height: rows.map(\.size.height).reduce(0, +) + spacing * Double(max(rows.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews, limit: bounds.width) {
            var x = bounds.midX - row.size.width / 2
            for subview in subviews[row.items] {
                subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += subview.sizeThatFits(.unspecified).width + spacing
            }
            y += row.size.height + spacing
        }
    }

    private func rows(_ subviews: Subviews, limit: Double) -> [(items: Range<Int>, size: CGSize)] {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        return RowWrapping.rows(of: sizes.map { Double($0.width) }, spacing: spacing, limit: limit).map { items in
            let width = sizes[items].reduce(0) { $0 + $1.width } + spacing * Double(items.count - 1)
            return (items, CGSize(width: width, height: sizes[items].map(\.height).max() ?? 0))
        }
    }
}
