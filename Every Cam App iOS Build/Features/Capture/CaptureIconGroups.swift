import AVFoundation
import SwiftUI

// Die drei Icon-Gruppen der Steuerung, einmal definiert und von Hochformat
// (CaptureControlsRow) wie Querformat (CaptureLandscapeLayout) benutzt —
// ausgelagert aus CaptureControlsRow, damit beide Layouts dieselben
// Kapseln, Tipp-Flächen und Tour-Anker zeigen und nicht auseinanderlaufen
// (Nutzerwunsch, 2026-12-19).

enum CaptureIconMetrics {
    // Alle runden Icon-Buttons insgesamt rund 3,5% größer als ursprünglich
    // (aus TrickCam übernommen: erst 9% größer für bessere Tipp-Fläche, dann
    // wieder 5% kleiner — 1,09 × 0,95) — Foto/Video, Sammlungen und der
    // Aufnahmeknopf bleiben unverändert.
    static let iconSize: CGFloat = Layout.minTapTarget * 1.09 * 0.95
    static let iconSpacing: CGFloat = 4
}

// Zahnrad, Crop-Hilfsraster (nur Dual-Video) und Komposition-Raster.
struct CaptureSettingsIconGroup: View {
    let recordingMode: RecordingMode
    let captureKind: CaptureKind
    let isCropGuideVisible: Bool
    let isCompositionGridVisible: Bool
    let onOpenSettings: () -> Void
    let onToggleCropGuide: () -> Void
    let onToggleCompositionGrid: () -> Void

    private let iconSize = CaptureIconMetrics.iconSize

    var body: some View {
        HStack(spacing: CaptureIconMetrics.iconSpacing) {
            Button(action: onOpenSettings) {
                Image(systemName: "gearshape")
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: iconSize, height: iconSize)
            }
            .buttonStyle(ShapedControlButtonStyle())
            .onboardingAnchor(.settingsGear)
            .accessibilityLabel("Einstellungen öffnen")

            // Nur im Dual-Video-Modus — zeigt den konkreten Crop-Ausschnitt,
            // den es außerhalb von Dual gar nicht gibt (spec.md §7.4) und der
            // für Fotos nie existiert (SPEC.md §4.2). Seit Phase 4 ohne
            // sichtbaren Umschalter faktisch immer false.
            if recordingMode == .dual && captureKind == .video {
                CropGuideToggle(isActive: isCropGuideVisible, size: iconSize, onToggle: onToggleCropGuide)
            }

            // In beiden Modi verfügbar (aus TrickCam übernommen) — allgemeine
            // Bildkomposition, unabhängig vom Crop-Ausschnitt.
            CompositionGridToggle(isActive: isCompositionGridVisible, size: iconSize, onToggle: onToggleCompositionGrid)
                .onboardingAnchor(.compositionGrid)
        }
        .padding(.horizontal, Layout.spacingS)
        .frame(minHeight: Layout.minTapTarget)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Theme.borderSubtle, lineWidth: 1))
    }
}

// Plus (neue Sammlung) und — mit aktiver Sammlung — Tags verwalten.
struct CaptureCollectionIconGroup: View {
    let hasActiveCollection: Bool
    let onNewCollection: () -> Void
    let onManageTags: () -> Void

    private let iconSize = CaptureIconMetrics.iconSize

    var body: some View {
        HStack(spacing: CaptureIconMetrics.iconSpacing) {
            Button(action: onNewCollection) {
                Image(systemName: "plus")
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: iconSize, height: iconSize)
            }
            .buttonStyle(ShapedControlButtonStyle())
            .onboardingAnchor(.newCollection)
            .accessibilityLabel("Neue Sammlung anlegen")

            if hasActiveCollection {
                Button(action: onManageTags) {
                    Image(systemName: "person.badge.plus")
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: iconSize, height: iconSize)
                }
                .buttonStyle(ShapedControlButtonStyle())
                .onboardingAnchor(.manageTags)
                .accessibilityLabel("Tags verwalten")
            }
        }
        .padding(.horizontal, Layout.spacingS)
        .frame(minHeight: Layout.minTapTarget)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Theme.borderSubtle, lineWidth: 1))
    }
}

// Selfie-Kamera-Umschaltung (Nutzerwunsch) — ein eigener Kreis; die
// Platzierungs-Historie steht an CaptureControlsRow.cameraPosition.
struct CameraSwitchButton: View {
    let cameraPosition: AVCaptureDevice.Position
    let isEnabled: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            Image(systemName: "camera.rotate.fill")
                .foregroundStyle(Theme.textPrimary)
                .frame(width: Layout.minTapTarget, height: Layout.minTapTarget)
        }
        .buttonStyle(ShapedControlButtonStyle())
        .background(.ultraThinMaterial, in: Circle())
        .overlay(Circle().stroke(Theme.borderSubtle, lineWidth: 1))
        .onboardingAnchor(.cameraSwitch)
        .accessibilityLabel(cameraPosition == .back ? "Zur Frontkamera wechseln" : "Zur Rückkamera wechseln")
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.4)
    }
}
