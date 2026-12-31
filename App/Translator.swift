import MIDIArchivistCore
import Observation
import SwiftUI
import Translation

/// Translates titles and other text into the user's language, with the translation built into macOS 15.
@MainActor @Observable
final class Translator {
    /// Text in one language that is waiting to be translated.
    struct Batch: Equatable {
        let number: Int
        let language: String
        let texts: [String]
    }

    static var isAvailable: Bool { if #available(macOS 15, *) { true } else { false } }

    var isOn = UserDefaults.standard.bool(forKey: "TranslatesText") {
        didSet {
            UserDefaults.standard.set(isOn, forKey: "TranslatesText")
            // Ask again for a language that failed or that the user didn't want to download.
            if isOn { skipped = [] }
        }
    }
    /// The batch being translated now.
    private(set) var batch: Batch?
    /// The language of the session that is working now. It goes on with the next batch if that has the same language.
    @ObservationIgnored fileprivate var activeLanguage: String?
    private var translations: [String: String] = [:]
    private var waiting: [Batch] = []
    private var count = 0
    private var skipped: Set<String> = []

    /// Nil if translation is off, or the text needs none.
    func translation(of text: String) -> String? { isOn ? translations[text] : nil }

    /// Translates the text of a file, if it is in another language.
    func translate(_ analysis: FileAnalysis) async {
        guard Self.isAvailable, isOn else { return }
        let details = analysis.details
        var texts = details.tracks.compactMap(\.name) + details.texts.map(\.value.text.singleLine)
        texts += [details.copyright].compactMap(\.self) + (analysis.karaoke.map { $0.titles + $0.info } ?? [])
        let reader = Locale.preferredLanguages.first ?? "en"
        let found = await Task.detached { [texts] in
            var found = TextLanguage.foreignTexts(in: texts, reader: reader)
            for language in found.keys where await !Self.canTranslate(language) { found[language] = nil }
            return found
        }.value
        // Another file has been selected since.
        guard !Task.isCancelled else { return }
        waiting = found.sorted { $0.key < $1.key }.compactMap { language, texts in
            let new = texts.filter { translations[$0] == nil }
            guard !new.isEmpty, !skipped.contains(language) else { return nil }
            count += 1
            return Batch(number: count, language: language, texts: new)
        }
        if batch == nil { startNext() }
    }

    private nonisolated static func canTranslate(_ language: String) async -> Bool {
        guard #available(macOS 15, *) else { return false }
        return await LanguageAvailability().status(from: Locale.Language(identifier: language), to: nil) != .unsupported
    }

    /// Nil results mean that the translation failed.
    fileprivate func finish(_ batch: Batch, _ results: [(source: String, target: String)]?) {
        guard batch == self.batch else { return }
        for (source, target) in results ?? [] { translations[source] = target }
        if results == nil {
            skipped.insert(batch.language)
            waiting.removeAll { $0.language == batch.language }
        }
        startNext()
    }

    private func startNext() { batch = waiting.isEmpty ? nil : waiting.removeFirst() }
}

extension View {
    /// Lets the translator work while this view is on screen. macOS may ask here to download a language.
    @ViewBuilder func translates(with translator: Translator) -> some View {
        if #available(macOS 15, *) { modifier(TranslationRunner(translator: translator)) } else { self }
    }
}

@available(macOS 15, *)
private struct TranslationRunner: ViewModifier {
    let translator: Translator
    @State private var configuration: TranslationSession.Configuration?

    func body(content: Content) -> some View {
        content
            .onChange(of: translator.batch, initial: true) { _, batch in
                // A session that is working takes the next batch in the same language too.
                guard let batch, batch.language != translator.activeLanguage else { return }
                let language = Locale.Language(identifier: batch.language)
                if configuration?.source == language {
                    configuration?.invalidate()
                } else if #available(macOS 26.4, *) {
                    // The default needs about a second for each line, which is too slow for a list.
                    configuration = TranslationSession.Configuration(source: language, preferredStrategy: .lowLatency)
                } else {
                    configuration = TranslationSession.Configuration(source: language)
                }
            }
            .translationTask(configuration) { session in
                guard let language = translator.batch?.language else { return }
                nonisolated(unsafe) let session = session
                translator.activeLanguage = language
                while let batch = translator.batch, batch.language == language {
                    translator.finish(batch, try? await Self.translate(batch.texts, with: session))
                }
                translator.activeLanguage = nil
            }
    }

    private nonisolated static func translate(_ texts: [String], with session: TranslationSession) async throws
        -> [(source: String, target: String)] {
        // Full-width letters and half-width katakana translate better in their usual form.
        let requests = texts.map {
            TranslationSession.Request(sourceText: $0.precomposedStringWithCompatibilityMapping, clientIdentifier: $0)
        }
        return try await session.translations(from: requests).compactMap { response in
            response.clientIdentifier.map { ($0, response.targetText) }
        }
    }
}

/// Text on one line, followed by its translation if there is one.
///
/// The translator isn't in the environment, because a table can create a cell that has no environment yet.
struct TranslatedText: View {
    let text: String
    let translator: Translator

    init(_ text: String, _ translator: Translator) {
        self.text = text
        self.translator = translator
    }

    var body: some View {
        if let translation = translator.translation(of: text), translation != text {
            (Text(text) + Text("  \(translation)").foregroundStyle(.secondary)).help("\(text)\n\(translation)")
        } else {
            Text(text).help(text)
        }
    }
}
