import SwiftUI

// MARK: - Stakes Chunk

private struct StakesChunk: Identifiable {
    let id: Int
    let text: String
    let isPrimary: Bool
}

// MARK: - StakesView

/// Confrontation moment after goal selection — no CTA, tap to dismiss.
struct StakesView: View {
    let userGoal: GoalType
    let missedLevel: MissedLevel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var chunkOpacities: [Double] = []
    @State private var tapHintOpacity: Double = 0
    @State private var tapHintPulseOpacity: Double = 1
    @State private var canContinue = false
    @State private var sequenceGeneration = 0

    var onContinue: () -> Void

    private var chunks: [StakesChunk] {
        Theme.Copy.stakesDisplayChunks(goal: userGoal, missed: missedLevel)
            .enumerated()
            .map { index, chunk in
                StakesChunk(id: index, text: chunk.text, isPrimary: chunk.isPrimary)
            }
    }

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .stakes)

            RadialGradient(
                colors: [
                    .white.opacity(Theme.Layout.stakesCenterGlowOpacity),
                    .clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: Theme.Layout.stakesCenterGlowRadius
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)

            VStack(spacing: 0) {
                Spacer()

                stakesContent
                    .padding(.horizontal, Theme.Spacing.stakesHorizontalPadding)

                Spacer()

                Text(Theme.Copy.stakesTapToContinue)
                    .bilalStakesTapHintText()
                    .foregroundStyle(Theme.Colors.textInactive)
                    .opacity(tapHintOpacity * tapHintPulseOpacity)
                    .padding(.bottom, Theme.Spacing.stakesTapHintBottom)
                    .accessibilityHidden(tapHintOpacity < 0.5)
            }
        }
        .bilalEdgeVignette()
        .contentShape(Rectangle())
        .onTapGesture {
            guard canContinue else { return }
            onContinue()
        }
        .onAppear(perform: startRevealSequence)
        .onDisappear {
            sequenceGeneration += 1
        }
        .accessibilityAction(named: "Continue") {
            guard canContinue else { return }
            onContinue()
        }
    }

    private var stakesContent: some View {
        VStack(spacing: Theme.Spacing.stakesChunkGap) {
            ForEach(chunks) { chunk in
                Text(chunk.text)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .modifier(StakeChunkStyle(isPrimary: chunk.isPrimary))
                    .opacity(chunk.id < chunkOpacities.count ? chunkOpacities[chunk.id] : 0)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Reveal

    private func startRevealSequence() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        let chunkCount = chunks.count
        chunkOpacities = Array(repeating: 0, count: chunkCount)
        tapHintOpacity = 0
        tapHintPulseOpacity = 1
        canContinue = false

        if reduceMotion {
            chunkOpacities = Array(repeating: 1, count: chunkCount)
            tapHintOpacity = 1
            canContinue = true
            return
        }

        revealChunk(at: 0, generation: generation)
    }

    private func revealDuration(for index: Int) -> Double {
        switch index {
        case 0: return Theme.Animation.stakesChunk1Reveal
        case 1: return Theme.Animation.stakesChunk2Reveal
        default: return Theme.Animation.stakesChunk3Reveal
        }
    }

    private func holdAfterReveal(for index: Int, isLast: Bool) -> Double {
        if isLast { return Theme.Animation.stakesHoldBeforeCTA }
        switch index {
        case 0: return Theme.Animation.stakesChunk1Hold
        case 1: return Theme.Animation.stakesChunk2Hold
        default: return Theme.Animation.stakesChunk2Hold
        }
    }

    private func revealChunk(at index: Int, generation: Int) {
        guard generation == sequenceGeneration, index < chunkOpacities.count else { return }

        let duration = revealDuration(for: index)
        withAnimation(.easeOut(duration: duration)) {
            chunkOpacities[index] = 1
        }

        let isLast = index >= chunkOpacities.count - 1
        let delay = duration + holdAfterReveal(for: index, isLast: isLast)

        if isLast {
            schedule(after: delay, generation: generation) {
                revealTapHint(generation: generation)
            }
        } else {
            schedule(after: delay, generation: generation) {
                revealChunk(at: index + 1, generation: generation)
            }
        }
    }

    private func revealTapHint(generation: Int) {
        guard generation == sequenceGeneration else { return }

        withAnimation(.easeOut(duration: Theme.Animation.stakesTapHintFade)) {
            tapHintOpacity = 1
        }
        canContinue = true
        startTapHintPulse(generation: generation)
    }

    private func startTapHintPulse(generation: Int) {
        guard !reduceMotion else { return }

        tapHintPulseOpacity = 1
        withAnimation(
            .easeInOut(duration: Theme.Animation.stakesTapHintPulseCycle)
                .repeatForever(autoreverses: true)
        ) {
            tapHintPulseOpacity = Theme.Animation.stakesTapHintPulseMin
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

// MARK: - Stake Chunk Style

private struct StakeChunkStyle: ViewModifier {
    let isPrimary: Bool

    func body(content: Content) -> some View {
        if isPrimary {
            content
                .bilalStakesPrimaryText()
                .foregroundStyle(Theme.Colors.textPrimary)
        } else {
            content
                .bilalStakesSecondaryText()
                .foregroundStyle(Theme.Colors.homeTimeContext)
        }
    }
}

#Preview("All Five — Most") {
    StakesView(userGoal: .allFive, missedLevel: .most, onContinue: {})
}

#Preview("Fajr Only — All") {
    StakesView(userGoal: .fajrOnly, missedLevel: .all, onContinue: {})
}

#Preview("Quran Daily — Few") {
    StakesView(userGoal: .quranDaily, missedLevel: .few, onContinue: {})
}
