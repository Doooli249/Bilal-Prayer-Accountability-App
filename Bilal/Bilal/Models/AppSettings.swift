import Foundation
import SwiftData
import SwiftUI

// MARK: - AppSettings

@Model
final class AppSettings {
    var onboardingCompleted: Bool
    var notificationsEnabled: Bool

    init(onboardingCompleted: Bool = false, notificationsEnabled: Bool = false) {
        self.onboardingCompleted = onboardingCompleted
        self.notificationsEnabled = notificationsEnabled
    }
}

// MARK: - Preview Support

extension AppSettings {
    static var previewFresh: AppSettings {
        AppSettings(onboardingCompleted: false, notificationsEnabled: false)
    }

    static var previewOnboarded: AppSettings {
        AppSettings(onboardingCompleted: true, notificationsEnabled: true)
    }
}

#Preview("AppSettings Model") {
    let schema = Schema([AppSettings.self])
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let settings = AppSettings.previewFresh
    container.mainContext.insert(settings)

    return VStack(alignment: .leading, spacing: Theme.Spacing.sectionGap) {
        Text("Onboarding complete: \(settings.onboardingCompleted ? "yes" : "no")")
            .bilalBodyText()
        Text("Notifications enabled: \(settings.notificationsEnabled ? "yes" : "no")")
            .bilalCaptionText()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(Theme.Spacing.screenPaddingHorizontal)
    .bilalScreenBackground()
    .modelContainer(container)
}
