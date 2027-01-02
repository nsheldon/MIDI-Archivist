import SwiftUI

/// A bar below a part of a window. Drag it to change the height of that part.
struct ResizeHandle: View {
    /// What is above the bar, for its help.
    let name: String
    let height: Double
    let limits: ClosedRange<Double>
    let onChange: (Double) -> Void
    /// The height when the drag began.
    @State private var start: Double?

    var body: some View {
        Capsule()
            .fill(.tertiary)
            .frame(width: 40, height: 4)
            .frame(maxWidth: .infinity, minHeight: 12)
            .background(.bar)
            .overlay(alignment: .top) { Divider() }
            .overlay(alignment: .bottom) { Divider() }
            .contentShape(.rect)
            .onHover { $0 ? NSCursor.resizeUpDown.push() : NSCursor.pop() }
            // The bar itself moves, so measure the drag in the window.
            .gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
                .onChanged { drag in
                    let start = start ?? height
                    self.start = start
                    resize(to: start + drag.translation.height)
                }
                .onEnded { _ in start = nil })
            .help("Drag to resize the \(name)")
            .accessibilityElement()
            .accessibilityLabel("Height of the \(name)")
            .accessibilityAdjustableAction { resize(to: height + ($0 == .increment ? 40 : -40)) }
    }

    private func resize(to height: Double) { onChange(min(max(height, limits.lowerBound), limits.upperBound)) }
}
