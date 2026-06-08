import SwiftUI

// MARK: - CommitmentViewV3 — Beacon Rays
//
// A fan of thin light rays radiates upward from a single convergence point in the
// lower third, where the minaret sits as a beacon. The headline rides at the top.
// Preserved as an alternate treatment; V2 is the production default.

struct CommitmentViewV3: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var onComplete: () -> Void

    @State private var appeared = false
    @State private var loadingText = Theme.Copy.commitmentSettingUp
    @State private var loadingProgress: Double = 0.0

    var body: some View {
        ZStack {
            CommitmentBackground()

            CommitmentBeaconRays(appeared: appeared)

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

            CommitmentHeadline(appeared: appeared)

            Spacer()

            CommitmentLoadingSection(
                loadingText: loadingText,
                loadingProgress: loadingProgress,
                appeared: appeared
            )
        }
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

#Preview("V3 — Beacon Rays") {
    CommitmentViewV3(onComplete: {})
        .preferredColorScheme(.dark)
}
