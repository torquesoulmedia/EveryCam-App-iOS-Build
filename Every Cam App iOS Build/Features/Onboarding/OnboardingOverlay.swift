import SwiftUI

// Adaptive Einführungstour über dem Aufnahme-Bildschirm (aus TrickCam
// übernommen, Nutzerwunsch 2026-12-19). Ist das Ziel des aktuellen Schritts
// gerade gerendert (OnboardingAnchor.swift), zeigt sich ein Spotlight —
// abgedunkelte Fläche mit Ausschnitt exakt um das Icon — samt Karte direkt
// daneben. Sonst erscheint eine reine, mittige Info-Karte.
//
// Abweichung von TrickCam: Die Karte wird nicht mit geschätzten festen
// Abständen (±170/220 pt) positioniert, sondern bündig an den Rahmen des
// Icons gesetzt — bei acht Sprachen schwankt die Texthöhe stark, ein fester
// Abstand ließ dort die Karte ins Spotlight ragen (TrickCam-Gerätetest).
struct OnboardingOverlay: View {
    let anchors: [OnboardingStep: CGRect]
    let onFinished: () -> Void

    @State private var stepIndex = 0
    // Gemessene Kartenhöhe — für die seitliche Platzierung im Querformat, wo
    // die Karte vertikal am Icon zentriert und an den Rand geklemmt wird.
    @State private var cardHeight: CGFloat = 220

    private var steps: [OnboardingStep] { OnboardingStep.allCases }
    private var currentStep: OnboardingStep { steps[stepIndex] }
    private var isLastStep: Bool { stepIndex == steps.count - 1 }

    private static let cardMaxWidth: CGFloat = 300
    private static let edgeInset: CGFloat = Layout.spacingM
    private static let cardGap: CGFloat = Layout.spacingM

    var body: some View {
        GeometryReader { geometry in
            // Anker kommen als GLOBALE Koordinaten, die Positionierung unten
            // arbeitet ELTERN-relativ — nur identisch, wenn dieser Reader bei
            // globalem (0,0) beginnt, was bei einem `.overlay` im
            // CaptureView-Layout nicht garantiert ist (TrickCam-Bugfix).
            let containerOrigin = geometry.frame(in: .global).origin
            ZStack {
                if let globalAnchor = anchors[currentStep] {
                    let anchor = CGRect(
                        x: globalAnchor.origin.x - containerOrigin.x,
                        y: globalAnchor.origin.y - containerOrigin.y,
                        width: globalAnchor.width,
                        height: globalAnchor.height
                    )
                    spotlight(around: anchor)
                    tooltipCard(near: anchor, in: geometry.size)
                } else {
                    Theme.textPrimary.opacity(0.75).ignoresSafeArea()
                    infoCard
                }

                skipButton
            }
        }
        // Modal: VoiceOver erreicht nur die Tour, nicht die verdeckten
        // Bedienelemente darunter; Taps auf die abgedunkelte Fläche fallen
        // nicht auf Auslöser, Objektive & Co. durch.
        .contentShape(Rectangle())
        .onTapGesture {}
        .accessibilityAddTraits(.isModal)
        .transition(.opacity)
        .animation(Layout.panelAnimation, value: stepIndex)
    }

    private func spotlight(around anchor: CGRect) -> some View {
        ZStack {
            Theme.textPrimary.opacity(0.75)
            RoundedRectangle(cornerRadius: Layout.cornerRadius)
                .frame(width: anchor.width + Layout.spacingM, height: anchor.height + Layout.spacingM)
                .position(x: anchor.midX, y: anchor.midY)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
        .ignoresSafeArea()
    }

    // Unterhalb des Icons, sofern darunter mehr Platz ist als darüber — sonst
    // oberhalb. Bündig am Icon-Rahmen statt über geschätzte Abstände.
    @ViewBuilder
    private func tooltipCard(near anchor: CGRect, in size: CGSize) -> some View {
        if size.width > size.height {
            sideCard(near: anchor, in: size)
        } else {
            verticalCard(near: anchor, in: size)
        }
    }

    // Querformat (Nutzerwunsch, 2026-12-19): oberhalb/unterhalb des Icons ist
    // bei ~400 pt Höhe kein Platz für die Karte — sie sitzt stattdessen
    // seitlich (auf der Seite mit mehr Platz), vertikal am Icon zentriert und
    // an den Rand geklemmt.
    private func sideCard(near anchor: CGRect, in size: CGSize) -> some View {
        let cardWidth = min(Self.cardMaxWidth, size.width / 2 - 2 * Self.edgeInset)
        let gap = Layout.spacingM / 2 + Self.cardGap
        let placeRight = size.width - anchor.maxX >= anchor.minX
        let centerX = placeRight
            ? anchor.maxX + gap + cardWidth / 2
            : anchor.minX - gap - cardWidth / 2
        let minY = Self.edgeInset + cardHeight / 2
        let maxY = size.height - Self.edgeInset - cardHeight / 2
        let centerY = min(max(anchor.midY, minY), max(minY, maxY))
        return card(width: cardWidth)
            .background(GeometryReader { proxy in
                Color.clear.onAppear { cardHeight = proxy.size.height }
                    .onChange(of: proxy.size.height) { _, height in cardHeight = height }
            })
            .position(x: centerX, y: centerY)
    }

    private func verticalCard(near anchor: CGRect, in size: CGSize) -> some View {
        let cardWidth = min(Self.cardMaxWidth, size.width - 2 * Self.edgeInset)
        let leading = min(max(anchor.midX - cardWidth / 2, Self.edgeInset), size.width - cardWidth - Self.edgeInset)
        let showBelow = size.height - anchor.maxY >= anchor.minY
        return card(width: cardWidth)
            .padding(.leading, leading)
            .padding(.top, showBelow ? anchor.maxY + Layout.spacingM / 2 + Self.cardGap : 0)
            .padding(.bottom, showBelow ? 0 : size.height - anchor.minY + Layout.spacingM / 2 + Self.cardGap)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: showBelow ? .topLeading : .bottomLeading)
    }

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: Layout.spacingS) {
            Image(systemName: currentStep.fallbackSystemImage)
                .font(.system(size: 34))
                .foregroundStyle(Theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, Layout.spacingS)
            cardContent
        }
        .padding(Layout.spacingL)
        .frame(maxWidth: 320, alignment: .leading)
        .background(Theme.surfacePanel, in: RoundedRectangle(cornerRadius: Layout.cornerRadius))
    }

    private func card(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: Layout.spacingS) {
            cardContent
        }
        .padding(Layout.spacingM)
        .frame(width: width, alignment: .leading)
        .background(Theme.surfacePanel, in: RoundedRectangle(cornerRadius: Layout.cornerRadius))
    }

    @ViewBuilder
    private var cardContent: some View {
        Text(currentStep.title)
            .font(Typography.body.weight(.semibold))
            .foregroundStyle(Theme.textPrimary)
        Text(currentStep.message)
            .font(Typography.body)
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
        HStack {
            Text(verbatim: "\(stepIndex + 1) / \(steps.count)")
                .font(Typography.caption)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Button(isLastStep ? "Fertig" : "Weiter") {
                if isLastStep {
                    onFinished()
                } else {
                    stepIndex += 1
                }
            }
            .buttonStyle(ShapedControlButtonStyle())
            .font(Typography.buttonLabel)
            .foregroundStyle(Theme.textPrimary)
            .frame(minWidth: Layout.minTapTarget, minHeight: Layout.minTapTarget)
        }
        .padding(.top, Layout.spacingS)
    }

    private var skipButton: some View {
        VStack {
            HStack {
                Spacer()
                Button("Überspringen") {
                    onFinished()
                }
                .buttonStyle(ShapedControlButtonStyle())
                .font(Typography.buttonLabel)
                .foregroundStyle(Theme.backgroundPrimary)
                .frame(minHeight: Layout.minTapTarget)
                .padding(.horizontal, Layout.spacingM)
            }
            Spacer()
        }
    }
}

// Startet die Tour beim ersten Start bzw. nach „Einführung erneut anzeigen"
// und blendet sie über dem Aufnahme-Bildschirm ein. Eigener Modifier, damit
// CaptureView.body nicht noch länger wird (Type-Checker, CLAUDE.md §5.4).
struct OnboardingPresentation: ViewModifier {
    let settingsStore: SettingsStore
    let canStart: Bool
    let anchors: [OnboardingStep: CGRect]
    @Binding var isShowing: Bool

    func body(content: Content) -> some View {
        content
            // Wartet zusätzlich eine kurze Pufferzeit, bis jedes Icon seinen
            // Anker gemeldet hat (TrickCam-Gerätetest: ohne Puffer fehlten
            // frühen Schritten die Spotlights) und der Datensicherheits-Hinweis
            // — der 0,6 s nach dem Splash erscheint — sich gemeldet hat.
            .task(id: canStart) {
                guard canStart, !settingsStore.hasSeenOnboarding else { return }
                try? await Task.sleep(for: .seconds(1.5))
                guard !Task.isCancelled, !settingsStore.hasSeenOnboarding else { return }
                isShowing = true
            }
            .overlay {
                if isShowing {
                    OnboardingOverlay(anchors: anchors) {
                        isShowing = false
                        settingsStore.hasSeenOnboarding = true
                    }
                }
            }
            // „Einführung erneut anzeigen" setzt den Wert zurück, während der
            // Aufnahme-Bildschirm längst lebt.
            .onChange(of: settingsStore.hasSeenOnboarding) { _, hasSeen in
                if !hasSeen && canStart { isShowing = true }
            }
    }
}
