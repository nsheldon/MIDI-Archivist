import MIDIArchivistCore
import SwiftUI

/// The Genre, Sub-Genre and Album columns. Two of them fit, and the rest scrolls into view as in the Finder.
struct LibraryColumns: View {
    let browser: LibraryBrowser
    @Binding var place: LibraryBrowser.Place
    /// The column at the left edge, or nearest to it.
    @State private var first = LibraryBrowser.Level.genre

    private struct Position: Equatable {
        let offset: CGFloat, width: CGFloat
    }

    var body: some View {
        GeometryReader { proxy in
            let width = (proxy.size.width / 2).rounded(.down)
            ScrollViewReader { reader in
                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        ForEach(LibraryBrowser.Level.allCases, id: \.self) { level in
                            column(level) { show($0, reader) }
                                .frame(width: width)
                                .overlay(alignment: .trailing) { Divider() }
                        }
                    }
                    .background(BounceRemover())
                    .background {
                        GeometryReader { content in
                            let position = Position(offset: -content.frame(in: .scrollView).minX, width: width)
                            Color.clear.onChange(of: position) { old, new in moved(from: old, to: new, reader) }
                        }
                    }
                }
                .onChange(of: place) { old, new in
                    if new[.subGenre] == nil {
                        show(.genre, reader)
                    } else if old[.subGenre] != new[.subGenre] {
                        show(.subGenre, reader)
                    }
                }
            }
        }
    }

    private func show(_ level: LibraryBrowser.Level, _ reader: ScrollViewProxy) {
        withAnimation(.easeInOut(duration: 0.2)) { reader.scrollTo(level, anchor: .leading) }
    }

    private func moved(from old: Position, to new: Position, _ reader: ScrollViewProxy) {
        if old.width == new.width {
            first = new.offset * 2 > new.width ? .subGenre : .genre
        } else {
            // Keep the same column at the edge when the sidebar is resized, once the new widths are in place.
            let level = first
            Task { reader.scrollTo(level, anchor: .leading) }
        }
    }

    private func column(_ level: LibraryBrowser.Level, show: @escaping (LibraryBrowser.Level) -> Void) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 2) {
                if level == .subGenre && first != .genre { slideButton("chevron.left", "Show genres") { show(.genre) } }
                Text(Self.title(level)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Spacer(minLength: 0)
                if level == .subGenre && first == .genre && place[.subGenre] != nil { slideButton("chevron.right", "Show albums") { show(.subGenre) } }
            }
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(height: 20)
            Divider()
            List(browser.items(level), selection: choice(level)) { item in
                HStack(spacing: 4) {
                    Text(Self.label(item)).truncationMode(.middle)
                        .foregroundStyle(item.count == 0 ? .secondary : .primary)
                    Spacer(minLength: 2)
                    Text(item.count.formatted()).font(.caption).foregroundStyle(.secondary).monospacedDigit()
                }
                .lineLimit(1)
                .help(Self.label(item))
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 20)
            .scrollContentBackground(.hidden)
            .accessibilityLabel(Self.title(level))
        }
    }

    private func slideButton(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(label, systemImage: symbol, action: action)
            .labelStyle(.iconOnly).buttonStyle(.borderless).controlSize(.small).help(label)
    }

    private func choice(_ level: LibraryBrowser.Level) -> Binding<LibraryBrowser.Choice?> {
        // A click below the last item keeps the choice.
        Binding(get: { place[level] }, set: { if let choice = $0, choice != place[level] { place.choose(choice, in: level) } })
    }

    private static func title(_ level: LibraryBrowser.Level) -> String {
        switch level {
        case .genre: "Genre"
        case .subGenre: "Sub-Genre"
        case .album: "Album"
        }
    }

    private static func label(_ item: LibraryBrowser.Item) -> String {
        switch item.choice {
        case .all: "All"
        case .none: "None"
        case .named: item.name
        }
    }
}

/// Stops the scroll view around it from moving past its left and right ends. A list keeps the event that ends
/// a sideways swipe over it, so the scroll view around the list might not spring back.
private struct BounceRemover: NSViewRepresentable {
    final class Finder: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            enclosingScrollView?.horizontalScrollElasticity = .none
        }
    }

    func makeNSView(context: Context) -> Finder { Finder() }
    func updateNSView(_ view: Finder, context: Context) { view.enclosingScrollView?.horizontalScrollElasticity = .none }
}
