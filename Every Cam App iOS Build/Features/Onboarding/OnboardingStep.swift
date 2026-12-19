import SwiftUI

// Einführungstour (Nutzerwunsch, 2026-12-19, aus TrickCams Tour übernommen —
// ohne deren Voice-Tagging-/Fisheye-/Single-Dual-Schritte): spotlightet der
// Reihe nach die echten Icons auf dem Aufnahme-Bildschirm. Jeder Schritt
// referenziert dieselbe ID, die die jeweilige View über
// `.onboardingAnchor(_:)` (OnboardingAnchor.swift) meldet — adaptiv: ist das
// Icon gerade nicht gerendert (z. B. Tags/Zuordnung ohne aktive Sammlung,
// Blitz ohne Gerätesupport), zeigt OnboardingOverlay eine reine Info-Karte
// statt eines Spotlights. Die Reihenfolge der Fälle ist die Tour-Reihenfolge.
enum OnboardingStep: String, CaseIterable, Identifiable {
    case recordButton
    case captureKind
    case lensPicker
    case flash
    case selfTimer
    case cameraSwitch
    case rotationLock
    case settingsGear
    case compositionGrid
    case newCollection
    case manageTags
    case collectionAccess
    case assignmentTrigger

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .recordButton: "Auslöser"
        case .captureKind: "Foto / Video"
        case .lensPicker: "Objektivauswahl"
        case .flash: "Blitz"
        case .selfTimer: "Selbstauslöser"
        case .cameraSwitch: "Kamera wechseln"
        case .rotationLock: "Rotationssperre"
        case .settingsGear: "Einstellungen"
        case .compositionGrid: "Bildraster"
        case .newCollection: "Neue Sammlung"
        case .manageTags: "Tags verwalten"
        case .collectionAccess: "Sammlungen-Übersicht"
        case .assignmentTrigger: "Zuordnung"
        }
    }

    var message: LocalizedStringKey {
        switch self {
        case .recordButton: "Ein Tipp löst ein Foto sofort aus; im Video-Modus startet er die Aufnahme, ein weiterer Tipp stoppt sie."
        case .captureKind: "Wechselt zwischen Foto- und Videoaufnahme."
        case .lensPicker: "Zeigt die tatsächlich verfügbaren Objektive deines Geräts. Ein Tipp wählt eines aus, „ZL“ sperrt den Zoom."
        case .flash: "Schaltet den Blitz ein oder aus — im Foto-Modus mit Automatik, im Video-Modus als Dauerlicht."
        case .selfTimer: "Löst das Foto nach 10, 15 oder 20 Sekunden aus — praktisch für Gruppenfotos. Nur im Foto-Modus."
        case .cameraSwitch: "Wechselt zwischen Rück- und Frontkamera."
        case .rotationLock: "Hält die Oberfläche in der aktuellen Haltung. Während einer Videoaufnahme sperrt sie sich automatisch."
        case .settingsGear: "Auflösung, Bildrate, Formate, Sprache, Hilfe und mehr — alles hier."
        case .compositionGrid: "Blendet ein Drittel-Raster zur Bildkomposition ein oder aus."
        case .newCollection: "Legt eine neue Sammlung an, um mit dem Aufnehmen zu beginnen."
        case .manageTags: "Tags der aktiven Sammlung hinzufügen, umbenennen oder entfernen."
        case .collectionAccess: "Springt zur Übersicht aller Sammlungen — auch per Wisch-Geste erreichbar."
        case .assignmentTrigger: "Öffnet nach jeder Aufnahme das Zuordnungs-Panel: ein Tipp auf einen Tag, und die Datei liegt im richtigen Ordner."
        }
    }

    // Fallback-Icon für die Info-Karte, falls das Ziel gerade nicht gerendert ist.
    var fallbackSystemImage: String {
        switch self {
        case .recordButton: "circle.fill"
        case .captureKind: "camera.on.rectangle"
        case .lensPicker: "camera.aperture"
        case .flash: "bolt.fill"
        case .selfTimer: "timer"
        case .cameraSwitch: "camera.rotate.fill"
        case .rotationLock: "lock.rotation"
        case .settingsGear: "gearshape.fill"
        case .compositionGrid: "grid"
        case .newCollection: "plus.circle.fill"
        case .manageTags: "person.badge.plus"
        case .collectionAccess: "folder.fill"
        case .assignmentTrigger: "tag.fill"
        }
    }
}
