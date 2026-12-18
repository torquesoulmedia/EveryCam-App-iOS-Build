import SwiftUI

// Persistenter Rotationssperre-Umschalter (aus TrickCam übernommen, Nutzerwunsch
// 2026-12-19) — hält die Oberfläche in der aktuellen Haltung, siehe
// RecordingOrientationLock. Teilt sich RasterToggleButtonStyle mit den
// übrigen Icon-Umschaltern, damit alle optisch gleich wirken: aktiv/inaktiv
// zeigt sich nur über die Icon-Opazität, nicht über Farbe (CLAUDE.md §6.2).
struct RotationLockToggle: View {
    let isActive: Bool
    var size: CGFloat = Layout.minTapTarget
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            Image(systemName: isActive ? "lock.rotation" : "lock.rotation.open")
        }
        .buttonStyle(RasterToggleButtonStyle(isActive: isActive, size: size))
        .accessibilityLabel(isActive ? "Rotationssperre deaktivieren" : "Rotationssperre aktivieren")
    }
}

#Preview {
    ZStack {
        Theme.backgroundPrimary.ignoresSafeArea()
        VStack(spacing: 24) {
            RotationLockToggle(isActive: true, onToggle: {})
            RotationLockToggle(isActive: false, onToggle: {})
        }
    }
}
