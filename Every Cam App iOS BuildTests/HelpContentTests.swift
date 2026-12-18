import Foundation
import Testing
@testable import Every_Cam_App_iOS_Build

// Schutz vor einem leeren oder vergessenen Sprachfeld in den Hilfetexten
// (Handbuch, Workflow): jeder Block muss in allen acht Sprachen Text haben.
// Die Block-Typen erzwingen die Parameter zur Compile-Zeit, nicht aber, dass
// ein Platzhalter-String "" durchrutscht.
struct HelpContentTests {

    private func allTexts(in sections: [HandbuchSection]) -> [(section: String, texts: [String])] {
        sections.map { section in
            let titles = [section.titleDE, section.titleEN, section.titleES, section.titlePT, section.titleFR, section.titleIT, section.titleNL, section.titlePL]
            let blockTexts = section.blocks.flatMap { block -> [String] in
                switch block {
                case .heading(let de, let en, let es, let pt, let fr, let it, let nl, let pl),
                     .paragraph(let de, let en, let es, let pt, let fr, let it, let nl, let pl):
                    return [de, en, es, pt, fr, it, nl, pl]
                case .bullets(let de, let en, let es, let pt, let fr, let it, let nl, let pl):
                    return [de, en, es, pt, fr, it, nl, pl].flatMap { $0 }
                }
            }
            return (section.titleDE, titles + blockTexts)
        }
    }

    @Test func workflowHasNoEmptyTexts() {
        for entry in allTexts(in: WorkflowContent.sections) {
            #expect(!entry.texts.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }, "Leerer Text in \(entry.section)")
        }
    }

    @Test func handbuchHasNoEmptyTexts() {
        for entry in allTexts(in: HandbuchContent.sections) {
            #expect(!entry.texts.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }, "Leerer Text in \(entry.section)")
        }
    }

    // Aufzählungen müssen in jeder Sprache gleich viele Punkte haben — ein
    // vergessener Punkt in einer Sprache würde sonst unbemerkt fehlen.
    @Test func bulletListsHaveSameLengthInAllLanguages() {
        for section in WorkflowContent.sections + HandbuchContent.sections {
            for block in section.blocks {
                guard case .bullets(let de, let en, let es, let pt, let fr, let it, let nl, let pl) = block else { continue }
                let counts = Set([de.count, en.count, es.count, pt.count, fr.count, it.count, nl.count, pl.count])
                #expect(counts.count == 1, "Ungleich lange Aufzählung in \(section.titleDE)")
            }
        }
    }
}
