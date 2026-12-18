import SwiftUI

// „Letzte Aufnahme"-Miniatur über dem Auslöser (Nutzerwunsch, 2026-12-19, aus
// TrickCams „Letzter Clip"-Badge übernommen) — Vorbild ist der
// „letztes Foto"-Button der nativen Kamera-App. Sitzt im selben Slot wie
// RecordingTimerBadge (SPEC.md §7), solange keine Aufnahme läuft. Reines
// Thumbnail ohne Textlabel, abgerundetes Quadrat; Tippen öffnet die Aufnahme
// direkt in der Vollbild-Vorschau.
struct LastCaptureBadge: View {
    // `.accessibilityLabel(String)` löst nicht automatisch über den
    // String-Katalog auf — deshalb hier explizit über die aktuelle
    // Umgebungs-Locale aufgelöst (wie ClipThumbnail).
    @Environment(\.locale) private var locale

    let item: GalleryThumbnailItem
    let loadThumbnail: () async -> URL?
    let onTap: () -> Void

    @State private var image: UIImage?

    // Wie CaptureControlsRow.iconSize (Layout.minTapTarget × 1,09 × 0,95) —
    // optisch im selben Größenbereich wie die runden Icon-Buttons.
    private static let size: CGFloat = Layout.minTapTarget * 1.09 * 0.95

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: Layout.cornerRadius)
                    .fill(Theme.surfacePanel.opacity(0.6))
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: Self.size, height: Self.size)
                        .clipShape(RoundedRectangle(cornerRadius: Layout.cornerRadius))
                }
            }
            .frame(width: Self.size, height: Self.size)
            .clipped()
            .overlay(RoundedRectangle(cornerRadius: Layout.cornerRadius).stroke(Theme.borderSubtle, lineWidth: 1))
        }
        .buttonStyle(ShapedControlButtonStyle())
        .accessibilityLabel(LocalizedStringResolver.string("Letzte Aufnahme ansehen", locale: locale))
        .task(id: item.id) {
            image = nil
            guard let url = await loadThumbnail(), let data = await Self.readData(from: url) else { return }
            image = UIImage(data: data)
        }
    }

    nonisolated private static func readData(from url: URL) async -> Data? {
        try? Data(contentsOf: url)
    }
}

#Preview {
    ZStack {
        Theme.backgroundPrimary.ignoresSafeArea()
        LastCaptureBadge(
            item: GalleryThumbnailItem(captureId: UUID(), kind: .photo, variant: .single, relativeVideoPath: "x.heic", formatLabel: nil),
            loadThumbnail: { nil },
            onTap: {}
        )
    }
}
