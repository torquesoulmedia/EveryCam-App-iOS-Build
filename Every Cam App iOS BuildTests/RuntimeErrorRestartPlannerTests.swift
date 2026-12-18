import Testing
@testable import Every_Cam_App_iOS_Build

struct RuntimeErrorRestartPlannerTests {

    private func state(now: Double = 10, isRunning: Bool = false, isExpectedToRun: Bool = true, isAppActive: Bool = true,
                       isRecorderBusy: Bool = false, isConfigurationOpen: Bool = false, isRestartInFlight: Bool = false,
                       lastRestartAttempt: Double = 0) -> RuntimeErrorRestartPlanner.State {
        .init(now: now, isRunning: isRunning, isExpectedToRun: isExpectedToRun, isAppActive: isAppActive,
              isRecorderBusy: isRecorderBusy, isConfigurationOpen: isConfigurationOpen, isRestartInFlight: isRestartInFlight,
              lastRestartAttempt: lastRestartAttempt, restartCooldown: 2)
    }

    // EveryCam erweitert die TrickCam-Vorgabe (nur -11800) um -11819
    // (mediaServicesWereReset) — alles andere bleibt bewusst unangetastet.
    @Test func onlyUnknownAndMediaServicesResetAreRecoverable() {
        #expect(RuntimeErrorRestartPlanner.isRecoverable(code: -11800))
        #expect(RuntimeErrorRestartPlanner.isRecoverable(code: -11819))
        #expect(!RuntimeErrorRestartPlanner.isRecoverable(code: -11803))
    }

    @Test func reportBeforeStopWaitsThenRestartsAfterStop() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (first, afterFirst) = RuntimeErrorRestartPlanner.decide(pending, state(now: 10.1, isRunning: true))
        #expect(first == .waitForStop)
        let (second, _) = RuntimeErrorRestartPlanner.decide(afterFirst, state(now: 10.4, isRunning: false))
        #expect(second == .restartNow)
    }

    @Test func noStopWithinWindowMeansNoRestart() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (decision, _) = RuntimeErrorRestartPlanner.decide(pending, state(now: 12.1, isRunning: true))
        #expect(decision == .notNeeded)
    }

    @Test func runningAgainAfterStopDropsPending() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (busy, afterBusy) = RuntimeErrorRestartPlanner.decide(pending, state(now: 10.2, isRecorderBusy: true))
        #expect(busy != .restartNow)
        #expect(afterBusy.sawStopped)
        let (decision, _) = RuntimeErrorRestartPlanner.decide(afterBusy, state(now: 11, isRunning: true))
        #expect(decision == .alreadyRunningAgain)
    }

    @Test func deferredDuringRecordingDrainAndConfiguration() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        for busy in [state(isRecorderBusy: true), state(isConfigurationOpen: true)] {
            let (decision, _) = RuntimeErrorRestartPlanner.decide(pending, busy)
            guard case .wait = decision else {
                Issue.record("erwartet Warten, war \(decision)")
                continue
            }
        }
    }

    @Test func concurrentFailedRestartElsewhereKeepsPendingAndRetriesAfterCooldown() {
        // Regression (Prüfinstanz 2026-10-13): ein anderer Weg versucht einen
        // Neustart, scheitert (Session steht weiter) und setzt den
        // Mindestabstand. Die Vormerkung darf dadurch nicht verloren gehen —
        // nach Ablauf des Mindestabstands wird genau einmal neu gestartet.
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (blocked, afterBlocked) = RuntimeErrorRestartPlanner.decide(pending, state(now: 10.3, lastRestartAttempt: 10.2))
        guard case .wait(_, let recheck) = blocked else {
            Issue.record("erwartet Warten auf Mindestabstand, war \(blocked)")
            return
        }
        #expect(recheck > 1.8 && recheck < 2.0)
        let (inFlight, afterInFlight) = RuntimeErrorRestartPlanner.decide(afterBlocked, state(now: 12.3, isRestartInFlight: true, lastRestartAttempt: 10.2))
        guard case .wait = inFlight else {
            Issue.record("erwartet Warten auf laufenden Neustart, war \(inFlight)")
            return
        }
        let (decision, _) = RuntimeErrorRestartPlanner.decide(afterInFlight, state(now: 12.4, lastRestartAttempt: 10.2))
        #expect(decision == .restartNow)
    }

    @Test func inactiveAppWaitsInsteadOfDropping() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (decision, _) = RuntimeErrorRestartPlanner.decide(pending, state(isAppActive: false))
        guard case .wait = decision else {
            Issue.record("erwartet Warten auf aktive App, war \(decision)")
            return
        }
    }

    @Test func cameraNotExpectedToRunDropsPending() {
        let pending = RuntimeErrorRestartPlanner.newPending(code: -11800, now: 10)
        let (decision, _) = RuntimeErrorRestartPlanner.decide(pending, state(isExpectedToRun: false))
        #expect(decision == .notExpected)
    }
}
