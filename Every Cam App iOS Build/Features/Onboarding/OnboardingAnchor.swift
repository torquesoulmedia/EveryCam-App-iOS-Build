import SwiftUI

// Sammelt die globalen Bildschirm-Rahmen der echten Icons, die die
// Einführungstour spotlightet (aus TrickCam übernommen) — ein Dictionary statt
// eines einzelnen Werts, da mehrere Icons gleichzeitig im View-Baum stehen.
struct OnboardingAnchorPreferenceKey: PreferenceKey {
    static var defaultValue: [OnboardingStep: CGRect] = [:]
    static func reduce(value: inout [OnboardingStep: CGRect], nextValue: () -> [OnboardingStep: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

extension View {
    /// Meldet den globalen Rahmen dieser View unter `step` — OnboardingOverlay
    /// legt das Spotlight damit exakt um das tatsächliche Icon, statt eine
    /// feste Position zu raten.
    ///
    /// Abweichung von TrickCam: dort muss der Aufrufer `.offset`-Versätze
    /// erneut angeben (TrickCam-Gerätetest). Hier nicht — im Simulator
    /// (iOS 26.5) enthält `frame(in: .global)` Versätze auf der View selbst
    /// und auf Vorfahren bereits; ein zusätzlicher Versatz verschob die
    /// Spotlights um genau diesen Betrag (Auslöser −37 pt, untere Reihe −9 pt).
    func onboardingAnchor(_ step: OnboardingStep) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear.preference(
                    key: OnboardingAnchorPreferenceKey.self,
                    value: [step: geometry.frame(in: .global)]
                )
            }
        )
    }
}
