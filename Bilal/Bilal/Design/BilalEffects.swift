import SwiftUI

// MARK: - Horizon glow

/// Warm pre-dawn light rising from the bottom — Fajr home and milestone overlays.
struct BilalHorizonGlow: View {
    enum Preset {
        case homeFajr
        case milestone(Milestone)
    }

    let preset: Preset

    private var primaryOpacity: Double {
        switch preset {
        case .homeFajr:
            Theme.HorizonGlow.homeFajrPrimaryOpacity
        case .milestone(let milestone):
            Theme.HorizonGlow.milestonePrimaryOpacity(for: milestone)
        }
    }

    private var secondaryOpacity: Double {
        switch preset {
        case .homeFajr:
            Theme.HorizonGlow.homeFajrSecondaryOpacity
        case .milestone(let milestone):
            Theme.HorizonGlow.milestonePrimaryOpacity(for: milestone) * 0.5
        }
    }

    private var endY: CGFloat {
        switch preset {
        case .homeFajr:
            Theme.HorizonGlow.homeFajrEndY
        case .milestone:
            Theme.HorizonGlow.milestoneEndY
        }
    }

    private var gradient: LinearGradient {
        LinearGradient(
            colors: [
                Theme.Colors.horizonGlowWarm.opacity(primaryOpacity),
                Theme.Colors.horizonGlowDeep.opacity(secondaryOpacity),
                Color.clear
            ],
            startPoint: .bottom,
            endPoint: UnitPoint(x: 0.5, y: endY)
        )
    }

    var body: some View {
        switch preset {
        case .homeFajr:
            VStack {
                Spacer()
                gradient
                    .frame(height: Theme.Layout.homeFajrHorizonHeight)
            }
            .allowsHitTesting(false)
        default:
            gradient
                .allowsHitTesting(false)
        }
    }
}

/// Dawn grain for emotional/full-screen text screens (PersonalizedResponse, milestones).
/// Lighter than the commitment family — uses `emotionalScreenGrainOpacity`.
struct BilalEmotionalGrain: View {
    var body: some View {
        Image(Theme.AtmosphericTexture.assetName)
            .resizable()
            .scaledToFill()
            .blendMode(.softLight)
            .opacity(Theme.Layout.emotionalScreenGrainOpacity)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Commitment screen — black base, subtle grain, planet horizon (static from frame 1).
struct BilalCommitmentBackground: View {
    var body: some View {
        ZStack {
            Color.black

            Image(Theme.AtmosphericTexture.assetName)
                .resizable()
                .scaledToFill()
                .blendMode(.softLight)
                .opacity(Theme.Layout.commitmentGrainOpacity)
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            BilalCommitmentPlanetHorizon()
        }
        .ignoresSafeArea()
    }
}

/// Native SwiftUI planet + atmospheric rim + sky glow for the commitment screen.
struct BilalCommitmentPlanetHorizon: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Circle()
                    .fill(Theme.Colors.commitmentPlanetBody)
                    .frame(
                        width: geo.size.width * Theme.Layout.commitmentPlanetDiameterScale,
                        height: geo.size.width * Theme.Layout.commitmentPlanetDiameterScale
                    )
                    .position(
                        x: geo.size.width / 2,
                        y: geo.size.height * Theme.Layout.commitmentPlanetCenterY
                    )

                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [
                                Color.clear,
                                Theme.Colors.planetRimWarm.opacity(Theme.Commitment.planetRimWarmOpacity),
                                Theme.Colors.planetRimBright.opacity(Theme.Commitment.planetRimBrightOpacity),
                                Theme.Colors.planetRimWarm.opacity(Theme.Commitment.planetRimWarmOpacity),
                                Color.clear
                            ],
                            center: .center,
                            startAngle: .degrees(Theme.Commitment.planetRimStartDegrees),
                            endAngle: .degrees(Theme.Commitment.planetRimEndDegrees)
                        ),
                        lineWidth: Theme.Layout.commitmentPlanetRimLineWidth
                    )
                    .frame(
                        width: geo.size.width * Theme.Layout.commitmentPlanetDiameterScale,
                        height: geo.size.width * Theme.Layout.commitmentPlanetDiameterScale
                    )
                    .position(
                        x: geo.size.width / 2,
                        y: geo.size.height * Theme.Layout.commitmentPlanetCenterY
                    )

                LinearGradient(
                    colors: [
                        Color.clear,
                        Theme.Colors.planetSkyGlowNear.opacity(Theme.Commitment.planetSkyGlowNearOpacity),
                        Theme.Colors.planetSkyGlowFar.opacity(Theme.Commitment.planetSkyGlowFarOpacity),
                        Color.clear
                    ],
                    startPoint: UnitPoint(x: 0.5, y: Theme.Commitment.planetSkyGradientStartY),
                    endPoint: UnitPoint(x: 0.5, y: Theme.Commitment.planetSkyGradientEndY)
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Atmospheric texture

/// Dawn grain tuned per screen — opacity, blend, and a short fade-in on appear.
struct BilalAtmosphericBackground: View {
    let screen: Theme.AtmosphericTexture.Screen

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var revealedOpacity: Double = 0
    @State private var entranceComplete = false

    private var targetOpacity: Double {
        Theme.AtmosphericTexture.opacity(for: screen)
    }

    private var blendMode: BlendMode {
        Theme.AtmosphericTexture.blendMode(for: screen)
    }

    var body: some View {
        Color.black
            .ignoresSafeArea()
            .overlay {
                Image(Theme.AtmosphericTexture.assetName)
                    .resizable()
                    .scaledToFill()
                    .opacity(revealedOpacity)
                    .blendMode(blendMode)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .modifier(BilalTextureRasterizeModifier(enabled: entranceComplete))
            }
            .ignoresSafeArea()
            .onAppear(perform: revealTexture)
    }

    private func revealTexture() {
        if entranceComplete {
            revealedOpacity = targetOpacity
            return
        }

        if reduceMotion {
            revealedOpacity = targetOpacity
            entranceComplete = true
            return
        }

        revealedOpacity = 0
        let duration = Theme.AtmosphericTexture.entranceDuration(for: screen)
        withAnimation(.easeOut(duration: duration)) {
            revealedOpacity = targetOpacity
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            entranceComplete = true
        }
    }
}

private struct BilalTextureRasterizeModifier: ViewModifier {
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            content.drawingGroup(opaque: false)
        } else {
            content
        }
    }
}

// MARK: - Serif overlay message

/// Shared milestone / check-in message layout — serif title + optional divider + muted body.
struct BilalSerifOverlayMessage<Footer: View>: View {
    enum Style {
        case milestone
        case checkIn

        fileprivate var stackSpacing: CGFloat {
            switch self {
            case .milestone: Theme.Spacing.overlayMessageGapLarge
            case .checkIn: Theme.Spacing.overlayMessageGap
            }
        }

        fileprivate var showsDivider: Bool {
            self == .milestone
        }
    }

    let style: Style
    let firstLine: String
    let remainingLines: String
    let footerGap: CGFloat
    @ViewBuilder var footer: () -> Footer

    init(
        style: Style,
        firstLine: String,
        remainingLines: String,
        footerGap: CGFloat = 0,
        @ViewBuilder footer: @escaping () -> Footer
    ) {
        self.style = style
        self.firstLine = firstLine
        self.remainingLines = remainingLines
        self.footerGap = footerGap
        self.footer = footer
    }

    var body: some View {
        VStack(spacing: style.stackSpacing) {
            Group {
                switch style {
                case .milestone:
                    Text(firstLine)
                        .bilalTitleText()
                case .checkIn:
                    Text(firstLine)
                        .bilalOverlaySerifTitleText()
                }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)

            if !remainingLines.isEmpty {
                if style.showsDivider {
                    Rectangle()
                        .fill(Theme.Colors.textWheelFar)
                        .frame(
                            width: Theme.Layout.milestoneDividerWidth,
                            height: Theme.Layout.milestoneDividerHeight
                        )
                }

                Group {
                    switch style {
                    case .milestone:
                        Text(remainingLines)
                            .bilalMilestoneBodyText()
                    case .checkIn:
                        Text(remainingLines)
                            .bilalOverlaySerifSecondaryText()
                    }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }

            footer()
                .padding(.top, footerGap)
        }
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

extension BilalSerifOverlayMessage where Footer == EmptyView {
    init(style: Style, firstLine: String, remainingLines: String) {
        self.init(
            style: style,
            firstLine: firstLine,
            remainingLines: remainingLines,
            footerGap: 0,
            footer: { EmptyView() }
        )
    }
}

// MARK: - Reduce motion

extension View {
    @ViewBuilder
    func biladMotionAwareAnimation<V: Equatable>(
        motion: Animation,
        reduced: Animation?,
        value: V
    ) -> some View {
        if let reduced {
            animation(reduced, value: value)
        } else {
            animation(motion, value: value)
        }
    }
}

// MARK: - Staggered reveal

struct BilalRevealModifier: ViewModifier {
    let isShown: Bool
    let staggerIndex: Int
    let offset: CGFloat
    let duration: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var staggerDelay: Double {
        reduceMotion ? 0 : Theme.Animation.homeStaggerStep * Double(staggerIndex)
    }

    private var effectiveDuration: Double {
        reduceMotion ? min(duration, Theme.Animation.fadeTransition) : duration
    }

    func body(content: Content) -> some View {
        content
            .opacity(isShown ? 1 : 0)
            .offset(y: isShown ? 0 : offset)
            .animation(
                .easeOut(duration: effectiveDuration).delay(staggerDelay),
                value: isShown
            )
    }
}

extension View {
    /// Fade + slight vertical lift when `isShown` becomes true (respects Reduce Motion).
    func bilalReveal(isShown: Bool, staggerIndex: Int = 0) -> some View {
        modifier(
            BilalRevealModifier(
                isShown: isShown,
                staggerIndex: staggerIndex,
                offset: Theme.Animation.homeStaggerOffset,
                duration: Theme.Animation.homeArrival
            )
        )
    }
}

// MARK: - Primary CTAs & icon buttons

/// Subtle squash on tap for filled pills and capsule CTAs (no Reduce Motion branching).
struct BilalPrimaryPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Animation.tapPressScale : 1)
            .animation(.easeOut(duration: Theme.Animation.tapPressDuration), value: configuration.isPressed)
    }
}

struct BilalIconPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .animation(.easeOut(duration: Theme.Animation.tapPressDuration), value: configuration.isPressed)
    }
}

// MARK: - Sheet entrance

struct BilalSheetEntranceModifier: ViewModifier {
    @Binding var appeared: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 14)
            .animation(
                reduceMotion ? .easeOut(duration: Theme.Animation.fadeTransition) : .easeOut(duration: Theme.Animation.sheetEnterDuration),
                value: appeared
            )
    }
}

extension View {
    func bilalSheetEntrance(_ appeared: Binding<Bool>) -> some View {
        modifier(BilalSheetEntranceModifier(appeared: appeared))
    }
}

// MARK: - Two-tone headline

struct BilalTwoToneHeadline: View {
    let primaryLine: String
    let secondaryLine: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(primaryLine)
                .bilalTitleText()
                .foregroundStyle(Theme.Colors.textPrimary)

            Text(secondaryLine)
                .bilalTitleText()
                .foregroundStyle(Theme.Colors.textSecondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Preview

#Preview("Commitment Background") {
    BilalCommitmentBackground()
        .preferredColorScheme(.dark)
}

#Preview("Commitment Planet") {
    ZStack {
        Color.black.ignoresSafeArea()
        BilalCommitmentPlanetHorizon()
    }
    .preferredColorScheme(.dark)
}

#Preview("Reveal") {
    struct Demo: View {
        @State private var on = false
        var body: some View {
            VStack {
                Button("Toggle") { on.toggle() }
                Text("Line 1").bilalReveal(isShown: on, staggerIndex: 0)
                Text("Line 2").bilalReveal(isShown: on, staggerIndex: 1)
            }
            .padding()
            .bilalScreenBackground()
        }
    }
    return Demo()
}
