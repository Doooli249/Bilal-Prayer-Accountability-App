import SwiftUI

// MARK: - SplashView

struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var markOpacity: Double = 0
    @State private var wordmarkOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var tapHintOpacity: Double = 0
    @State private var tapHintPulseOpacity: Double = 1
    @State private var sequenceGeneration = 0

    var onTap: () -> Void

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .splash)

            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Theme.Colors.background.opacity(0.3), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 80)
                .frame(maxWidth: .infinity)
                .allowsHitTesting(false)

                Spacer()
            }
            .ignoresSafeArea(edges: .top)

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 0) {
                    BilalMinaretMark()
                        .overlay(alignment: .bottom) {
                            CommitmentStarPoint()
                                .opacity(Theme.Layout.splashStarGlowOpacity)
                                .offset(y: Theme.Layout.splashStarGlowOffsetY)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                        .opacity(markOpacity)

                    Spacer().frame(height: Theme.Spacing.splashLogoToWordmark)

                    Text(Theme.Copy.appName)
                        .bilalSplashAppNameText()
                        .opacity(wordmarkOpacity)
                        .accessibilityAddTraits(.isHeader)

                    Spacer().frame(height: Theme.Spacing.splashWordmarkToSubtitle)

                    Text(Theme.Copy.splashSubtitle)
                        .bilalSplashSubtitleText()
                        .opacity(subtitleOpacity)

                    Spacer().frame(height: Theme.Spacing.splashSubtitleToTapHint)

                    Text(Theme.Copy.splashTapHint)
                        .bilalSplashTapHintText()
                        .opacity(tapHintOpacity * tapHintPulseOpacity)
                        .accessibilityHidden(tapHintOpacity < Theme.Animation.splashTapHintMinOpacity + 0.05)
                }
                .offset(y: Theme.Spacing.splashContentOffset)

                Spacer()
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .onAppear(perform: startRevealSequence)
        .onDisappear {
            sequenceGeneration += 1
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(Theme.Copy.appName). \(Theme.Copy.splashSubtitle)")
        .accessibilityHint("Double tap to continue")
    }

    // MARK: - Reveal sequence

    private func startRevealSequence() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        markOpacity = 0
        wordmarkOpacity = 0
        subtitleOpacity = 0
        tapHintOpacity = 0
        tapHintPulseOpacity = 1

        if reduceMotion {
            markOpacity = 1
            wordmarkOpacity = 1
            subtitleOpacity = 1
            tapHintOpacity = Theme.Animation.splashTapHintMaxOpacity
            return
        }

        withAnimation(.easeOut(duration: Theme.Animation.splashWordmarkReveal)) {
            markOpacity = 1
            wordmarkOpacity = 1
        }

        schedule(after: Theme.Animation.splashSubtitleDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.splashSubtitleReveal)) {
                subtitleOpacity = 1
            }
        }

        schedule(after: Theme.Animation.splashCTADelay, generation: generation) {
            revealTapHint(generation: generation)
        }
    }

    private func revealTapHint(generation: Int) {
        guard generation == sequenceGeneration else { return }

        withAnimation(.easeOut(duration: Theme.Animation.splashCTAReveal)) {
            tapHintOpacity = Theme.Animation.splashTapHintMaxOpacity
        }

        schedule(after: Theme.Animation.splashCTAReveal, generation: generation) {
            startTapHintPulse(generation: generation)
        }
    }

    private func startTapHintPulse(generation: Int) {
        guard !reduceMotion, generation == sequenceGeneration else { return }

        withAnimation(
            .easeInOut(duration: Theme.Animation.splashTapHintPulseCycle)
                .repeatForever(autoreverses: true)
        ) {
            tapHintPulseOpacity = Theme.Animation.splashTapHintMinOpacity
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

// MARK: - Minaret Mark

/// Minimal minaret — shaft, balcony band, and spire — built from native SwiftUI shapes.
private struct BilalMinaretMark: View {
    private let shaftWidth: CGFloat = 4
    private let shaftHeight: CGFloat = 48
    private let spireBaseWidth: CGFloat = 14
    private let spireHeight: CGFloat = 16
    private let balconyWidth: CGFloat = 20
    private let balconyHeight: CGFloat = 2
    private let balconyOffsetFromShaftTop: CGFloat = 48 * 0.3

    var body: some View {
        VStack(spacing: 0) {
            MinaretSpireShape()
                .fill(Theme.Colors.textPrimary)
                .frame(width: spireBaseWidth, height: spireHeight)

            ZStack(alignment: .top) {
                Rectangle()
                    .fill(Theme.Colors.textPrimary)
                    .frame(width: shaftWidth, height: shaftHeight)

                Rectangle()
                    .fill(Theme.Colors.textPrimary)
                    .frame(width: balconyWidth, height: balconyHeight)
                    .offset(y: balconyOffsetFromShaftTop)
            }
            .frame(width: balconyWidth, height: shaftHeight)
        }
        .accessibilityHidden(true)
    }
}

private struct MinaretSpireShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview

#Preview("Splash") {
    SplashView(onTap: {})
}
