import SwiftUI

// MARK: - Commitment shared components
//
// Common chrome for the three commitment treatments (V1/V2/V3). The atmospheric
// graphic layer lives in each version file; everything here is shared: the black
// base + grain, the two-tone serif headline, and the bottom loading section.
// All three reuse these so the chrome stays identical across versions.

/// Pure black base + dawn grain. Static from frame one.
struct CommitmentBackground: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(Theme.AtmosphericTexture.assetName)
                .resizable()
                .scaledToFill()
                .blendMode(.softLight)
                .opacity(Theme.Layout.atmosphericGrainOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Two-tone serif headline — white primary line, gray secondary line. Centered.
struct CommitmentHeadline: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var appeared: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.commitmentHeadlineLineGap) {
            Text(Theme.Copy.commitmentHeadlinePrimary)
                .bilalCommitmentHeadlinePrimaryText()
                .multilineTextAlignment(.center)
                .opacity(appeared ? 1.0 : 0)
                .offset(y: appeared ? 0 : Theme.Commitment.headlineRiseOffset)
                .animation(primaryAnimation, value: appeared)

            Text(Theme.Copy.commitmentHeadlineSecondary)
                .bilalCommitmentHeadlineSecondaryText()
                .multilineTextAlignment(.center)
                .opacity(appeared ? 1.0 : 0)
                .offset(y: appeared ? 0 : Theme.Commitment.headlineRiseOffset)
                .animation(secondaryAnimation, value: appeared)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.commitmentHorizontalPadding)
    }

    private var primaryAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeOut(duration: Theme.Animation.commitmentHeadlineFadeDuration)
            .delay(Theme.Animation.commitmentHeadlinePrimaryDelay)
    }

    private var secondaryAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeOut(duration: Theme.Animation.commitmentHeadlineFadeDuration)
            .delay(Theme.Animation.commitmentHeadlineSecondaryDelay)
    }
}

/// Minaret + status caption + progress bar, pinned to the bottom of every version.
struct CommitmentLoadingSection: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var loadingText: String
    var loadingProgress: Double
    var appeared: Bool

    private var isReady: Bool {
        loadingText == Theme.Copy.commitmentReady
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.commitmentLoadingSectionGap) {
            HStack(spacing: Theme.Spacing.commitmentLoadingRowGap) {
                MinaretShape()
                    .frame(
                        width: Theme.Layout.commitmentMinaretLoadingWidth,
                        height: Theme.Layout.commitmentMinaretLoadingHeight
                    )
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .opacity(
                        isReady
                            ? Theme.Commitment.loadingMinaretActiveOpacity
                            : Theme.Commitment.loadingMinaretIdleOpacity
                    )
                    .animation(crossfadeAnimation, value: loadingText)

                // Caption stays dim in both states — only the minaret brightens on "Ready."
                Text(loadingText)
                    .bilalCommitmentLoadingText(isReady: false)
                    .animation(crossfadeAnimation, value: loadingText)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Theme.Colors.borderInput)
                        .frame(height: Theme.Layout.commitmentProgressBarHeight)

                    Rectangle()
                        .fill(Theme.Colors.textPrimary)
                        .frame(
                            width: geo.size.width * loadingProgress,
                            height: Theme.Layout.commitmentProgressBarHeight
                        )
                        .animation(progressAnimation, value: loadingProgress)
                }
            }
            .frame(height: Theme.Layout.commitmentProgressBarHeight)
        }
        .padding(.horizontal, Theme.Spacing.commitmentHorizontalPadding)
        .padding(.bottom, Theme.Spacing.commitmentBottomPadding)
        .opacity(appeared ? 1.0 : 0)
        .animation(appearAnimation, value: appeared)
    }

    private var crossfadeAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeInOut(duration: Theme.Animation.commitmentLoadingTextCrossfade)
    }

    private var progressAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeInOut(duration: Theme.Animation.commitmentProgressFill)
    }

    private var appearAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentLoadingAppearDuration)
            .delay(Theme.Animation.commitmentLoadingAppearDelay)
    }
}

// MARK: - Shared graphics
//
// The atmospheric graphic layers, extracted so the cross-app emotional screens
// (PersonalizedResponse, Splash, Milestones) can reuse the exact same renderers
// at reduced opacity / warm tint rather than duplicating Canvas code.

/// Star-point glow — a soft outer halo wrapped around a bright core.
/// Used at the foot of V1's descending line and (dimmed) beneath the Splash minaret.
struct CommitmentStarPoint: View {
    var body: some View {
        ZStack {
            RadialGradient(
                colors: [
                    .white.opacity(Theme.Commitment.Descending.glowOuterOpacity),
                    .white.opacity(Theme.Commitment.Descending.glowMidOpacity),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: Theme.Commitment.Descending.glowOuterRadius
            )
            .frame(
                width: Theme.Commitment.Descending.glowOuterFrame,
                height: Theme.Commitment.Descending.glowOuterFrame
            )

            RadialGradient(
                colors: [
                    .white,
                    .white.opacity(Theme.Commitment.Descending.coreMidOpacity),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: Theme.Commitment.Descending.coreRadius
            )
            .frame(
                width: Theme.Commitment.Descending.coreFrame,
                height: Theme.Commitment.Descending.coreFrame
            )
        }
    }
}

/// V1 — descending light: thin vertical line into a star-point glow and faint field.
/// Pass a constant `appeared: true` for static use on other screens.
struct CommitmentDescendingLight: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var appeared: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Canvas { context, size in
                    let centerX = size.width / 2
                    let lineStartY = size.height * Theme.Commitment.Descending.lineStartYFraction
                    let lineEndY = size.height * Theme.Commitment.Descending.lineEndYFraction

                    var linePath = Path()
                    linePath.move(to: CGPoint(x: centerX, y: lineStartY))
                    linePath.addLine(to: CGPoint(x: centerX, y: lineEndY))

                    context.stroke(
                        linePath,
                        with: .linearGradient(
                            Gradient(stops: [
                                .init(color: .clear, location: 0),
                                .init(
                                    color: .white.opacity(Theme.Commitment.Descending.lineMidOpacity),
                                    location: Theme.Commitment.Descending.lineMidStop
                                ),
                                .init(
                                    color: .white.opacity(Theme.Commitment.Descending.lineBottomOpacity),
                                    location: 1.0
                                )
                            ]),
                            startPoint: CGPoint(x: centerX, y: lineStartY),
                            endPoint: CGPoint(x: centerX, y: lineEndY)
                        ),
                        lineWidth: Theme.Commitment.Descending.lineWidth
                    )
                }
                .opacity(appeared ? 1.0 : 0)
                .animation(lineAnimation, value: appeared)

                CommitmentStarPoint()
                    .position(
                        x: geo.size.width / 2,
                        y: geo.size.height * Theme.Commitment.Descending.starPointYFraction
                    )
                    .opacity(appeared ? 1.0 : 0)
                    .animation(starAnimation, value: appeared)

                RadialGradient(
                    colors: [
                        .white.opacity(Theme.Commitment.Descending.fieldOpacity),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: Theme.Commitment.Descending.fieldRadius
                )
                .frame(
                    width: Theme.Commitment.Descending.fieldFrame,
                    height: Theme.Commitment.Descending.fieldFrame
                )
                .position(
                    x: geo.size.width / 2,
                    y: geo.size.height * Theme.Commitment.Descending.starPointYFraction
                )
                .opacity(appeared ? 1.0 : 0)
                .animation(fieldAnimation, value: appeared)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var lineAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentLineFadeDuration)
            .delay(Theme.Animation.commitmentLineFadeDelay)
    }

    private var starAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentStarFadeDuration)
            .delay(Theme.Animation.commitmentStarFadeDelay)
    }

    private var fieldAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentFieldFadeDuration)
            .delay(Theme.Animation.commitmentFieldFadeDelay)
    }
}

/// V3 — beacon: a fan of rays from a lower-third origin, with a central glow and minaret.
/// Pass a constant `appeared: true` for static use on other screens.
struct CommitmentBeaconRays: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var appeared: Bool

    var body: some View {
        GeometryReader { geo in
            let originX = geo.size.width * Theme.Commitment.Beacon.originXFraction
            let originY = geo.size.height * Theme.Commitment.Beacon.originYFraction

            ZStack {
                Canvas { context, size in
                    drawRays(in: context, size: size)
                }
                .opacity(appeared ? 1.0 : 0)
                .animation(raysAnimation, value: appeared)

                RadialGradient(
                    colors: [
                        .white.opacity(Theme.Commitment.Beacon.glowOuterOpacity),
                        .white.opacity(Theme.Commitment.Beacon.glowMidOpacity),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: Theme.Commitment.Beacon.glowRadius
                )
                .frame(
                    width: Theme.Commitment.Beacon.glowFrame,
                    height: Theme.Commitment.Beacon.glowFrame
                )
                .position(x: originX, y: originY)
                .opacity(appeared ? 1.0 : 0)
                .animation(glowAnimation, value: appeared)

                MinaretShape()
                    .frame(
                        width: Theme.Commitment.Beacon.minaretWidth,
                        height: Theme.Commitment.Beacon.minaretHeight
                    )
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .position(x: originX, y: originY - Theme.Commitment.Beacon.minaretYOffset)
                    .opacity(appeared ? Theme.Commitment.Beacon.minaretOpacity : 0)
                    .animation(minaretAnimation, value: appeared)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func drawRays(in context: GraphicsContext, size: CGSize) {
        let originX = size.width * Theme.Commitment.Beacon.originXFraction
        let originY = size.height * Theme.Commitment.Beacon.originYFraction
        let maxLength = size.height * Theme.Commitment.Beacon.rayMaxLengthFraction
        let rayCount = Theme.Commitment.Beacon.rayCount

        for index in 0..<rayCount {
            let fraction = Double(index) / Double(rayCount - 1)
            let angleDeg = Theme.Commitment.Beacon.rayStartAngleDegrees
                + fraction * Theme.Commitment.Beacon.raySweepDegrees
            let angleRad = angleDeg * .pi / 180.0

            let endX = originX + cos(angleRad) * maxLength
            let endY = originY + sin(angleRad) * maxLength

            var ray = Path()
            ray.move(to: CGPoint(x: originX, y: originY))
            ray.addLine(to: CGPoint(x: endX, y: endY))

            let centerFraction = abs(fraction - 0.5) * 2.0
            let rayOpacity = Theme.Commitment.Beacon.rayBaseOpacity
                - centerFraction * Theme.Commitment.Beacon.rayCenterFalloff

            context.stroke(
                ray,
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .white.opacity(rayOpacity), location: 0),
                        .init(
                            color: .white.opacity(rayOpacity * Theme.Commitment.Beacon.rayMidOpacityScale),
                            location: Theme.Commitment.Beacon.rayMidStop
                        ),
                        .init(color: .clear, location: 1.0)
                    ]),
                    startPoint: CGPoint(x: originX, y: originY),
                    endPoint: CGPoint(x: endX, y: endY)
                ),
                lineWidth: Theme.Commitment.Beacon.rayLineWidth
            )
        }
    }

    private var raysAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentRaysFadeDuration)
            .delay(Theme.Animation.commitmentRaysFadeDelay)
    }

    private var glowAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentBeaconGlowFadeDuration)
            .delay(Theme.Animation.commitmentBeaconGlowFadeDelay)
    }

    private var minaretAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentBeaconMinaretFadeDuration)
            .delay(Theme.Animation.commitmentBeaconMinaretFadeDelay)
    }
}

/// V2 — planet horizon: a static dark sphere with a thin atmospheric rim and warm glow.
/// `rimTint` is pure white on commitment; the Day 40 milestone passes a warm amber.
/// When `animateRimFocus` is true (commitment V2), the rim and glow focus in on appear.
struct CommitmentPlanetHorizon: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var rimTint: Color = .white
    var animateRimFocus: Bool = false

    @State private var rimFocus: Double

    init(rimTint: Color = .white, animateRimFocus: Bool = false) {
        self.rimTint = rimTint
        self.animateRimFocus = animateRimFocus
        _rimFocus = State(initialValue: animateRimFocus ? 0 : 1)
    }

    var body: some View {
        GeometryReader { geo in
            let diameter = geo.size.width * Theme.Commitment.Planet.diameterScale
            let centerY = geo.size.height * Theme.Commitment.Planet.topYFraction + diameter / 2
            let center = CGPoint(x: geo.size.width / 2, y: centerY)

            ZStack {
                Circle()
                    .fill(Theme.Colors.commitmentPlanetBody)
                    .frame(width: diameter, height: diameter)
                    .position(center)

                Circle()
                    .stroke(
                        AngularGradient(stops: rimStops, center: .center),
                        lineWidth: Theme.Commitment.Planet.rimLineWidth
                    )
                    .frame(width: diameter, height: diameter)
                    .position(center)

                RadialGradient(
                    colors: [
                        Theme.Colors.commitmentPlanetGlowWarm
                            .opacity(Theme.Commitment.Planet.glowOpacity),
                        .clear
                    ],
                    center: .center,
                    startRadius: diameter * Theme.Commitment.Planet.glowStartRadiusScale,
                    endRadius: diameter * Theme.Commitment.Planet.glowEndRadiusScale
                )
                .frame(
                    width: diameter * Theme.Commitment.Planet.glowFrameScale,
                    height: diameter * Theme.Commitment.Planet.glowFrameScale
                )
                .position(center)
                .opacity(rimFocus)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear(perform: startRimFocusIfNeeded)
    }

    private var rimStops: [Gradient.Stop] {
        let rim = Theme.Commitment.Planet.self
        let focus = animateRimFocus ? rimFocus : 1.0
        return [
            .init(color: .clear, location: 0.0),
            .init(color: .clear, location: rim.rimStopClearLow),
            .init(color: rimTint.opacity(rim.rimOpacityLow * focus), location: rim.rimStopFadeInLow),
            .init(color: rimTint.opacity(rim.rimOpacityMid * focus), location: rim.rimStopRise),
            .init(color: rimTint.opacity(rim.rimOpacityHigh * focus), location: rim.rimStopPeak),
            .init(color: rimTint.opacity(rim.rimOpacityMid * focus), location: rim.rimStopFall),
            .init(color: rimTint.opacity(rim.rimOpacityLow * focus), location: rim.rimStopFadeOutHigh),
            .init(color: .clear, location: rim.rimStopClearHigh),
            .init(color: .clear, location: 1.0)
        ]
    }

    private func startRimFocusIfNeeded() {
        guard animateRimFocus else { return }

        if reduceMotion {
            rimFocus = 1.0
            return
        }

        rimFocus = 0
        withAnimation(
            .spring(
                response: Theme.Animation.commitmentV2RimGlowSpringResponse,
                dampingFraction: Theme.Animation.commitmentV2RimGlowSpringDamping
            )
        ) {
            rimFocus = 1.0
        }
    }
}

// MARK: - Preview

#Preview("Commitment Components — Final Frame") {
    ZStack {
        CommitmentBackground()

        VStack(spacing: 0) {
            Spacer()
            CommitmentHeadline(appeared: true)
            Spacer()
            CommitmentLoadingSection(
                loadingText: Theme.Copy.commitmentReady,
                loadingProgress: 1.0,
                appeared: true
            )
        }
    }
    .preferredColorScheme(.dark)
}
