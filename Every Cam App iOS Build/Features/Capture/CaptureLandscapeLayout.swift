import SwiftUI

// Misst die rechte Kante der linken Spalte bzw. die linke Kante von
// Objektivspalte + rechter Gruppe — CaptureView braucht beide Werte, um den
// Tap-to-Focus-Bereich der Vorschau im Querformat seitlich einzuschränken
// (Gegenstück zu ControlsAreaTopYKey im Hochformat).
struct LandscapeLeftEdgeMaxXKey: PreferenceKey {
    static let defaultValue: CGFloat = -.infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct LandscapeRightGroupMinXKey: PreferenceKey {
    static let defaultValue: CGFloat = .infinity
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = min(value, nextValue())
    }
}

// Aktionen, die nur CaptureView selbst auslösen kann (Sheets, Tab-Wechsel,
// Aufnahme mit aktiver Sammlung).
struct CaptureLandscapeActions {
    let onRecordTap: () -> Void
    let onNewCollection: () -> Void
    let onManageTags: () -> Void
    let onOpenSettings: () -> Void
    let onOpenCollections: () -> Void
    let onShowLastCapture: () -> Void
}

// Querformat-Aufnahme-Layout (Nutzerwunsch, 2026-12-19, nach dem Vorbild von
// TrickCams CaptureLandscapeLayout) — eine eigene Anordnung statt des
// bloß gedrehten Hochformat-Layouts, dessen Zuordnungs-Panel und Steuerung im
// Querformat nicht übereinander passen. CaptureView verzweigt je nach
// Größenklasse; das Hochformat bleibt unverändert.
//
// Links: Blitz/Selbstauslöser/Rotationssperre oben, der Zuordnungs-Knopf auf
// der Höhe mittig. Rechts: eine Spalte auf gemeinsamer Achse (Sammlungen oben,
// Auslöser mittig, Zahnrad/Raster und Foto/Video unten); die Objektive stehen
// als Spalte links daneben. Das Zuordnungs-Panel erscheint als Overlay in
// fester Breite über der Vorschau. Die Bausteine sind dieselben Views wie im
// Hochformat (CaptureIconGroups.swift), damit beide Layouts nicht auseinanderlaufen.
struct CaptureLandscapeLayout: View {
    let viewModel: CaptureViewModel
    let hasActiveCollection: Bool
    let canRecord: Bool
    let isRotationLockEnabled: Bool
    let actions: CaptureLandscapeActions

    private let lensPickerClearance: CGFloat = Layout.spacingL
    private let assignmentPanelWidth: CGFloat = 280
    // Platz links für den Zuordnungs-Knopf (Durchmesser ~69 pt + Rand).
    private let leftColumnInset: CGFloat = 90

    // Breite von Objektivspalte + rechter Gruppe — das Zuordnungs-Panel
    // zentriert sich im Rest dazwischen statt über der Objektivspalte.
    @State private var rightGroupWidth: CGFloat = 0

    private var isCameraReady: Bool { viewModel.cameraStatus == .ready }

    var body: some View {
        ZStack {
            lensPickerAndRightGroup
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)

            if isCameraReady {
                leftColumn
            }
        }
        .padding(.vertical, Layout.spacingM)
        .padding(.trailing, Layout.spacingM + 8)
        .overlay(alignment: .center) {
            if hasActiveCollection && viewModel.isAssignmentPanelExpanded {
                AssignmentPanel(
                    tags: viewModel.activeCollection?.tags ?? [],
                    fixedWidth: assignmentPanelWidth,
                    onAssign: { tag in Task { await viewModel.assign(to: tag) } }
                )
                .padding(.leading, leftColumnInset)
                .padding(.trailing, rightGroupWidth + Layout.spacingM + 8)
            }
        }
        .overlay(alignment: .bottom) {
            bottomCenterHints
        }
    }

    // MARK: - Linke Spalte

    private var leftColumn: some View {
        ZStack(alignment: .topLeading) {
            CaptureTopBar(
                captureKind: viewModel.captureKind,
                isTorchOn: viewModel.cameraService.isTorchOn,
                isPhotoFlashAvailable: viewModel.cameraService.isPhotoFlashAvailable,
                photoFlashMode: viewModel.cameraService.photoFlashMode,
                selfTimerDuration: viewModel.selfTimerDuration,
                isSelfTimerControlEnabled: !viewModel.isRecording && !viewModel.isCapturingPhoto && viewModel.countdownRemaining == nil,
                isRotationLockEnabled: isRotationLockEnabled,
                onToggleTorch: { viewModel.cameraService.toggleTorch() },
                onSelectPhotoFlashMode: { viewModel.cameraService.setPhotoFlashMode($0) },
                onSelectSelfTimer: { viewModel.setSelfTimer($0) },
                onToggleRotationLock: { viewModel.cameraService.toggleRotationLock() }
            )
            // Ohne feste Größe füllt die Leiste die ganze Breite (Spacer) und
            // die gemessene rechte Kante wäre der Bildschirmrand.
            .fixedSize()
            .background(leftEdgeMeasurement)

            if hasActiveCollection {
                AssignmentToggleButton(
                    isExpanded: viewModel.isAssignmentPanelExpanded,
                    unsortedCount: viewModel.unsortedCount,
                    onToggle: { viewModel.toggleAssignmentPanel() }
                )
                .onboardingAnchor(.assignmentTrigger)
                .padding(.leading, Layout.spacingS)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.leading, 0)
    }

    private var leftEdgeMeasurement: some View {
        GeometryReader { geometry in
            Color.clear.preference(key: LandscapeLeftEdgeMaxXKey.self, value: geometry.frame(in: .global).maxX)
        }
    }

    // MARK: - Rechte Gruppe

    private var lensPickerAndRightGroup: some View {
        HStack(spacing: 0) {
            if isCameraReady && !viewModel.cameraService.availableLenses.isEmpty {
                LensPickerPanel(
                    lenses: viewModel.cameraService.availableLenses,
                    activeLensId: viewModel.cameraService.activeLensId,
                    isEnabled: !viewModel.isRecording && viewModel.countdownRemaining == nil,
                    isZoomLocked: viewModel.cameraService.isZoomLocked,
                    zoomLockOrigin: viewModel.cameraService.zoomLockOrigin,
                    isLandscape: true,
                    onSelectLens: { viewModel.selectLens($0) },
                    onToggleZoomLock: { viewModel.toggleZoomLock() }
                )
                .onboardingAnchor(.lensPicker)
                Color.clear.frame(width: lensPickerClearance)
            }
            rightColumn
        }
        .background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: LandscapeRightGroupMinXKey.self, value: geometry.frame(in: .global).minX)
                    .onChange(of: geometry.size.width, initial: true) { _, width in rightGroupWidth = width }
            }
        )
    }

    // Auslöser exakt mittig, unabhängig davon, wie hoch obere und untere
    // Gruppe sind — deshalb als Overlay statt als Spacer-Mitte der VStack.
    private var rightColumn: some View {
        VStack(spacing: Layout.spacingS) {
            if isCameraReady {
                CaptureCollectionIconGroup(
                    hasActiveCollection: hasActiveCollection,
                    onNewCollection: actions.onNewCollection,
                    onManageTags: actions.onManageTags
                )
                CollectionAccessButton(action: actions.onOpenCollections)
                    .onboardingAnchor(.collectionAccess)
            }

            Spacer(minLength: 0)

            if isCameraReady {
                CaptureSettingsIconGroup(
                    recordingMode: viewModel.recordingMode,
                    captureKind: viewModel.captureKind,
                    isCropGuideVisible: viewModel.isCropGuideVisible,
                    isCompositionGridVisible: viewModel.isCompositionGridVisible,
                    onOpenSettings: actions.onOpenSettings,
                    onToggleCropGuide: { viewModel.toggleCropGuide() },
                    onToggleCompositionGrid: { viewModel.toggleCompositionGrid() }
                )
                HStack(spacing: Layout.spacingS) {
                    CaptureKindToggle(
                        kind: viewModel.captureKind,
                        isEnabled: !viewModel.isRecording && !viewModel.isCapturingPhoto && viewModel.countdownRemaining == nil,
                        onSelect: { viewModel.setCaptureKind($0) }
                    )
                    .onboardingAnchor(.captureKind)

                    if viewModel.cameraService.isFrontCameraAvailable {
                        CameraSwitchButton(
                            cameraPosition: viewModel.cameraService.cameraPosition,
                            isEnabled: !viewModel.isRecording,
                            onToggle: { viewModel.toggleCameraPosition() }
                        )
                    }
                }
            }
        }
        .overlay {
            RecordButton(
                captureKind: viewModel.captureKind,
                isRecording: viewModel.isRecording,
                isEnabled: canRecord,
                action: actions.onRecordTap
            )
            .onboardingAnchor(.recordButton)
        }
    }

    // MARK: - Hinweise unten mittig

    private var bottomCenterHints: some View {
        VStack(spacing: Layout.spacingS) {
            CaptureHints(
                hasActiveCollection: hasActiveCollection,
                hasAnyCollections: viewModel.hasAnyCollections,
                isProcessingCrop: viewModel.isProcessingCrop,
                isLowOnStorage: viewModel.lowStorageHint
            )

            if viewModel.isRecording, let startDate = viewModel.recordingStartDate {
                RecordingTimerBadge(startDate: startDate)
                    .transition(.opacity)
                    .animation(Layout.panelAnimation, value: viewModel.isRecording)
            } else if isCameraReady, let item = viewModel.lastCaptureItem {
                LastCaptureBadge(
                    item: item,
                    loadThumbnail: { await viewModel.thumbnailURL(for: item) },
                    onTap: actions.onShowLastCapture
                )
            }
        }
        .padding(.bottom, Layout.spacingM)
    }
}
