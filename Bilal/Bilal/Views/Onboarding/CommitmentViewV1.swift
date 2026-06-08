import SwiftUI

// MARK: - CommitmentViewV1 — Descending Light
//
// A thin vertical line descends from below the headline to a star-point glow in
// the lower third, wrapped in a faint particle field. A small minaret sits above
// the headline. Preserved as an alternate treatment; V2 is the production default.

struct CommitmentViewV1: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onComplete: () -> Void

    @State private var appeared = false
    @State private var loadingText = Theme.Copy.commitmentSettingUp
    @State private var loadingProgress: Double = 0.0

    var body: some View {
        ZStack {
            CommitmentBackground()

            CommitmentDescendingLight(appeared: appeared)

            contentLayer
        }
        .allowsHitTesting(false)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(commitmentAccessibilityLabel)
        .onAppear(perform: startSequence)
    }

    private var contentLayer: some View {
        VStack(spacing: 0) {
            Spacer()
                .frame(minHeight: Theme.Spacing.commitmentTopMinSpacer)

            MinaretShape()
                .frame(
                    width: Theme.Layout.commitmentMinaretHeroWidth,
                    height: Theme.Layout.commitmentMinaretHeroHeight
                )
                .foregroundStyle(Theme.Colors.textPrimary)
                .opacity(appeared ? Theme.Commitment.minaretVisibleOpacity : 0)
                .animation(minaretAnimation, value: appeared)

            Spacer()
                .frame(height: Theme.Spacing.commitmentMinaretToHeadline)

            CommitmentHeadline(appeared: appeared)

            Spacer()

            CommitmentLoadingSection(
                loadingText: loadingText,
                loadingProgress: loadingProgress,
                appeared: appeared
            )
        }
    }

    private var minaretAnimation: Animation? {
        guard !reduceMotion else { return nil }
        return .easeIn(duration: Theme.Animation.commitmentMinaretFadeDuration)
            .delay(Theme.Animation.commitmentMinaretAppearDelay)
    }

    private var commitmentAccessibilityLabel: String {
        [
            Theme.Copy.commitmentHeadlinePrimary,
            Theme.Copy.commitmentHeadlineSecondary,
            loadingText
        ].joined(separator: ". ")
    }

    private func startSequence() {
        if reduceMotion {
            appeared = true
            loadingProgress = 1.0
            loadingText = Theme.Copy.commitmentReady

            DispatchQueue.main.asyncAfter(
                deadline: .now() + Theme.Animation.commitmentReduceMotionCompleteDelay
            ) {
                onComplete()
            }
            return
        }

        appeared = true

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.commitmentProgressStartDelay) {
            loadingProgress = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.commitmentReadyTextDelay) {
            withAnimation(.easeInOut(duration: Theme.Animation.commitmentReadyTextFade)) {
                loadingText = Theme.Copy.commitmentReady
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.commitmentCompleteDelay) {
            withAnimation(.easeInOut(duration: Theme.Animation.commitmentCompleteFade)) {
                onComplete()
            }
        }
    }
}

// MARK: - Preview

#Preview("V1 — Descending Light") {
    CommitmentViewV1(onComplete: {})
        .preferredColorScheme(.dark)
}
