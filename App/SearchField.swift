import SwiftUI

/// The system's search field. It waits for a short pause in the typing before it changes the text.
struct SearchField: NSViewRepresentable {
    @Binding var text: String
    let prompt: String

    func makeNSView(context: Context) -> NSSearchField {
        let field = NSSearchField()
        field.controlSize = .small
        field.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        field.placeholderString = prompt
        field.target = context.coordinator
        field.action = #selector(Coordinator.search)
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSSearchField, context: Context) {
        context.coordinator.text = $text
        // Leave the field alone unless the text was changed somewhere else, because the user may be typing.
        if context.coordinator.lastText != text {
            context.coordinator.lastText = text
            field.stringValue = text
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    @MainActor final class Coordinator: NSObject {
        var text: Binding<String>
        var lastText = ""

        init(text: Binding<String>) { self.text = text }

        @objc func search(_ field: NSSearchField) {
            guard field.stringValue != lastText else { return }
            lastText = field.stringValue
            text.wrappedValue = lastText
        }
    }
}
