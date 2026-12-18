import UIKit

// Sperrt die Interface-Rotation des ganzen Fensters (Nutzerwunsch, 2026-12-19,
// aus TrickCam übernommen, dort deutlich umfangreicher) — zwei unabhängige
// Quellen: automatisch für die Dauer einer Videoaufnahme (wie die native
// Kamera-App) und dauerhaft per Rotationssperre-Schalter auf dem
// Aufnahme-Bildschirm.
//
// Hintergrund: In einer reinen SwiftUI-App fragt iOS die unterstützten
// Ausrichtungen über `AppDelegate.application(_:supportedInterfaceOrientationsFor:)`
// ab — das braucht den Zustand synchron und ohne Umweg über @Observable, deshalb
// dieser kleine, global erreichbare Vermittler. Ohne Sperre würde sich die
// Oberfläche mitten im Take ins (nicht eigens gestaltete) Querformat drehen.
//
// Zwei Quellen statt einer: naives lock()/unlock() pro Quelle würde sich
// gegenseitig überschreiben (Aufnahme endet → hebt fälschlich den noch aktiven
// manuellen Schalter auf). Gesperrt ist das Fenster, solange MINDESTENS eine
// Quelle aktiv ist; die eingefrorene Ausrichtung wird nur beim Übergang
// unlocked→locked neu eingefangen, nicht bei jedem Aufruf.
//
// Bewusst nicht übernommen: TrickCams Sonderbehandlung „kopfüber aus dem
// Querformat" — dort gehört sie zur Icon-Drehung bei festem Hochformat-Layout,
// die EveryCam (noch) nicht hat.
enum RecordingOrientationLock {
    nonisolated(unsafe) private(set) static var mask: UIInterfaceOrientationMask = .all
    nonisolated(unsafe) private static var isRecordingLocked = false
    nonisolated(unsafe) private static var isManuallyLocked = false

    @MainActor
    static func setRecordingLocked(_ locked: Bool) {
        isRecordingLocked = locked
        updateMask()
    }

    @MainActor
    static func setManuallyLocked(_ locked: Bool) {
        isManuallyLocked = locked
        updateMask()
    }

    // `mask` wird unabhängig vom Ergebnis der Szenen-Suche gesetzt — ohne
    // aktive Sperre immer direkt auf `.all` (TrickCam-Bugfix: eine
    // fehlgeschlagene Szenen-Suche ließ eine eingefrorene Querformat-Maske
    // unbegrenzt stehen).
    @MainActor
    private static func updateMask() {
        let scene = activeScene
        if isRecordingLocked || isManuallyLocked {
            if mask == .all, let scene {
                mask = interfaceOrientationMask(for: scene.interfaceOrientation)
            }
        } else {
            mask = .all
        }
        if let scene {
            forceSystemUpdate(in: scene)
        }
    }

    // `.foregroundActive` filtert explizit auf die Szene, die der Nutzer gerade
    // bedient — `connectedScenes.first` kann bei mehreren Szenen die falsche
    // liefern (TrickCam-Feldtest).
    private static var activeScene: UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }

    private static func interfaceOrientationMask(for orientation: UIInterfaceOrientation) -> UIInterfaceOrientationMask {
        switch orientation {
        case .portrait: return .portrait
        case .portraitUpsideDown: return .portraitUpsideDown
        case .landscapeLeft: return .landscapeLeft
        case .landscapeRight: return .landscapeRight
        default: return .all
        }
    }

    // setNeedsUpdateOfSupportedInterfaceOrientations() weist iOS an, die Maske
    // erneut abzufragen. Bis zum obersten präsentierten Controller
    // durchlaufen: liegt ein Sheet (Settings, Vorschau) über dem
    // Aufnahme-Bildschirm, fragt iOS praktisch den obersten, nicht den
    // Root-Controller (TrickCam-Gerätetest).
    @MainActor
    private static func forceSystemUpdate(in scene: UIWindowScene) {
        var controller = scene.windows.first?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        controller?.setNeedsUpdateOfSupportedInterfaceOrientations()
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        RecordingOrientationLock.mask
    }
}
