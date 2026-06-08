import SwiftUI

// MARK: - PersonalizedResponseView

struct PersonalizedResponseView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let missedLevel: MissedLevel
    @State private var visibleLineCount = 0
    @State private var contentOpacity: Double = 1
    @State private var progress: Double = 0
    @State private var sequenceGeneration = 0

    var onAutoAdvance: () -> Void

    private var lines: [String] {
        Theme.Copy.personalizedResponseLines(for: missedLevel)
    }

    private var totalScreenDuration: Double {
        guard let lastIndex = lines.indices.last else { return 0 }
        return lineRevealDelay(for: lastIndex)
            + lineRevealDuration(for: lastIndex)
            + Theme.Animation.responseHoldBeforeAdvance
            + Theme.Animation.responseFadeOut
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            BilalEmotionalGrain()

            CommitmentDescendingLight(appeared: true)
                .opacity(Theme.Layout.personalizedDescendingLightOpacity)

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: Theme.Spacing.personalizedBridgeGap) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                        Text(line)
                            .modifier(PersonalizedLineStyle(role: lineRole(for: index)))
                            .multilineTextAlignment(.center)
                            .opacity(index < visibleLineCount ? 1 : 0)
                            .animation(
                                reduceMotion ? nil : lineFadeAnimation(for: index),
                                value: visibleLineCount
                            )
                    }
                }
                .frame(maxWidth: Theme.Layout.personalizedResponseMaxWidth)
                .opacity(contentOpacity)
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: Theme.Animation.responseFadeOut),
                    value: contentOpacity
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel(lines.joined(separator: " "))

                Spacer()

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Theme.Colors.progressGradientStart,
                                Theme.Colors.progressGradientEnd
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: Theme.Spacing.progressBarHeight)
                    .scaleEffect(x: progress, anchor: .leading)
                    .opacity(contentOpacity)
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: Theme.Animation.responseFadeOut),
                        value: contentOpacity
                    )
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.onboardingCTABottom)
            }
            .onAppear(perform: startSequence)
            .onDisappear {
                sequenceGeneration += 1
            }
        }
        .bilalEdgeVignette()
    }

    private func lineRole(for index: Int) -> PersonalizedLineStyle.Role {
        switch index {
        case 0: return .bridge
        case 1: return .primary
        default: return .secondary
        }
    }

    private func lineFadeAnimation(for index: Int) -> Animation {
        .easeInOut(duration: lineRevealDuration(for: index))
    }

    private func lineRevealDelay(for index: Int) -> Double {
        switch index {
        case 0:
            return Theme.Animation.responseContextDelay
        case 1:
            return Theme.Animation.responseLine1Delay
        default:
            return Theme.Animation.responseLine2Delay
                + Double(index - 2) * (Theme.Animation.responseLine2Reveal + Theme.Animation.personalizedLinePause)
        }
    }

    private func lineRevealDuration(for index: Int) -> Double {
        switch index {
        case 0:
            return Theme.Animation.responseContextReveal
        case 1:
            return Theme.Animation.responseLine1Reveal
        default:
            return Theme.Animation.responseLine2Reveal
        }
    }

    private func startSequence() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        progress = 0
        contentOpacity = 1

        if reduceMotion {
            visibleLineCount = lines.count
            DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.fadeTransition) {
                guard generation == sequenceGeneration else { return }
                onAutoAdvance()
            }
            return
        }

        revealLinesSequentially(generation: generation)

        let advanceAt = lineRevealDelay(for: lines.count - 1)
            + lineRevealDuration(for: lines.count - 1)
            + Theme.Animation.responseHoldBeforeAdvance

        withAnimation(.linear(duration: advanceAt)) {
            progress = 1
        }

        schedule(after: advanceAt, generation: generation) {
            completeAndAdvance(generation: generation)
        }
    }

    private func revealLinesSequentially(generation: Int) {
        visibleLineCount = 0

        for index in lines.indices {
            let delay = lineRevealDelay(for: index)
            schedule(after: delay, generation: generation) {
                withAnimation(lineFadeAnimation(for: index)) {
                    visibleLineCount = index + 1
                }
            }
        }
    }

    private func completeAndAdvance(generation: Int) {
        guard generation == sequenceGeneration else { return }

        withAnimation(.easeInOut(duration: Theme.Animation.responseFadeOut)) {
            contentOpacity = 0
        }

        schedule(after: Theme.Animation.responseFadeOut, generation: generation) {
            onAutoAdvance()
        }
    }

    private func schedule(after delay: Double, generation: Int, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            guard generation == sequenceGeneration else { return }
            action()
        }
    }
}

// MARK: - Line Style

private struct PersonalizedLineStyle: ViewModifier {
    enum Role {
        case bridge
        case primary
        case secondary
    }

    let role: Role

    @ViewBuilder
    func body(content: Content) -> some View {
        switch role {
        case .bridge:
            content.bilalPersonalizedBridgeText()
        case .primary:
            content.bilalPersonalizedHeadlinePrimaryText()
        case .secondary:
            content.bilalPersonalizedHeadlineSecondaryText()
        }
    }
}

// MARK: - Preview

#Preview("Personalized Response — Few") {
    PersonalizedResponseView(missedLevel: .few, onAutoAdvance: {})
}

#Preview("Personalized Response — Most") {
    PersonalizedResponseView(missedLevel: .most, onAutoAdvance: {})
}

#Preview("Personalized Response — All") {
    PersonalizedResponseView(missedLevel: .all, onAutoAdvance: {})
}
