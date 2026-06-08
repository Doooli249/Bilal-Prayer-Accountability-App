import SwiftUI

// MARK: - MilestoneView

struct MilestoneView: View {
    let milestone: Milestone
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contentOpacity: Double = 0
    @State private var tapHintOpacity: Double = 0
    @State private var isInteractable = false
    @State private var milestoneHapticTrigger = false
    @State private var sequenceGeneration = 0

    private var messageLines: [String] {
        milestone.message.components(separatedBy: "\n")
    }

    private var firstLine: String {
        messageLines.first ?? milestone.message
    }

    private var remainingLines: String {
        messageLines.dropFirst().joined(separator: "\n")
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            BilalEmotionalGrain()

            BilalHorizonGlow(preset: .milestone(milestone))

            milestoneGraphic
                .opacity(contentOpacity)

            VStack(spacing: 0) {
                Spacer()

                milestoneMessage
                    .opacity(contentOpacity)

                if milestone == .hundred {
                    Text(Theme.Copy.stakesTapToContinue)
                        .bilalStakesTapHintText()
                        .foregroundStyle(Theme.Colors.textInactive)
                        .opacity(tapHintOpacity)
                        .padding(.top, Theme.Spacing.milestoneHundredFooterGap)
                        .padding(.bottom, Theme.Spacing.stakesTapHintBottom)
                        .accessibilityHidden(tapHintOpacity < 0.5)
                } else {
                    Spacer()
                }
            }
        }
        .bilalEdgeVignette()
        .contentShape(Rectangle())
        .onTapGesture {
            guard isInteractable else { return }
            dismiss()
        }
        .onAppear(perform: startPresentation)
        .onDisappear {
            sequenceGeneration += 1
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(isInteractable ? "Double tap to dismiss" : "")
        .accessibilityAddTraits(.isModal)
        .sensoryFeedback(.impact(weight: .light), trigger: milestoneHapticTrigger)
    }

    /// Per-milestone atmospheric graphic, reusing the commitment treatments at reduced
    /// intensity. Day 100 keeps its existing illuminated horizon treatment only.
    @ViewBuilder
    private var milestoneGraphic: some View {
        switch milestone {
        case .seven:
            CommitmentDescendingLight(appeared: true)
                .opacity(Theme.Layout.milestoneDay7LightOpacity)
        case .twentyOne:
            CommitmentBeaconRays(appeared: true)
                .opacity(Theme.Layout.milestoneDay21BeaconOpacity)
        case .forty:
            CommitmentPlanetHorizon(rimTint: Theme.Colors.commitmentPlanetRimAmber)
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var milestoneMessage: some View {
        if milestone == .hundred {
            BilalSerifOverlayMessage(
                style: .milestone,
                firstLine: firstLine,
                remainingLines: remainingLines,
                footerGap: Theme.Spacing.milestoneHundredFooterGap
            ) {
                MilestoneHundredPersonalFooter()
            }
        } else {
            BilalSerifOverlayMessage(
                style: .milestone,
                firstLine: firstLine,
                remainingLines: remainingLines
            )
        }
    }

    private var accessibilityLabel: String {
        var label = milestone.message.replacingOccurrences(of: "\n", with: " ")
        if milestone == .hundred {
            label += " \(Theme.Copy.milestoneHundredPersonal)"
        }
        return label
    }

    private func startPresentation() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        contentOpacity = 0
        tapHintOpacity = 0
        isInteractable = false

        if reduceMotion {
            contentOpacity = 1
            isInteractable = true
            if milestone == .hundred {
                tapHintOpacity = 1
            }
            return
        }

        withAnimation(.easeInOut(duration: Theme.Animation.milestoneFadeIn)) {
            contentOpacity = 1
        }

        schedule(after: Theme.Animation.milestoneFadeIn, generation: generation) {
            milestoneHapticTrigger.toggle()
        }

        schedule(after: Theme.Animation.milestoneInteractableDelay, generation: generation) {
            isInteractable = true
        }

        if milestone == .hundred {
            schedule(after: Theme.Animation.milestoneDay100CTADelay, generation: generation) {
                withAnimation(.easeOut(duration: Theme.Animation.stakesTapHintFade)) {
                    tapHintOpacity = 1
                }
            }
        }
    }

    private func dismiss() {
        guard isInteractable else { return }

        if reduceMotion {
            onDismiss()
            return
        }

        withAnimation(.easeInOut(duration: Theme.Animation.milestoneFadeOut)) {
            contentOpacity = 0
            tapHintOpacity = 0
        }

        schedule(after: Theme.Animation.milestoneFadeOut, generation: sequenceGeneration) {
            onDismiss()
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

// MARK: - Day 100 personal statement

private struct MilestoneHundredPersonalFooter: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.streakEmptyHeaderGap) {
            Rectangle()
                .frame(
                    width: Theme.Layout.milestoneHundredPersonalDividerWidth,
                    height: Theme.Layout.milestoneHundredPersonalDividerHeight
                )
                .foregroundStyle(Theme.Colors.textInactive)

            Text(Theme.Copy.milestoneHundredPersonal)
                .bilalMilestoneHundredPersonalText()
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Identifiable

extension Milestone: Identifiable {
    var id: Int { rawValue }
}

// MARK: - Preview

#Preview("Milestone — Seven") {
    MilestoneView(milestone: .seven, onDismiss: {})
}

#Preview("Milestone — Hundred") {
    MilestoneView(milestone: .hundred, onDismiss: {})
}
