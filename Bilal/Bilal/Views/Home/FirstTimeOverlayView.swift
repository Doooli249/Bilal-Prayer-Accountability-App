import SwiftUI

// MARK: - Tutorial Storage

enum FirstTimeTutorialStorage {
    private static let key = "has_seen_home_tutorial"

    static var shouldPresent: Bool {
        !UserDefaults.standard.bool(forKey: key)
    }

    static func markCompleted() {
        UserDefaults.standard.set(true, forKey: key)
    }
}

// MARK: - Tutorial Anchor

enum HomeTutorialAnchor: Hashable {
    case ring
    case prayerDots
    case streakGrid
}

struct HomeTutorialAnchorPreferenceKey: PreferenceKey {
    static var defaultValue: [HomeTutorialAnchor: CGRect] = [:]

    static func reduce(value: inout [HomeTutorialAnchor: CGRect], nextValue: () -> [HomeTutorialAnchor: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

extension View {
    func homeTutorialAnchor(_ anchor: HomeTutorialAnchor) -> some View {
        background {
            GeometryReader { geometry in
                Color.clear
                    .preference(
                        key: HomeTutorialAnchorPreferenceKey.self,
                        value: [anchor: geometry.frame(in: .global)]
                    )
            }
        }
    }
}

// MARK: - Tutorial Step

private enum FirstTimeTutorialStep: Int, CaseIterable {
    case ring
    case prayerDots
    case streakGrid

    var anchor: HomeTutorialAnchor {
        switch self {
        case .ring:
            return .ring
        case .prayerDots:
            return .prayerDots
        case .streakGrid:
            return .streakGrid
        }
    }

    var primaryText: String {
        switch self {
        case .ring:
            return Theme.Copy.tutorialRingPrimary
        case .prayerDots:
            return Theme.Copy.tutorialDotsPrimary
        case .streakGrid:
            return Theme.Copy.tutorialGridPrimary
        }
    }

    var secondaryText: String {
        switch self {
        case .ring:
            return Theme.Copy.tutorialRingSecondary
        case .prayerDots:
            return Theme.Copy.tutorialDotsSecondary
        case .streakGrid:
            return Theme.Copy.tutorialGridSecondary
        }
    }

    static func visibleSteps(includesPrayerDots: Bool) -> [FirstTimeTutorialStep] {
        if includesPrayerDots {
            return allCases
        }
        return allCases.filter { $0 != .prayerDots }
    }
}

// MARK: - FirstTimeOverlayView

struct FirstTimeOverlayView: View {
    let anchorFrames: [HomeTutorialAnchor: CGRect]
    let includesPrayerDots: Bool
    let onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var stepIndex = 0
    @State private var contentOpacity: Double = 0
    @State private var isDismissing = false

    private var ringHighlightDiameter: CGFloat {
        Theme.Layout.tutorialRingHighlightDiameter
    }

    private var stepFadeDuration: Double {
        Theme.Animation.tutorialStepFade
    }

    private var overlayOpacity: Double {
        Theme.Layout.tutorialOverlayOpacity
    }

    private var steps: [FirstTimeTutorialStep] {
        FirstTimeTutorialStep.visibleSteps(includesPrayerDots: includesPrayerDots)
    }

    private var currentStep: FirstTimeTutorialStep? {
        guard stepIndex >= 0, stepIndex < steps.count else { return nil }
        return steps[stepIndex]
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if let currentStep, let highlight = highlightRegion(for: currentStep, in: geometry) {
                    spotlightOverlay(highlight: highlight, in: geometry.size)
                        .opacity(contentOpacity)

                    highlightStroke(for: highlight)
                        .opacity(contentOpacity)

                    callout(for: currentStep, highlight: highlight, in: geometry.size)
                        .opacity(contentOpacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture(perform: advance)
        }
        .ignoresSafeArea()
        .onAppear(perform: fadeIn)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isModal)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Tap to continue")
    }

    private var accessibilityLabel: String {
        guard let currentStep else { return "" }
        return "\(currentStep.primaryText) \(currentStep.secondaryText)"
    }

    @ViewBuilder
    private func spotlightOverlay(highlight: HighlightRegion, in size: CGSize) -> some View {
        Canvas { context, canvasSize in
            var path = Path(CGRect(origin: .zero, size: canvasSize))
            path.addPath(highlight.cutoutPath)
            context.fill(
                path,
                with: .color(Theme.Colors.background.opacity(overlayOpacity)),
                style: FillStyle(eoFill: true)
            )
        }
        .frame(width: size.width, height: size.height)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func highlightStroke(for highlight: HighlightRegion) -> some View {
        switch highlight {
        case let .circle(rect):
            Circle()
                .stroke(Theme.Colors.textPrimary, lineWidth: Theme.Border.widthDefault)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)

        case let .roundedRect(rect, _):
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Colors.textPrimary, lineWidth: Theme.Border.widthDefault)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
        }
    }

    private func callout(for step: FirstTimeTutorialStep, highlight: HighlightRegion, in size: CGSize) -> some View {
        let highlightRect = highlight.boundingRect
        let calloutY = min(highlightRect.maxY + 72, size.height - 120)

        return VStack(spacing: Theme.Spacing.tutorialCalloutGap) {
            Text(step.primaryText)
                .bilalTutorialCalloutPrimaryText()
                .multilineTextAlignment(.center)

            Text(step.secondaryText)
                .bilalTutorialCalloutSecondaryText()
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: size.width - Theme.Spacing.screenPaddingHorizontal * 2)
        .position(x: size.width / 2, y: calloutY)
    }

    private func highlightRegion(for step: FirstTimeTutorialStep, in geometry: GeometryProxy) -> HighlightRegion? {
        guard let globalFrame = anchorFrames[step.anchor] else { return nil }
        let overlayOrigin = geometry.frame(in: .global).origin

        switch step {
        case .ring:
            let center = CGPoint(
                x: globalFrame.midX - overlayOrigin.x,
                y: globalFrame.midY - overlayOrigin.y
            )
            let rect = CGRect(
                x: center.x - ringHighlightDiameter / 2,
                y: center.y - ringHighlightDiameter / 2,
                width: ringHighlightDiameter,
                height: ringHighlightDiameter
            )
            return .circle(rect)

        case .prayerDots, .streakGrid:
            let padded = globalFrame.insetBy(
                dx: -Theme.Layout.tutorialHighlightPadding,
                dy: -Theme.Layout.tutorialHighlightPadding
            )
            let local = CGRect(
                x: padded.minX - overlayOrigin.x,
                y: padded.minY - overlayOrigin.y,
                width: padded.width,
                height: padded.height
            )
            return .roundedRect(local, cornerRadius: Theme.Radius.card)
        }
    }

    private func fadeIn() {
        if reduceMotion {
            contentOpacity = 1
            return
        }

        withAnimation(.easeInOut(duration: stepFadeDuration)) {
            contentOpacity = 1
        }
    }

    private func advance() {
        guard !isDismissing else { return }

        let isLastStep = stepIndex >= steps.count - 1
        if isLastStep {
            dismissOverlay()
            return
        }

        if reduceMotion {
            stepIndex += 1
            return
        }

        withAnimation(.easeInOut(duration: stepFadeDuration)) {
            contentOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + stepFadeDuration) {
            stepIndex += 1
            withAnimation(.easeInOut(duration: stepFadeDuration)) {
                contentOpacity = 1
            }
        }
    }

    private func dismissOverlay() {
        isDismissing = true
        FirstTimeTutorialStorage.markCompleted()

        if reduceMotion {
            onComplete()
            return
        }

        withAnimation(.easeInOut(duration: stepFadeDuration)) {
            contentOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + stepFadeDuration) {
            onComplete()
        }
    }
}

// MARK: - Highlight Region

private enum HighlightRegion {
    case circle(CGRect)
    case roundedRect(CGRect, cornerRadius: CGFloat)

    var boundingRect: CGRect {
        switch self {
        case let .circle(rect):
            return rect
        case let .roundedRect(rect, _):
            return rect
        }
    }

    var cutoutPath: Path {
        switch self {
        case let .circle(rect):
            return Path(ellipseIn: rect)
        case let .roundedRect(rect, cornerRadius):
            return Path(roundedRect: rect, cornerSize: CGSize(width: cornerRadius, height: cornerRadius))
        }
    }
}

// MARK: - Preview

#Preview("First Time Overlay") {
    FirstTimeOverlayView(
        anchorFrames: [
            .ring: CGRect(x: 120, y: 280, width: 150, height: 150),
            .prayerDots: CGRect(x: 40, y: 420, width: 310, height: 36),
            .streakGrid: CGRect(x: 24, y: 620, width: 360, height: 120)
        ],
        includesPrayerDots: true,
        onComplete: {}
    )
    .background(Color.black)
}
