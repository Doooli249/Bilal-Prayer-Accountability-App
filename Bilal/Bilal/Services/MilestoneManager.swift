import Foundation

// MARK: - Milestone

enum Milestone: Int, CaseIterable {
    case three = 3
    case seven = 7
    case twentyOne = 21
    case forty = 40
    case hundred = 100

    var message: String {
        switch self {
        case .three:
            return "Three days. Bilal never stopped at three."
        case .seven:
            return "Seven days.\nThis is where most people stop.\nYou didn't."
        case .twentyOne:
            return "Twenty-one days.\nThe call is becoming part of you."
        case .forty:
            return "Forty days.\nThis is no longer a streak.\nThis is who you are."
        case .hundred:
            return "One hundred days.\nUnbroken."
        }
    }
}

// MARK: - MilestoneManager

final class MilestoneManager {
    static func milestone(for streak: Int) -> Milestone? {
        Milestone(rawValue: streak)
    }

    static func hasShownMilestone(_ milestone: Milestone) -> Bool {
        UserDefaults.standard.bool(forKey: "milestone_shown_\(milestone.rawValue)")
    }

    static func markMilestoneShown(_ milestone: Milestone) {
        UserDefaults.standard.set(true, forKey: "milestone_shown_\(milestone.rawValue)")
    }
}
