import Foundation

// MARK: - Onboarding Progress

enum OnboardingProgress {
    private static let formSteps: [OnboardingStep] = [
        .honestQuestion,
        .nameEntry,
        .goalSelect,
        .rules,
        .timeSetup,
        .streakPreview,
        .notifSetup
    ]

    static func fraction(for step: OnboardingStep) -> Double? {
        guard let index = formSteps.firstIndex(of: step) else { return nil }
        return Double(index + 1) / Double(formSteps.count)
    }

    static func stepLabel(for step: OnboardingStep) -> String? {
        guard let index = formSteps.firstIndex(of: step) else { return nil }
        return "Step \(index + 1) of \(formSteps.count)"
    }
}
