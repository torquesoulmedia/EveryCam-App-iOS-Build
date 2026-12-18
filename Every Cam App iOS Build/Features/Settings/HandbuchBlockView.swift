import SwiftUI

// Gemeinsame Darstellung eines Textblocks (Überschrift/Absatz/Aufzählung) für
// HandbuchView und WorkflowView — beide nutzen dieselben Block-Typen in acht
// Sprachen, die Darstellung soll identisch bleiben.
struct HandbuchBlockView: View {
    let block: HandbuchBlock
    let language: HandbuchLanguage

    var body: some View {
        switch block {
        case .heading(let de, let en, let es, let pt, let fr, let it, let nl, let pl):
            Text(language.pick(de: de, en: en, es: es, pt: pt, fr: fr, it: it, nl: nl, pl: pl))
                .font(Typography.body.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .padding(.top, Layout.spacingS)
        case .paragraph(let de, let en, let es, let pt, let fr, let it, let nl, let pl):
            markdownText(language.pick(de: de, en: en, es: es, pt: pt, fr: fr, it: it, nl: nl, pl: pl))
                .font(Typography.body)
                .foregroundStyle(Theme.textSecondary)
        case .bullets(let de, let en, let es, let pt, let fr, let it, let nl, let pl):
            VStack(alignment: .leading, spacing: Layout.spacingS) {
                ForEach(language.pick(de: de, en: en, es: es, pt: pt, fr: fr, it: it, nl: nl, pl: pl), id: \.self) { item in
                    HStack(alignment: .top, spacing: Layout.spacingS) {
                        Text("•").foregroundStyle(Theme.textSecondary)
                        markdownText(item)
                            .font(Typography.body)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }

    // Erlaubt einfache **Fett**-Hervorhebung in den Hilfetexten, ohne dafür
    // eine eigene Parsing-Logik zu schreiben.
    private func markdownText(_ raw: String) -> Text {
        if let attributed = try? AttributedString(markdown: raw) {
            return Text(attributed)
        }
        return Text(raw)
    }
}
