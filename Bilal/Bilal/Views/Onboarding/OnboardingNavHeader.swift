import SwiftUI

// MARK: - OnboardingNavHeader

struct OnboardingNavHeader: View {
    let title: String
    var onBack: () -> Void

    private let tapTargetWidth: CGFloat = 44

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .bilalOnboardingNavChevron()
                    .frame(width: tapTargetWidth, height: Theme.Spacing.onboardingNavHeight, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Back")

            Spacer(minLength: 0)

            Text(title)
                .bilalSplashSubtitleText()

            Spacer(minLength: 0)

            Color.clear
                .frame(width: tapTargetWidth, height: Theme.Spacing.onboardingNavHeight)
        }
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
    }
}

// MARK: - Onboarding Form Header

struct OnboardingFormHeader: View {
    let title: String
    let step: OnboardingStep
    var onBack: () -> Void

    private var progress: Double {
        OnboardingProgress.fraction(for: step) ?? 0
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingNavHeader(title: title, onBack: onBack)

            ProgressBar(progress: progress)
                .accessibilityElement()
                .accessibilityLabel(Theme.Copy.onboardingProgressAccessibilityLabel)
                .accessibilityValue(OnboardingProgress.stepLabel(for: step) ?? "")
        }
    }
}

// MARK: - Preview

#Preview("Onboarding Nav Header") {
    OnboardingNavHeader(title: "COMMITMENT", onBack: {})
        .background(Theme.Colors.background)
}
