import SwiftUI

// MARK: - NotifSetupView

struct NotifSetupView: View {
    var onAllow: () -> Void
    var onBack: () -> Void

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.onboardingNavNotifications,
                    step: .notifSetup,
                    onBack: onBack
                )

                VStack(alignment: .leading, spacing: 18) {
                    Text(Theme.Copy.notifSetupTitle)
                        .bilalTitleText()
                        .accessibilityAddTraits(.isHeader)

                    Text(Theme.Copy.notifSetupBody)
                        .bilalBodySecondaryText()
                        .lineSpacing(4)
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)

                Spacer()

                VStack(spacing: 0) {
                    Button(action: onAllow) {
                        Text(Theme.Copy.notifSetupAllow)
                            .bilalPrimaryCTAStyle()
                    }
                    .buttonStyle(.bilalPrimaryCTA)

                    Text(Theme.Copy.notifSetupSettingsHint)
                        .bilalNotifFooterText()
                        .foregroundStyle(Theme.Colors.textTertiary)
                        .padding(.top, 14)
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.bottom, Theme.Spacing.onboardingCTABottom)
            }
        }
    }
}

// MARK: - Preview

#Preview("Notification Setup") {
    NotifSetupView(onAllow: {}, onBack: {})
}
