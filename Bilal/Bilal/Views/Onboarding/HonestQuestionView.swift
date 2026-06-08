import SwiftUI

// MARK: - HonestQuestionView

struct HonestQuestionView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var selectedMissed: MissedLevel?
    @State private var showCTA = false
    @State private var ctaArrived = false
    @State private var titleVisible = false
    @State private var revealedPills: Set<Int> = []
    @State private var subtitleVisible = false
    @State private var selectionHapticTrigger = false
    @State private var sequenceGeneration = 0

    var onSelect: (MissedLevel) -> Void
    var onContinue: () -> Void
    var onBack: () -> Void

    private let pillLevels: [MissedLevel] = [.none, .few, .most, .all]

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.onboardingNavHonestQuestion,
                    step: .honestQuestion,
                    onBack: onBack
                )

                VStack(alignment: .leading, spacing: 34) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.itemGap) {
                        Text(Theme.Copy.honestQuestionTitle)
                            .bilalTitleText()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .opacity(titleVisible ? 1 : 0)
                            .offset(y: titleVisible ? 0 : Theme.Animation.honestPillCascadeOffset)
                            .accessibilityAddTraits(.isHeader)

                        Text(Theme.Copy.honestQuestionSubtitle)
                            .bilalBodySecondaryText()
                            .opacity(subtitleVisible ? 1 : 0)
                    }

                    VStack(spacing: Theme.Spacing.pillListGap) {
                        ForEach(Array(pillLevels.enumerated()), id: \.element) { index, level in
                            PillButton(
                                text: level.rawValue,
                                isSelected: selectedMissed == level,
                                action: { selectLevel(level) }
                            )
                            .opacity(revealedPills.contains(index) ? 1 : 0)
                            .offset(y: revealedPills.contains(index) ? 0 : Theme.Animation.honestPillCascadeOffset)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)

                Spacer()

                if showCTA {
                    Button(action: onContinue) {
                        Text(Theme.Copy.honestBeHonest)
                            .bilalPrimaryCTAStyle()
                    }
                    .buttonStyle(.bilalPrimaryCTA)
                    .opacity(ctaArrived ? 1 : 0)
                    .offset(y: ctaArrived ? 0 : Theme.Animation.honestCTAOffset)
                    .onAppear(perform: animateCTAArrival)
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.onboardingCTABottom)
                }
            }
        }
        .onAppear(perform: runEntranceAnimations)
        .onDisappear {
            sequenceGeneration += 1
        }
        .sensoryFeedback(.impact(weight: .light), trigger: selectionHapticTrigger)
    }

    private func selectLevel(_ level: MissedLevel) {
        selectionHapticTrigger.toggle()
        selectedMissed = level
        onSelect(level)
        if !showCTA {
            showCTA = true
            if reduceMotion {
                ctaArrived = true
            }
        }
    }

    private func runEntranceAnimations() {
        sequenceGeneration += 1
        let generation = sequenceGeneration
        let pillCount = pillLevels.count

        titleVisible = false
        subtitleVisible = false
        revealedPills = []

        if reduceMotion {
            titleVisible = true
            subtitleVisible = true
            revealedPills = Set(0..<pillCount)
            return
        }

        schedule(after: Theme.Animation.onboardingTitleDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.onboardingTitleReveal)) {
                titleVisible = true
            }
        }

        let subtitleDelay = Theme.Animation.onboardingTitleDelay + Theme.Animation.onboardingTitleReveal
        schedule(after: subtitleDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.fadeTransition)) {
                subtitleVisible = true
            }
        }

        for index in 0..<pillCount {
            let delay = Theme.Animation.pillFirstDelay + Double(index) * Theme.Animation.pillStaggerInterval
            schedule(after: delay, generation: generation) {
                withAnimation(.easeOut(duration: Theme.Animation.fadeTransition)) {
                    _ = revealedPills.insert(index)
                }
            }
        }
    }

    private func animateCTAArrival() {
        guard !ctaArrived else { return }

        if reduceMotion {
            ctaArrived = true
            return
        }

        withAnimation(.easeOut(duration: Theme.Animation.ctaSlideUp)) {
            ctaArrived = true
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

// MARK: - PillButton

struct PillButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void
    @State private var scale: CGFloat = 1.0

    var body: some View {
        Button(action: {
            animateSelectionPulse()
            action()
        }) {
            Text(text)
                .bilalPillLabelText(isSelected: isSelected)
                .foregroundStyle(isSelected ? Theme.Colors.buttonPrimaryForeground : Theme.Colors.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Spacing.pillHeight)
                .background(isSelected ? Theme.Colors.pillSelectedFill : Theme.Colors.surfaceAlt)
                .bilalSelectionPillChrome(isSelected: isSelected)
                .clipShape(Capsule())
                .scaleEffect(scale)
        }
        .buttonStyle(.plain)
    }

    private func animateSelectionPulse() {
        withAnimation(Theme.Animation.honestSpring) {
            scale = Theme.Animation.honestPillSelectScale
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.pillSelectPulseReset) {
            withAnimation(Theme.Animation.honestSpring) {
                scale = 1.0
            }
        }
    }
}

// MARK: - Preview

#Preview("Honest Question") {
    HonestQuestionView(
        onSelect: { _ in },
        onContinue: {},
        onBack: {}
    )
}
