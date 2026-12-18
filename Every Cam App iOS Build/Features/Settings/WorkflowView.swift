import SwiftUI

// Workflow-Hilfeseite (Nutzerwunsch, 2026-12-19, nach TrickCams Workflow-Seite)
// — Schritt für Schritt vom Aufnehmen bis zum Sichern, kürzer als das
// Handbuch und ohne Icon-Legende. Gleicher Aufbau wie HandbuchView, inklusive
// eigenem Sprachumschalter DE/EN/ES/PT/FR/IT/NL/PL (dokumentierte Ausnahme von
// CLAUDE.md §5.1, siehe HandbuchLanguage).
struct WorkflowView: View {
    @State private var language: HandbuchLanguage = .german

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Layout.spacingL) {
                Picker("Sprache", selection: $language) {
                    ForEach(HandbuchLanguage.allCases) { lang in
                        Text(lang.rawValue).tag(lang)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(language.pick(de: "Sprache wählen", en: "Choose language", es: "Elegir idioma", pt: "Escolher idioma", fr: "Choisir la langue", it: "Scegli la lingua", nl: "Taal kiezen", pl: "Wybierz język"))

                ForEach(Array(WorkflowContent.sections.enumerated()), id: \.element.id) { index, section in
                    if index > 0 {
                        Divider().background(Theme.borderSubtle)
                    }
                    sectionHeading(language.pick(de: section.titleDE, en: section.titleEN, es: section.titleES, pt: section.titlePT, fr: section.titleFR, it: section.titleIT, nl: section.titleNL, pl: section.titlePL))
                    ForEach(Array(section.blocks.enumerated()), id: \.offset) { _, block in
                        HandbuchBlockView(block: block, language: language)
                    }
                }
            }
            .padding(Layout.spacingM)
        }
        .background(Theme.backgroundPrimary.ignoresSafeArea())
        .navigationTitle(language.pick(de: "Workflow", en: "Workflow", es: "Workflow", pt: "Workflow", fr: "Workflow", it: "Workflow", nl: "Workflow", pl: "Workflow"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sectionHeading(_ title: String) -> some View {
        Text(title)
            .font(Typography.title)
            .foregroundStyle(Theme.textPrimary)
    }
}

#Preview {
    NavigationStack {
        WorkflowView()
    }
    .preferredColorScheme(.light)
}
