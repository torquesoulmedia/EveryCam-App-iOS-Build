import Foundation

/// Entscheidet über den einen erlaubten automatischen Neustart nach einem
/// Laufzeitfehler, nach dem die Session stillsteht. Aus TrickCam übernommen
/// (dort `-11800` belegt: die Vorschau blieb stehen, bis die App den
/// Vordergrund neu betrat) und um `-11819` (`mediaServicesWereReset`)
/// ergänzt — dort empfiehlt Apples AVCam-Beispiel ebenfalls einen
/// Session-Neustart. Rein und ohne AVFoundation, damit jede Reihenfolge per
/// Unit-Test prüfbar ist; der CameraService liefert den Zustand und führt die
/// Entscheidung auf der sessionQueue aus.
///
/// Die Vormerkung bleibt bestehen, bis der Neustart tatsächlich ausgeführt
/// wurde oder hinfällig ist — ein konkurrierender, gescheiterter
/// Neustartversuch auf anderem Weg (Mindestabstand) verwirft sie nicht.
nonisolated struct RuntimeErrorRestartPlanner {
    /// Automatisch wiederhergestellt werden nur diese beiden Fehler:
    /// `-11800` (AVError.unknown, in TrickCam belegt) und `-11819`
    /// (AVError.mediaServicesWereReset).
    static let recoverableCodes: Set<Int> = [-11800, -11819]
    /// Meldung und Session-Stopp kommen nicht in fester Reihenfolge — so
    /// lange nach der Meldung wird auf den Stopp gewartet.
    static let stopWindow: TimeInterval = 2.0

    struct Pending: Equatable {
        let code: Int
        let stopDeadline: TimeInterval
        var sawStopped = false
    }

    struct State {
        var now: TimeInterval
        var isRunning: Bool
        var isExpectedToRun: Bool
        var isAppActive: Bool
        var isRecorderBusy: Bool
        var isConfigurationOpen: Bool
        var isRestartInFlight: Bool
        var lastRestartAttempt: TimeInterval
        var restartCooldown: TimeInterval
    }

    enum Decision: Equatable {
        /// Session läuft noch; auf den Stopp warten (bis `stopDeadline`).
        case waitForStop
        /// Session lief über das Stopp-Fenster hinaus weiter — kein Neustart nötig.
        case notNeeded
        /// Session läuft nach einem Stopp wieder (anderer Weg) — hinfällig.
        case alreadyRunningAgain
        /// Kamera soll gar nicht laufen — hinfällig.
        case notExpected
        /// Später erneut prüfen (Grund für das Log, Wartezeit in Sekunden).
        case wait(reason: String, recheckAfter: TimeInterval)
        /// Jetzt neu starten; danach ist die Vormerkung erledigt.
        case restartNow
    }

    static func isRecoverable(code: Int) -> Bool {
        recoverableCodes.contains(code)
    }

    static func newPending(code: Int, now: TimeInterval) -> Pending {
        Pending(code: code, stopDeadline: now + stopWindow)
    }

    /// Entscheidung plus aktualisierte Vormerkung (`sawStopped`). Bei
    /// `notNeeded`, `alreadyRunningAgain`, `notExpected` und nach einem
    /// ausgeführten `restartNow` verwirft der Aufrufer die Vormerkung.
    static func decide(_ pending: Pending, _ state: State) -> (Decision, Pending) {
        var pending = pending
        if state.isRunning {
            if pending.sawStopped { return (.alreadyRunningAgain, pending) }
            if state.now >= pending.stopDeadline { return (.notNeeded, pending) }
            return (.waitForStop, pending)
        }
        pending.sawStopped = true
        guard state.isExpectedToRun else { return (.notExpected, pending) }
        if state.isRecorderBusy || state.isConfigurationOpen {
            return (.wait(reason: "zurückgestellt — Aufnahme/Stopp-Abgleich=\(state.isRecorderBusy) Konfiguration offen=\(state.isConfigurationOpen)", recheckAfter: 0.5), pending)
        }
        guard state.isAppActive else {
            return (.wait(reason: "wartet auf aktive App", recheckAfter: 0.5), pending)
        }
        let cooldownLeft = state.restartCooldown - (state.now - state.lastRestartAttempt)
        if state.isRestartInFlight || cooldownLeft > 0 {
            return (.wait(reason: "wartet auf Mindestabstand/anderen Neustart", recheckAfter: max(cooldownLeft, 0.1) + 0.05), pending)
        }
        return (.restartNow, pending)
    }
}
