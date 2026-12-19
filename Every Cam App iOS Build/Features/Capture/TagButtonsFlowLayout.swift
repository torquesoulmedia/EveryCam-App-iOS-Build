import SwiftUI

// Ersetzt ein LazyVGrid mit .adaptive-Spalten (Hintergrund des
// Zuordnungs-Panels muss sich der Tag-Zahl anpassen). .adaptive füllt
// grundsätzlich die komplette angebotene Breite mit so vielen Spalten wie
// passen — bei wenigen Tags blieb das Panel dadurch unnötig breit, nur die
// Höhe wuchs mit. Dieser eigene, nicht-lazy Umbruch misst jeden Button vorab,
// bricht nach spätestens `maxPerRow` Buttons (oder früher, wenn die Breite
// nicht reicht) um und zentriert jede Zeile — dadurch schrumpft/wächst der Hintergrund
// in AssignmentPanel (VStack + .background) in beide Richtungen exakt mit der
// Tag-Zahl, alle Buttons bleiben sichtbar.
struct TagButtonsFlowLayout: SwiftUI.Layout {
    var spacing: CGFloat = Layout.spacingS
    var maxPerRow: Int = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout ()) -> CGSize {
        let rows = rows(for: Array(subviews), maxWidth: proposal.width ?? .infinity)
        guard !rows.isEmpty else { return .zero }
        let width = rows.map(\.width).max() ?? 0
        let height = rows.map(\.height).reduce(0, +) + CGFloat(rows.count - 1) * spacing
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: LayoutSubviews, cache: inout ()) {
        let items = Array(subviews)
        var y = bounds.minY
        for row in rows(for: items, maxWidth: bounds.width) {
            // Jede Zeile zentriert unter der breitesten Zeile ("Felder...
            // immer zentriert anzeigen", aus TrickCam übernommen).
            var x = bounds.minX + (bounds.width - row.width) / 2
            for (offset, itemIndex) in row.indices.enumerated() {
                let size = row.sizes[offset]
                items[itemIndex].place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Row {
        var indices: Range<Int>
        var sizes: [CGSize]
        var width: CGFloat
        var height: CGFloat
    }

    // Bricht nach spätestens `maxPerRow` Buttons um — und zusätzlich, sobald
    // der nächste Button die angebotene Breite sprengen würde (Querformat,
    // Nutzerwunsch 2026-12-19: das Panel ist dort nur 280 pt breit; vorher
    // lief die vierte Spalte über den Rand hinaus). Ein einzelner Button, der
    // allein breiter ist als die Zeile, bleibt trotzdem in seiner Zeile.
    private func rows(for items: [LayoutSubviews.Element], maxWidth: CGFloat) -> [Row] {
        var rows: [Row] = []
        var rowStart = 0
        var sizes: [CGSize] = []
        var width: CGFloat = 0
        for (index, item) in items.enumerated() {
            let size = item.sizeThatFits(.unspecified)
            let widthWithItem = sizes.isEmpty ? size.width : width + spacing + size.width
            if !sizes.isEmpty && (sizes.count == maxPerRow || widthWithItem > maxWidth) {
                rows.append(Row(indices: rowStart..<index, sizes: sizes, width: width, height: sizes.map(\.height).max() ?? 0))
                rowStart = index
                sizes = []
                width = 0
            }
            width = sizes.isEmpty ? size.width : width + spacing + size.width
            sizes.append(size)
        }
        if !sizes.isEmpty {
            rows.append(Row(indices: rowStart..<items.count, sizes: sizes, width: width, height: sizes.map(\.height).max() ?? 0))
        }
        return rows
    }
}
