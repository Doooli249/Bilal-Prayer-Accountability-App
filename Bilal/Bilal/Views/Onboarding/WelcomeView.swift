import SwiftUI

// MARK: - WelcomeView

/// The Declaration — positioning statement after splash. Bottom-aligned copy above CTA.
struct WelcomeView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var line1Opacity: Double = 0
    @State private var line1Offset: CGFloat = Theme.Commitment.headlineRiseOffset
    @State private var line2Opacity: Double = 0
    @State private var line2Offset: CGFloat = Theme.Commitment.headlineRiseOffset
    @State private var accountabilityOpacity: Double = 0
    @State private var ctaOpacity: Double = 0
    @State private var ctaOffset: CGFloat = Theme.Animation.welcomeCTAHiddenOffset
    @State private var sequenceGeneration = 0

    var onContinue: () -> Void

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .welcome)

            VStack(spacing: 0) {
                Spacer()

                declarationBlock
                    .padding(.horizontal, Theme.Spacing.welcomeDeclarationLeading)

                Button(action: onContinue) {
                    Text(Theme.Copy.welcomeShowMeHow)
                        .bilalNameEntryContinueLabel()
                        .frame(maxWidth: .infinity)
                        .bilalPrimaryCTAStyle()
                }
                .buttonStyle(.bilalPrimaryCTA)
                .padding(.horizontal, Theme.Spacing.welcomeDeclarationLeading)
                .padding(.top, Theme.Spacing.welcomeContentToCTA)
                .padding(.bottom, Theme.Spacing.welcomeCTABottom)
                .opacity(ctaOpacity)
                .offset(y: ctaOffset)
                .accessibilityHint("Continues to how Bilal works")
            }
        }
        .onAppear(perform: playEntranceSequence)
        .onDisappear {
            sequenceGeneration += 1
        }
    }

    private var declarationBlock: some View {
        VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.welcomeDeclarationLineGap) {
                Text(Theme.Copy.welcomeDeclarationLine1)
                    .bilalCommitmentHeadlinePrimaryText()
                    .multilineTextAlignment(.center)
                    .opacity(line1Opacity)
                    .offset(y: line1Offset)

                Text(Theme.Copy.welcomeDeclarationLine2)
                    .bilalCommitmentHeadlineSecondaryText()
                    .multilineTextAlignment(.center)
                    .opacity(line2Opacity)
                    .offset(y: line2Offset)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            Text(Theme.Copy.welcomeAccountabilityLabel)
                .bilalWelcomeAccountabilityText()
                .foregroundStyle(Theme.Colors.borderFaint)
                .multilineTextAlignment(.center)
                .padding(.top, Theme.Spacing.welcomeAccountabilityTop)
                .opacity(accountabilityOpacity)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Entrance

    private func playEntranceSequence() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        line1Opacity = 0
        line1Offset = Theme.Commitment.headlineRiseOffset
        line2Opacity = 0
        line2Offset = Theme.Commitment.headlineRiseOffset
        accountabilityOpacity = 0
        ctaOpacity = 0
        ctaOffset = Theme.Animation.welcomeCTAHiddenOffset

        if reduceMotion {
            line1Opacity = 1
            line1Offset = 0
            line2Opacity = 1
            line2Offset = 0
            accountabilityOpacity = 1
            ctaOpacity = 1
            ctaOffset = 0
            return
        }

        schedule(after: Theme.Animation.welcomeLine1Delay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.welcomeLine1Reveal)) {
                line1Opacity = 1
                line1Offset = 0
            }
        }

        schedule(after: Theme.Animation.welcomeLine2Delay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.welcomeLine2Reveal)) {
                line2Opacity = 1
                line2Offset = 0
            }
        }

        schedule(after: Theme.Animation.welcomeLabelDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.welcomeLabelReveal)) {
                accountabilityOpacity = 1
            }
        }

        schedule(after: Theme.Animation.welcomeCTADelay, generation: generation) {
            withAnimation(
                .spring(
                    response: Theme.Animation.welcomeCTASpringResponse,
                    dampingFraction: Theme.Animation.welcomeCTASpringDamping
                )
            ) {
                ctaOpacity = 1
                ctaOffset = 0
            }
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

#Preview {
    WelcomeView(onContinue: {})
}
