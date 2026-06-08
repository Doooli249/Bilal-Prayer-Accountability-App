import SwiftUI

// MARK: - RulesView

/// Contract screen — three rules, declaration, and explicit acceptance.
struct RulesView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var revealedRules: Set<Int> = []
    @State private var declarationVisible = false
    @State private var showCTA = false
    @State private var ctaVisible = false
    @State private var contentScale: CGFloat = 1.0
    @State private var isAccepting = false
    @State private var acceptHapticTrigger = false
    @State private var sequenceGeneration = 0

    var onAccept: () -> Void
    var onBack: () -> Void

    private let ruleDelays: [Double] = [
        Theme.Animation.rulesRule1Delay,
        Theme.Animation.rulesRule2Delay,
        Theme.Animation.rulesRule3Delay
    ]

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .rules)

            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.rulesNavTitle,
                    step: .rules,
                    onBack: onBack
                )

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(Theme.Copy.rulesTitle)
                            .bilalRulesTitleText()
                            .foregroundStyle(Theme.Colors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)

                        VStack(alignment: .leading, spacing: Theme.Spacing.rulesListGap) {
                            ForEach(Array(Theme.Copy.rulesItems.enumerated()), id: \.offset) { index, rule in
                                ruleRow(rule)
                                    .opacity(revealedRules.contains(index) ? 1 : 0)
                                    .offset(y: revealedRules.contains(index) ? 0 : Theme.Animation.rulesRevealOffset)
                            }
                        }
                        .padding(.top, Theme.Spacing.rulesTitleToRules)

                        Text(Theme.Copy.rulesDeclaration)
                            .bilalRulesDeclarationText()
                            .foregroundStyle(Theme.Colors.textDisabled)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .multilineTextAlignment(.center)
                            .padding(.top, Theme.Spacing.rulesDeclarationTop)
                            .opacity(declarationVisible ? 1 : 0)
                    }
                    .padding(.horizontal, Theme.Spacing.welcomeDeclarationLeading)
                    .padding(.top, Theme.Spacing.rulesContentTop)
                    .padding(.bottom, Theme.Spacing.sectionGap)
                }

                Spacer(minLength: 0)

                if showCTA {
                    Button(action: handleAccept) {
                        Text(Theme.Copy.rulesAccept)
                            .bilalNameEntryContinueLabel()
                            .frame(maxWidth: .infinity)
                            .bilalPrimaryCTAStyle()
                    }
                    .buttonStyle(.bilalPrimaryCTA)
                    .padding(.horizontal, Theme.Spacing.welcomeDeclarationLeading)
                    .padding(.bottom, Theme.Spacing.onboardingCTABottom)
                    .opacity(ctaVisible ? 1 : 0)
                    .accessibilityHint("Accepts Bilal's accountability rules")
                }
            }
            .scaleEffect(contentScale)
        }
        .onAppear(perform: startRevealSequence)
        .onDisappear {
            sequenceGeneration += 1
        }
        .sensoryFeedback(.impact(weight: .heavy), trigger: acceptHapticTrigger)
    }

    private func ruleRow(_ rule: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("—")
                .bilalRulesItemText()
                .foregroundStyle(Theme.Colors.textPrimary)

            Text(rule)
                .bilalRulesItemText()
                .foregroundStyle(Theme.Colors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Reveal

    private func startRevealSequence() {
        sequenceGeneration += 1
        let generation = sequenceGeneration

        revealedRules = []
        declarationVisible = false
        showCTA = false
        ctaVisible = false
        contentScale = 1.0
        isAccepting = false

        if reduceMotion {
            revealedRules = Set(0..<Theme.Copy.rulesItems.count)
            declarationVisible = true
            showCTA = true
            ctaVisible = true
            return
        }

        revealRules(generation: generation)
    }

    private func revealRules(generation: Int) {
        for index in Theme.Copy.rulesItems.indices {
            let delay = index < ruleDelays.count ? ruleDelays[index] : ruleDelays.last ?? 0
            schedule(after: delay, generation: generation) {
                withAnimation(.easeOut(duration: Theme.Animation.rulesItemReveal)) {
                    _ = revealedRules.insert(index)
                }
            }
        }

        schedule(after: Theme.Animation.rulesDeclarationDelay, generation: generation) {
            withAnimation(.easeOut(duration: Theme.Animation.rulesDeclarationFade)) {
                declarationVisible = true
            }
        }

        schedule(after: Theme.Animation.rulesCTADelay, generation: generation) {
            showCTA = true
            withAnimation(.easeOut(duration: Theme.Animation.rulesItemReveal)) {
                ctaVisible = true
            }
        }
    }

    // MARK: - Accept

    private func handleAccept() {
        guard !isAccepting else { return }
        isAccepting = true
        acceptHapticTrigger.toggle()

        guard !reduceMotion else {
            onAccept()
            return
        }

        withAnimation(.easeOut(duration: Theme.Animation.rulesAcceptCompress)) {
            contentScale = Theme.Animation.rulesAcceptScale
        }

        schedule(after: Theme.Animation.rulesAcceptCompress, generation: sequenceGeneration) {
            withAnimation(.easeOut(duration: Theme.Animation.rulesAcceptRelease)) {
                contentScale = 1.0
            }

            schedule(after: Theme.Animation.rulesAcceptRelease, generation: sequenceGeneration) {
                onAccept()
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
    RulesView(onAccept: {}, onBack: {})
}
