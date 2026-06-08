import Foundation
import SwiftData
import SwiftUI

// MARK: - GoalType

enum GoalType: String, Codable, CaseIterable, Identifiable {
    case allFive = "Pray all 5 on time"
    case fajrOnly = "Pray Fajr on time"
    case quranDaily = "Read Quran daily"

    var id: String { rawValue }

    var displayName: String { rawValue }
}

// MARK: - MissedLevel

enum MissedLevel: String, Codable, CaseIterable {
    case none = "None. I pray consistently."
    case few = "A few. Life got in the way."
    case most = "Most of them."
    case all = "All of them."
}

// MARK: - PrayerSlot

enum PrayerSlot: String, CaseIterable, Codable {
    case fajr = "F"
    case dhuhr = "D"
    case asr = "A"
    case maghrib = "M"
    case isha = "I"

    var displayName: String {
        switch self {
        case .fajr: return "Fajr"
        case .dhuhr: return "Dhuhr"
        case .asr: return "Asr"
        case .maghrib: return "Maghrib"
        case .isha: return "Isha"
        }
    }
}

// MARK: - UserGoal

@Model
final class UserGoal {
    var goalType: GoalType
    var startDate: Date
    var userName: String
    var missedLevel: MissedLevel
    var fajrTime: Date
    var notificationWindowMinutes: Int

    init(
        goalType: GoalType,
        startDate: Date = .now,
        userName: String = "",
        missedLevel: MissedLevel = .few,
        fajrTime: Date = .now,
        notificationWindowMinutes: Int = Theme.Notifications.defaultWindowMinutes
    ) {
        self.goalType = goalType
        self.startDate = Calendar.current.startOfDay(for: startDate)
        self.userName = userName
        self.missedLevel = missedLevel
        self.fajrTime = fajrTime
        self.notificationWindowMinutes = notificationWindowMinutes
    }
}

// MARK: - Preview Support

extension UserGoal {
    static var preview: UserGoal {
        UserGoal(
            goalType: .fajrOnly,
            userName: "Adil",
            missedLevel: .few,
            fajrTime: Calendar.current.date(bySettingHour: 5, minute: 30, second: 0, of: .now) ?? .now
        )
    }
}

#Preview("UserGoal Model") {
    let schema = Schema([UserGoal.self])
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    let goal = UserGoal.preview
    container.mainContext.insert(goal)

    return Text(goal.goalType.displayName)
        .bilalBodyText()
        .padding(Theme.Spacing.screenPaddingHorizontal)
        .bilalScreenBackground()
        .modelContainer(container)
}
