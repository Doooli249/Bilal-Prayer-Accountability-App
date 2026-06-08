import SwiftUI
import UIKit

// MARK: - GoalSelectView

struct GoalSelectView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let userName: String
    @State private var selectedGoal: GoalType?
    @State private var showCTA = false
    @State private var ctaArrived = false
    @State private var nameVisible = false
    @State private var suffixVisible = false
    @State private var subtitleVisible = false
    @State private var nameScale: CGFloat = 1.0
    @State private var revealedPills: Set<Int> = []
    @State private var sequenceGeneration = 0

    var onSelect: (GoalType) -> Void
    var onCommit: () -> Void
    var onBack: () -> Void

    private let goals: [GoalType] = [.allFive, .fajrOnly, .quranDaily]

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.onboardingNavCommitment,
                    step: .goalSelect,
                    onBack: onBack
                )

                VStack(alignment: .leading, spacing: Theme.Spacing.goalTitleSectionGap) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.itemGap) {
                        if let personalizedName {
                            GoalSelectTitleView(
                                name: personalizedName,
                                nameVisible: nameVisible,
                                suffixVisible: suffixVisible,
                                nameScale: nameScale
                            )
                        }

                        Text(Theme.Copy.goalSelectSubtitle)
                            .bilalBodySubText()
                            .opacity(subtitleVisible ? 1 : 0)
                    }

                    VStack(spacing: Theme.Spacing.pillListGap) {
                        ForEach(Array(goals.enumerated()), id: \.element) { index, goal in
                            GoalSelectPillButton(
                                text: goal.displayName,
                                isSelected: selectedGoal == goal,
                                reduceMotion: reduceMotion,
                                action: { selectGoal(goal) }
                            )
                            .opacity(revealedPills.contains(index) ? 1 : 0)
                            .offset(y: revealedPills.contains(index) ? 0 : Theme.Animation.goalPillCascadeOffset)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)

                Spacer()

                if showCTA {
                    Button(action: onCommit) {
                        Text(Theme.Copy.goalSelectCommit)
                            .bilalPrimaryCTAStyle()
                    }
                    .buttonStyle(.bilalPrimaryCTA)
                    .opacity(ctaArrived ? 1 : 0)
                    .offset(y: ctaArrived ? 0 : Theme.Animation.goalCTAOffset)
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
    }

    private var personalizedName: String? {
        let trimmed = userName.trimmingCharacters(in: .whitespaces)
        guard Theme.Copy.isValidPersonalizedName(trimmed) else { return nil }
        return trimmed
    }

    private func selectGoal(_ goal: GoalType) {
        selectedGoal = goal
        onSelect(goal)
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
        let pillCount = goals.count

        nameVisible = false
        suffixVisible = false
        subtitleVisible = false
        revealedPills = []

        if reduceMotion {
            nameVisible = true
            suffixVisible = true
            subtitleVisible = true
            revealedPills = Set(0..<pillCount)
            return
        }

        schedule(after: Theme.Animation.onboardingTitleDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.goalNameReveal)) {
                nameVisible = true
            }
        }

        let suffixDelay = Theme.Animation.onboardingTitleDelay + Theme.Animation.goalNameReveal
        schedule(after: suffixDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.onboardingTitleReveal)) {
                suffixVisible = true
            }
            animateNameHighlight()
        }

        let subtitleDelay = suffixDelay + Theme.Animation.onboardingTitleReveal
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

    private func animateNameHighlight() {
        guard !reduceMotion else { return }

        let half = Theme.Animation.goalNameHighlightDuration / 2
        withAnimation(.easeInOut(duration: half)) {
            nameScale = Theme.Animation.goalNameHighlightScale
        }
        schedule(after: half, generation: sequenceGeneration) {
            withAnimation(.easeInOut(duration: half)) {
                nameScale = 1.0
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

// MARK: - GoalSelectTitleView

private struct GoalSelectTitleView: View {
    let name: String
    let nameVisible: Bool
    let suffixVisible: Bool
    let nameScale: CGFloat

    var body: some View {
        Text(titleContent)
            .bilalTitleText()
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .scaleEffect(nameScale, anchor: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Theme.Copy.goalSelectTitle(name: name))
            .accessibilityAddTraits(.isHeader)
    }

    private var titleContent: AttributedString {
        var result = AttributedString()
        var namePart = AttributedString(name)
        namePart.foregroundColor = nameVisible ? Theme.Colors.textPrimary : .clear
        result.append(namePart)

        var suffixPart = AttributedString(", what are you working on?")
        suffixPart.foregroundColor = suffixVisible ? Theme.Colors.textPrimary : .clear
        result.append(suffixPart)

        return result
    }
}

// MARK: - GoalSelectPillButton

struct GoalSelectPillButton: View {
    let text: String
    let isSelected: Bool
    let reduceMotion: Bool
    let action: () -> Void

    @State private var fillProgress: CGFloat = 0
    @State private var selectionHapticTrigger = false

    var body: some View {
        Button(action: {
            selectionHapticTrigger.toggle()
            action()
        }) {
            ZStack {
                Capsule()
                    .fill(Theme.Colors.surfaceAlt)

                Capsule()
                    .fill(Theme.Colors.buttonPrimaryBackground)
                    .scaleEffect(x: fillProgress, anchor: .leading)

                Text(text)
                    .bilalPillLabelText(isSelected: isSelected)
                    .foregroundStyle(Theme.Colors.textSecondary)

                Text(text)
                    .bilalPillSelectedLabelText()
                    .mask(alignment: .leading) {
                        Rectangle()
                            .scaleEffect(x: fillProgress, anchor: .leading)
                    }
            }
            .bilalSelectionPillChrome(isSelected: isSelected)
            .clipShape(Capsule())
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Spacing.pillHeight)
        }
        .buttonStyle(.plain)
        .onChange(of: isSelected) { _, selected in
            updateFillProgress(selected: selected)
        }
        .onAppear {
            if isSelected {
                fillProgress = 1
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: selectionHapticTrigger)
    }

    private func updateFillProgress(selected: Bool) {
        let target: CGFloat = selected ? 1 : 0
        if reduceMotion {
            fillProgress = target
        } else {
            withAnimation(Theme.Animation.goalPillFill) {
                fillProgress = target
            }
        }
    }
}

// MARK: - ProgressBar

struct ProgressBar: View {
    let progress: Double

    private var clampedProgress: Double

    init(progress: Double) {
        self.progress = progress
        self.clampedProgress = max(0, min(1, progress))
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Theme.Colors.progressBarTrack)
                    .frame(height: Theme.Spacing.progressBarHeight)

                Capsule()
                    .fill(Theme.Colors.progressBarFill)
                    .frame(
                        width: geometry.size.width * clampedProgress,
                        height: Theme.Spacing.progressBarHeight
                    )
            }
        }
        .frame(height: Theme.Spacing.progressBarHeight)
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
        .padding(.top, Theme.Spacing.progressBarInsetTop)
        .padding(.bottom, Theme.Spacing.progressBarInsetBottom)
    }
}

// MARK: - Preview

#Preview("Goal Select") {
    GoalSelectView(
        userName: "Adil",
        onSelect: { _ in },
        onCommit: {},
        onBack: {}
    )
}
