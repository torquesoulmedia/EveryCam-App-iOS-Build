import SwiftUI

// Für Kamera-Bedienelemente, deren Label die Form (Kreis/Kapsel) schon selbst
// zeichnet oder die auf einer gemeinsamen Material-Kapsel sitzen (SPEC.md
// §6.3). Ohne eigenen ButtonStyle legt die iOS-Bedienungshilfe „Tastenformen“
// hinter jeden Button eine zusätzliche, größere Form samt Innenabstand — die
// Labels bekommen dadurch weniger Breite und werden abgeschnitten („…“ statt
// „Foto“, „Vi…“ statt „Video“), die Controls schieben sich ineinander
// (Nutzer-Feldtest, iPhone 15 Pro Max, 2026-08-05/06; im Simulator mit
// aktivierten Tastenformen nachgestellt, auch schon bei 402 pt). Dieselbe
// Ursache hatte TrickCam am 2026-10-11 — Stil dort übernommen, ohne den
// Zusatzkreis für Knöpfe ohne eigene Form (in EveryCam sitzen Icons ohnehin in
// Kapsel-Gruppen). Drück-Rückmeldung wie dort.
struct ShapedControlButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Volle Fläche antippbar wie beim Standardstil — ein eigener Stil
            // ließe sonst nur die gezeichneten Pixel reagieren (Icon-Linien,
            // Text des inaktiven Segments).
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.85 : 1.0)
    }
}
