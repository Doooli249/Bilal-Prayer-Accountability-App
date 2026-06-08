import Foundation
import Observation
import SwiftData
import SwiftUI
import UserNotifications

// MARK: - Onboarding Step

enum OnboardingStep: Equatable {
    case splash
    case welcome
    case differentiator
    case honestQuestion
    case personalizedResponse
    case nameEntry
    case goalSelect
    case stakes
    case rules
    case timeSetup
    case streakPreview
    case notifSetup
    case commitment
}

enum OnboardingTransitionStyle: Equatable {
    case horizontalSlide
    case fade
}

// MARK: - Onboarding View Model

@Observable
@MainActor
final class OnboardingViewModel {

    private(set) var currentStep: OnboardingStep = .splash
    private(set) var transitionStyle: OnboardingTransitionStyle = .horizontalSlide
    private(set) var didFinishOnboarding = false

    private(set) var missedLevel: MissedLevel?
    private(set) var userName: String = ""
    private(set) var selectedGoal: GoalType?
    private(set) var fajrTime: Date = Calendar.current.date(
        bySettingHour: 5,
        minute: 30,
        second: 0,
        of: Date()
    ) ?? Date()

    var slideTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    // MARK: - Capture

    func setMissedLevel(_ level: MissedLevel) {
        missedLevel = level
    }

    func setUserName(_ name: String) {
        userName = name.trimmingCharacters(in: .whitespaces)
    }

    func selectGoal(_ goal: GoalType) {
        selectedGoal = goal
    }

    func setFajrTime(hour: Int, minute: Int, period: String) {
        var hour24 = hour % 12
        if period == "PM" {
            hour24 += 12
        }

        fajrTime = Calendar.current.date(
            bySettingHour: hour24,
            minute: minute,
            second: 0,
            of: Date()
        ) ?? fajrTime
    }

    // MARK: - Navigation

    func goBack() {
        guard let previous = previousStep(for: currentStep) else { return }
        let style = backTransitionStyle(from: currentStep)
        advance(to: previous, style: style)
    }

    func performPrimaryAction(using modelContext: ModelContext) {
        switch currentStep {
        case .splash:
            advance(to: .welcome, style: .horizontalSlide)

        case .welcome:
            advance(to: .differentiator, style: .horizontalSlide)

        case .differentiator:
            advance(to: .honestQuestion, style: .horizontalSlide)

        case .honestQuestion:
            advance(to: .personalizedResponse, style: .horizontalSlide)

        case .personalizedResponse:
            advance(to: .nameEntry, style: .fade)

        case .nameEntry:
            advance(to: .goalSelect, style: .horizontalSlide)

        case .goalSelect:
            advance(to: .stakes, style: .fade)

        case .stakes:
            advance(to: .rules, style: .fade)

        case .rules:
            advance(to: .timeSetup, style: .horizontalSlide)

        case .timeSetup:
            advance(to: .streakPreview, style: .horizontalSlide)

        case .streakPreview:
            advance(to: .notifSetup, style: .horizontalSlide)

        case .notifSetup:
            Task { await requestNotificationsAndContinue(using: modelContext) }

        case .commitment:
            completeOnboarding(using: modelContext)
        }
    }

    func requestNotificationsAndContinue(using modelContext: ModelContext) async {
        let center = UNUserNotificationCenter.current()
        let granted: Bool

        do {
            granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            granted = false
        }

        let settings = await center.notificationSettings()
        let authorized: Bool
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            authorized = true
        default:
            authorized = granted
        }

        if let appSettings = fetchSettings(in: modelContext) {
            appSettings.notificationsEnabled = authorized
            save(modelContext)
        }

        advance(to: .commitment, style: .fade)
    }

    // MARK: - Private

    private func previousStep(for step: OnboardingStep) -> OnboardingStep? {
        switch step {
        case .splash:
            return nil
        case .welcome:
            return .splash
        case .differentiator:
            return .welcome
        case .honestQuestion:
            return .differentiator
        case .personalizedResponse:
            return .honestQuestion
        case .nameEntry:
            return .personalizedResponse
        case .goalSelect:
            return .nameEntry
        case .stakes:
            return .goalSelect
        case .rules:
            return .stakes
        case .timeSetup:
            return .rules
        case .streakPreview:
            return .timeSetup
        case .notifSetup:
            return .streakPreview
        case .commitment:
            return nil
        }
    }

    private func backTransitionStyle(from step: OnboardingStep) -> OnboardingTransitionStyle {
        switch step {
        case .nameEntry, .commitment, .stakes, .rules, .timeSetup:
            return .fade
        default:
            return .horizontalSlide
        }
    }

    private func advance(to step: OnboardingStep, style: OnboardingTransitionStyle) {
        transitionStyle = style
        withAnimation(.easeInOut(duration: Theme.Animation.screenTransition)) {
            currentStep = step
        }
    }

    private func completeOnboarding(using modelContext: ModelContext) {
        guard let goalType = selectedGoal,
              let missedLevel else { return }

        let existingGoals = (try? modelContext.fetch(FetchDescriptor<UserGoal>())) ?? []
        existingGoals.forEach { modelContext.delete($0) }

        let goal = UserGoal(
            goalType: goalType,
            startDate: Date(),
            userName: userName,
            missedLevel: missedLevel,
            fajrTime: fajrTime,
            notificationWindowMinutes: goalType == .fajrOnly
                ? Theme.Notifications.fajrWindowMinutes
                : Theme.Notifications.defaultWindowMinutes
        )
        modelContext.insert(goal)

        let settings = fetchSettings(in: modelContext) ?? AppSettings()
        if fetchSettings(in: modelContext) == nil {
            modelContext.insert(settings)
        }
        settings.onboardingCompleted = true
        save(modelContext)

        PrayerTimeService.shared.requestLocationPermission()

        Task {
            await NotificationManager.shared.syncReminderState()
        }

        withAnimation(.easeOut(duration: Theme.Animation.fadeTransition)) {
            didFinishOnboarding = true
        }
    }

    private func fetchSettings(in modelContext: ModelContext) -> AppSettings? {
        (try? modelContext.fetch(FetchDescriptor<AppSettings>()))?.first
    }

    private func save(_ modelContext: ModelContext) {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Onboarding save failed: \(error)")
        }
    }
}

#Preview("Onboarding View Model") {
    OnboardingContainerView()
}
