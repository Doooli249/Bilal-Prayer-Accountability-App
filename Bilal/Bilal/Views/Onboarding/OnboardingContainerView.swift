import SwiftUI
import SwiftData

struct OnboardingContainerView: View {
    @State private var viewModel = OnboardingViewModel()
    @Environment(\.modelContext) var modelContext

    var body: some View {
        ZStack {
            if !viewModel.didFinishOnboarding {
                onboardingContent
                    .transition(viewModel.transitionStyle == .horizontalSlide ? viewModel.slideTransition : .opacity)
            }
        }
    }

    @ViewBuilder
    private var onboardingContent: some View {
        switch viewModel.currentStep {
        case .splash:
            SplashView(onTap: {
                viewModel.performPrimaryAction(using: modelContext)
            })

        case .welcome:
            WelcomeView(onContinue: {
                viewModel.performPrimaryAction(using: modelContext)
            })

        case .differentiator:
            DifferentiatorView(onContinue: {
                viewModel.performPrimaryAction(using: modelContext)
            })

        case .honestQuestion:
            HonestQuestionView(
                onSelect: viewModel.setMissedLevel,
                onContinue: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .personalizedResponse:
            PersonalizedResponseView(
                missedLevel: viewModel.missedLevel ?? .none,
                onAutoAdvance: {
                    viewModel.performPrimaryAction(using: modelContext)
                }
            )

        case .nameEntry:
            NameEntryView(
                onSetName: viewModel.setUserName,
                onContinue: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .goalSelect:
            GoalSelectView(
                userName: viewModel.userName,
                onSelect: viewModel.selectGoal,
                onCommit: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .stakes:
            StakesView(
                userGoal: viewModel.selectedGoal ?? .allFive,
                missedLevel: viewModel.missedLevel ?? .few,
                onContinue: {
                    viewModel.performPrimaryAction(using: modelContext)
                }
            )

        case .rules:
            RulesView(
                onAccept: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .timeSetup:
            TimeSetupView(
                goalType: viewModel.selectedGoal ?? .allFive,
                onSetTime: { hour, minute, period in
                    viewModel.setFajrTime(hour: hour, minute: minute, period: period)
                },
                onContinue: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .streakPreview:
            StreakPreviewView(
                onContinue: {
                    viewModel.performPrimaryAction(using: modelContext)
                },
                onBack: viewModel.goBack
            )

        case .notifSetup:
            NotifSetupView(
                onAllow: {
                    Task { await viewModel.requestNotificationsAndContinue(using: modelContext) }
                },
                onBack: viewModel.goBack
            )

        case .commitment:
            CommitmentView(
                onComplete: {
                    viewModel.performPrimaryAction(using: modelContext)
                }
            )
        }
    }
}

#Preview {
    OnboardingContainerView()
        .background(Theme.Colors.background)
}
