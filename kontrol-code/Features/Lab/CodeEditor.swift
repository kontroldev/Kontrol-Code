import AppKit
import SwiftUI

/// Editor de código basado en `NSTextView`.
///
/// Se usa AppKit porque el editor necesita desactivar las sustituciones automáticas
/// (comillas tipográficas, guiones, autocorrección), que romperían el código Swift, e
/// insertar sangría de 4 espacios. No se añade una dependencia externa para el MVP.
struct CodeEditor: NSViewRepresentable {
    @Binding var text: String
    var accessibilityLabel = String(localized: "Editor de código", comment: "VoiceOver label for the code editor")

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        guard let textView = scrollView.documentView as? NSTextView else { return scrollView }

        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.isGrammarCheckingEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.smartInsertDeleteEnabled = false
        textView.font = .monospacedSystemFont(ofSize: NSFont.systemFontSize + 1, weight: .regular)
        textView.textContainerInset = NSSize(width: 8, height: 10)
        textView.drawsBackground = true
        textView.backgroundColor = .textBackgroundColor
        textView.string = text
        textView.setAccessibilityLabel(accessibilityLabel)
        textView.setAccessibilityIdentifier("codeEditor")
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.text = $text
        guard let textView = scrollView.documentView as? NSTextView, textView.string != text else { return }
        // Solo se reemplaza cuando el cambio viene de fuera (p. ej. "Restablecer"), para no
        // perder la posición del cursor mientras se escribe.
        textView.string = text
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>

        init(text: Binding<String>) {
            self.text = text
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text.wrappedValue = textView.string
        }

        func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
            switch commandSelector {
            case #selector(NSResponder.insertTab(_:)):
                textView.insertText("    ", replacementRange: textView.selectedRange())
                return true
            case #selector(NSResponder.insertNewline(_:)):
                // Mantiene la sangría de la línea actual al pulsar Intro.
                let indentation = CodeIndentation.leadingWhitespace(
                    ofLineContaining: textView.selectedRange().location,
                    in: textView.string
                )
                textView.insertText("\n" + indentation, replacementRange: textView.selectedRange())
                return true
            default:
                return false
            }
        }
    }
}

/// Utilidades de sangría, separadas para poder probarlas.
nonisolated enum CodeIndentation {
    /// Espacios y tabuladores al inicio de la línea que contiene `location` (offset UTF-16).
    static func leadingWhitespace(ofLineContaining location: Int, in text: String) -> String {
        let nsText = text as NSString
        let safeLocation = min(max(location, 0), nsText.length)
        let lineRange = nsText.lineRange(for: NSRange(location: safeLocation, length: 0))
        let line = nsText.substring(with: lineRange)
        return String(line.prefix { $0 == " " || $0 == "\t" })
    }
}
