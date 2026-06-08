import SwiftUI

// MARK: - Differentiator Statement

private struct DifferentiatorStatement: Equatable {
    let comparison: String
    let claim: String

    static let all: [DifferentiatorStatement] = [
        DifferentiatorStatement(
            comparison: Theme.Copy.differentiatorComparison0,
            claim: Theme.Copy.differentiatorClaim0
        ),
        DifferentiatorStatement(
            comparison: Theme.Copy.differentiatorComparison1,
            claim: Theme.Copy.differentiatorClaim1
        ),
        DifferentiatorStatement(
            comparison: Theme.Copy.differentiatorComparison2,
            claim: Theme.Copy.differentiatorClaim2
        )
    ]
}

// MARK: - DifferentiatorView

/// Auto-advancing contrast presentation — three statements, then CTA.
struct DifferentiatorView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var currentStatement = 0
    @State private var statementOpacity: Double = 0
    @State private var progressFill: Double = 0
    @State private var showCTA = false
    @State private var ctaOpacity: Double = 0
    @State private var ctaOffset: CGFloat = Theme.Animation.differentiatorCTAHiddenOffset
    @State private var sequenceGeneration = 0

    var onContinue: () -> Void

    private var activeStatement: DifferentiatorStatement {
        DifferentiatorStatement.all[currentStatement]
    }

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .differentiator)

            VStack(spacing: 0) {
                Spacer()

                statementBlock
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .opacity(statementOpacity)

                Spacer()

                if showCTA {
                    Button(action: onContinue) {
                        Text(Theme.Copy.differentiatorCTA)
                            .bilalNameEntryContinueLabel()
                            .frame(maxWidth: .infinity)
                            .bilalPrimaryCTAStyle()
                    }
                    .buttonStyle(.bilalPrimaryCTA)
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.differentiatorCTABottom)
                    .opacity(ctaOpacity)
                    .offset(y: ctaOffset)
                    .accessibilityHint("Continues to the honest question")
                }

                progressBar
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.differentiatorProgressBottom)
            }
        }
        .onAppear(perform: startPresentation)
        .onDisappear {
            sequenceGeneration += 1
        }
    }

    private var statementBlock: some View {
        VStack(spacing: Theme.Spacing.differentiatorStatementGap) {
            Text(activeStatement.comparison)
                .bilalDifferentiatorComparisonText()
                .foregroundStyle(Theme.Colors.textInactive)
                .multilineTextAlignment(.center)

            Text(activeStatement.claim)
                .bilalDifferentiatorClaimText()
                .foregroundStyle(Theme.Colors.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
        .accessibilityLabel("\(activeStatement.comparison) \(activeStatement.claim)")
    }

    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.Colors.prayerDotPending)
                    .frame(height: Theme.Spacing.progressBarHeight)

                Capsule()
                    .fill(Theme.Colors.textPrimary)
                    .frame(
                        width: max(0, geometry.size.width * progressFill),
                        height: Theme.Spacing.progressBarHeight
                    )
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: Theme.Animation.differentiatorFadeIn),
                        value: progressFill
                    )
            }
        }
        .frame(height: Theme.Spacing.progressBarHeight)
        .accessibilityElement()
        .accessibilityLabel("Presentation progress")
        .accessibilityValue("\(Int(progressFill * 100)) percent")
    }

    // MARK: - Presentation

    private func startPresentation() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        currentStatement = 0
        statementOpacity = 0
        progressFill = 0
        showCTA = false
        ctaOpacity = 0
        ctaOffset = Theme.Animation.differentiatorCTAHiddenOffset

        if reduceMotion {
            currentStatement = DifferentiatorStatement.all.count - 1
            statementOpacity = 1
            progressFill = 1
            showCTA = true
            ctaOpacity = 1
            ctaOffset = 0
            return
        }

        presentStatement(0, generation: generation)
    }

    private func presentStatement(_ index: Int, generation: Int) {
        guard generation == sequenceGeneration else { return }

        currentStatement = index
        statementOpacity = 0

        withAnimation(.easeInOut(duration: Theme.Animation.differentiatorFadeIn)) {
            statementOpacity = 1
            progressFill = Double(index + 1) / Double(DifferentiatorStatement.all.count)
        }

        schedule(after: Theme.Animation.differentiatorStatementDuration, generation: generation) {
            guard index < DifferentiatorStatement.all.count - 1 else {
                schedule(after: Theme.Animation.differentiatorCTARevealDelay, generation: generation) {
                    revealCTA(generation: generation)
                }
                return
            }
            transitionToStatement(index + 1, generation: generation)
        }
    }

    private func transitionToStatement(_ index: Int, generation: Int) {
        guard generation == sequenceGeneration else { return }

        withAnimation(.easeInOut(duration: Theme.Animation.differentiatorFadeOut)) {
            statementOpacity = 0
        }

        schedule(after: Theme.Animation.differentiatorFadeOut, generation: generation) {
            presentStatement(index, generation: generation)
        }
    }

    private func revealCTA(generation: Int) {
        guard generation == sequenceGeneration else { return }

        showCTA = true

        withAnimation(.easeInOut(duration: Theme.Animation.differentiatorCTAFade)) {
            ctaOpacity = 1
            ctaOffset = 0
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
    DifferentiatorView(onContinue: {})
}
