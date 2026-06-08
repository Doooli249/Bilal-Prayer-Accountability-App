import SwiftUI

// MARK: - Weekly Review Day

struct WeeklyReviewDay: Identifiable {
    let date: Date
    let isCompleted: Bool
    let label: String

    var id: Date { date }
}

// MARK: - Weekly Review Storage

enum WeeklyReviewStorage {
    private static let lastShownKey = "last_weekly_review_shown"

    static var shouldPresent: Bool {
        guard Calendar.current.component(.weekday, from: Date()) == 1 else { return false }
        return UserDefaults.standard.string(forKey: lastShownKey) != todayDateString
    }

    static func markPresented() {
        UserDefaults.standard.set(todayDateString, forKey: lastShownKey)
    }

    private static var todayDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

// MARK: - Weekly Review Builder

enum WeeklyReviewBuilder {
    private static let weekdayLabels = ["M", "T", "W", "T", "F", "S", "S"]

    static func weekDays(from records: [DayRecord]) -> [WeeklyReviewDay] {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7
        guard let monday = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) else {
            return []
        }

        let recordByDay = Dictionary(
            records.map { (DayRecord.normalizedDate(from: $0.date), $0) },
            uniquingKeysWith: { first, _ in first }
        )

        return (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: monday) ?? today
            let normalized = DayRecord.normalizedDate(from: date)
            return WeeklyReviewDay(
                date: normalized,
                isCompleted: recordByDay[normalized]?.completed == true,
                label: weekdayLabels[offset]
            )
        }
    }
}

// MARK: - WeeklyReviewView

struct WeeklyReviewView: View {
    let weekDays: [WeeklyReviewDay]
    let onDismiss: () -> Void

    private var daysCompleted: Int {
        weekDays.filter(\.isCompleted).count
    }

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.weeklyReviewStackGap) {
                Spacer()

                Text(Self.reviewCopy(daysCompleted: daysCompleted))
                    .bilalWeeklyReviewTitleText()
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)

                HStack(spacing: Theme.Layout.weeklyReviewCellGap) {
                    ForEach(weekDays) { day in
                        VStack(spacing: Theme.Spacing.weeklyReviewDayLabelGap) {
                            WeeklyReviewCell(isCompleted: day.isCompleted)

                            Text(day.label)
                                .bilalWeeklyReviewDayLabelText()
                        }
                    }
                }

                Spacer()

                Button(action: dismiss) {
                    Text(Theme.Copy.weeklyReviewStartWeek)
                        .bilalPrimaryCTAStyle()
                }
                .buttonStyle(.bilalPrimaryCTA)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.bottom, Theme.Spacing.onboardingCTABottom)
            }
        }
        .accessibilityElement(children: .contain)
    }

    static func reviewCopy(daysCompleted: Int) -> String {
        switch daysCompleted {
        case 7:
            return "Perfect week. Seven calls answered."
        case 5, 6:
            return "Nearly perfect. You know what to do this week."
        case 3, 4:
            return "Half. Bilal didn't do half."
        case 1, 2:
            return "This week is a fresh page."
        default:
            return "The call was made every day. You can still answer it."
        }
    }

    private func dismiss() {
        WeeklyReviewStorage.markPresented()
        onDismiss()
    }
}

// MARK: - Weekly Review Cell

private struct WeeklyReviewCell: View {
    let isCompleted: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.streakCell, style: .continuous)
            .fill(isCompleted ? Theme.Colors.completed : Theme.Colors.streakGridEmpty)
            .frame(
                width: Theme.Layout.weeklyReviewCellSize,
                height: Theme.Layout.weeklyReviewCellSize
            )
            .fixedSize()
            .accessibilityLabel(
                isCompleted
                    ? Theme.Copy.weeklyReviewCellCompleted
                    : Theme.Copy.weeklyReviewCellMissed
            )
    }
}

// MARK: - Preview

#Preview("Weekly Review") {
    WeeklyReviewView(
        weekDays: WeeklyReviewBuilder.weekDays(from: [
            DayRecord(date: .now, completed: true),
            DayRecord(
                date: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now,
                completed: false
            )
        ]),
        onDismiss: {}
    )
}
