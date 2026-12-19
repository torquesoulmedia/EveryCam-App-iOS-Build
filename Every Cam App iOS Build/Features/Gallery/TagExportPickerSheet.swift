import SwiftUI

// Tag-Mehrfachauswahl für den Export (Nutzerwunsch, 2026-12-19, aus TrickCams
// „Export nach Person" übernommen) — ein Auswahl-Sheet statt eines
// Menüeintrags pro Tag, damit das Export-Menü auch bei vielen Tags
// übersichtlich bleibt. Zeigt nur Tags mit mindestens einer Aufnahme
// (GalleryViewModel.tagsWithCaptures) — ein leerer Tag hätte hier nichts zu
// exportieren. Ziel wahlweise die Dateien-App (derselbe Dokumenten-Picker wie
// „Sammlung exportieren") oder das Album der Fotos-App.
struct TagExportPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let tags: [Tag]
    let captureCount: (Tag) -> Int
    let selectedTagIds: Set<UUID>
    let onToggle: (UUID) -> Void
    let onExportToFiles: () -> Void
    let onExportToPhotos: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Tags") {
                    ForEach(tags) { tag in
                        Button {
                            onToggle(tag.id)
                        } label: {
                            HStack {
                                Text(tag.name)
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Text("\(captureCount(tag))")
                                    .foregroundStyle(Theme.textSecondary)
                                // Platz für das Häkchen immer reservieren, damit
                                // die Zahl beim Auswählen nicht springt.
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.textPrimary)
                                    .opacity(selectedTagIds.contains(tag.id) ? 1 : 0)
                            }
                            .frame(minHeight: Layout.minTapTarget)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(ShapedControlButtonStyle())
                        .accessibilityLabel(tag.name)
                        .accessibilityAddTraits(selectedTagIds.contains(tag.id) ? [.isSelected] : [])
                    }
                }
                .listRowBackground(Theme.surfacePanel)

                Section {
                    Button("In Dateien exportieren", action: onExportToFiles)
                        .disabled(selectedTagIds.isEmpty)
                    Button("In Fotos exportieren", action: onExportToPhotos)
                        .disabled(selectedTagIds.isEmpty)
                }
                .listRowBackground(Theme.surfacePanel)
            }
            .tint(Theme.textPrimary)
            .scrollContentBackground(.hidden)
            .background(Theme.backgroundPrimary)
            .navigationTitle("Nach Tag exportieren")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    TagExportPickerSheet(
        tags: [Tag(id: UUID(), name: "Oma"), Tag(id: UUID(), name: "Kuchen")],
        captureCount: { _ in 3 },
        selectedTagIds: [],
        onToggle: { _ in },
        onExportToFiles: {},
        onExportToPhotos: {}
    )
    .preferredColorScheme(.light)
}
