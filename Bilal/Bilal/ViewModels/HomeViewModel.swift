import Foundation
import SwiftData
import SwiftUI

// MARK: - Countdown Urgency

enum HomeCountdownUrgency: Equatable {
    case distant
    case imminent
    case activeWindow
}

// MARK: - Home View Model

@Observable
@MainActor
final class HomeViewModel {

    let streakViewModel = StreakViewModel()

    private(set) var goalTitle: String = ""
    private(set) var formattedDate: String = ""
    private(set) var streakCount: Int = 0
    private(set) var isDayComplete: Bool = false
    private(set) var isActivePrayerCheckedIn: Bool = false
    private(set) var canCheckIn: Bool = false
    private(set) var isMissedPrayerState: Bool = false
    private(set) var hasGoal: Bool = false
    private(set) var userName: String = ""
    private(set) var prayersCompleted: [String] = []
    private(set) var activePrayer: PrayerSlot?
    private(set) var showsPrayerDots: Bool = true
    private(set) var windowCountdown: String = ""
    private(set) var countdownUrgency: HomeCountdownUrgency = .distant
    private(set) var showNotificationsDeniedBanner = false
    private(set) var hasAnyDayRecords: Bool = false

    private var schedule: PrayerSchedule?
    private var ringFocus: RingFocus?
    private var goalType: GoalType = .allFive

    var activePrayerName: String {
        ringFocus?.displayName ?? Theme.Copy.homeDefaultPrayer
    }

    var weekColumns: [StreakWeekColumn] {
        streakViewModel.weekColumns
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "EEEE, MMMM d."
        return formatter
    }()

    // MARK: Load

    func load(using modelContext: ModelContext) {
        formattedDate = Self.dateFormatter.string(from: Date())
        rebuildLocalState(using: modelContext)

        Task {
            await refreshNotificationBanner()
            await refreshSchedule(using: modelContext)
        }
    }

    private func refreshNotificationBanner() async {
        showNotificationsDeniedBanner = !(await NotificationManager.shared.isAuthorizedForReminders())
    }

    func refreshSchedule(using modelContext: ModelContext) async {
        await PrayerTimeService.shared.refreshTodayIfNeeded()
        rebuildLocalState(using: modelContext)
        await NotificationManager.shared.syncReminderState()
    }

    func updateCountdown() {
        guard let schedule else {
            windowCountdown = ""
            countdownUrgency = .distant
            return
        }

        let now = Date()

        if let active = schedule.activeAccountability(now: now, completed: prayersCompleted) {
            if now < active.windowEnd {
                let minutes = schedule.minutesRemaining(until: active.windowEnd)
                if minutes > 0 {
                    windowCountdown = Theme.Copy.windowRemaining(minutes: minutes)
                    countdownUrgency = .activeWindow
                    return
                }
            }
            applyNextPrayerCountdown(schedule: schedule, after: now)
            return
        }

        if let focus = ringFocus, now < focus.windowEnd {
            let formatted = Self.prayerCountdown(
                name: focus.displayName,
                until: focus.windowEnd,
                now: now
            )
            windowCountdown = formatted.text
            countdownUrgency = formatted.urgency
            return
        }

        applyNextPrayerCountdown(schedule: schedule, after: now)
    }

    private func applyNextPrayerCountdown(schedule: PrayerSchedule, after now: Date) {
        if let next = schedule.nextUncompletedPrayer(after: now, completed: prayersCompleted) {
            let formatted = Self.prayerCountdown(name: next.displayName, until: next.start, now: now)
            windowCountdown = formatted.text
            countdownUrgency = formatted.urgency
        } else {
            windowCountdown = ""
            countdownUrgency = .distant
        }
    }

    private static func prayerCountdown(
        name: String,
        until date: Date,
        now: Date
    ) -> (text: String, urgency: HomeCountdownUrgency) {
        let totalMinutes = max(1, Int(ceil(date.timeIntervalSince(now) / 60)))

        if totalMinutes > 60 {
            let hours = totalMinutes / 60
            let minutes = totalMinutes % 60
            return (
                Theme.Copy.prayerInHoursMinutes(prayer: name, hours: hours, minutes: minutes),
                .distant
            )
        }

        return (
            Theme.Copy.prayerInMinutes(prayer: name, minutes: totalMinutes),
            .imminent
        )
    }

    // MARK: Check-In

    func checkIn(using modelContext: ModelContext) {
        guard canCheckIn, let code = ringFocus?.code else { return }

        let today = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<DayRecord>()
        let records = (try? modelContext.fetch(descriptor)) ?? []

        let record: DayRecord
        if let existing = records.first(where: { Calendar.current.startOfDay(for: $0.date) == today }) {
            record = existing
        } else {
            record = DayRecord(date: today)
            modelContext.insert(record)
        }

        record.addPrayerCompleted(code)

        if let schedule {
            if schedule.isDayComplete(completed: record.prayersCompleted) {
                record.markCompleted()
            }
        }

        save(modelContext)

        Task {
            await NotificationManager.shared.clearAllOnCheckIn()
        }

        rebuildLocalState(using: modelContext)
    }

    // MARK: Private

    private func rebuildLocalState(using modelContext: ModelContext) {
        formattedDate = Self.dateFormatter.string(from: Date())

        let goals = (try? modelContext.fetch(FetchDescriptor<UserGoal>())) ?? []
        let records = (try? modelContext.fetch(FetchDescriptor<DayRecord>())) ?? []

        guard let goal = goals.first else {
            resetEmpty()
            streakViewModel.rebuild(records: records, goalStartDate: Date())
            return
        }

        hasGoal = true
        goalType = goal.goalType
        goalTitle = goal.goalType.displayName
        userName = goal.userName
        showsPrayerDots = goal.goalType != .quranDaily

        let today = Calendar.current.startOfDay(for: Date())
        let todayRecord = records.first {
            Calendar.current.startOfDay(for: $0.date) == today
        }
        prayersCompleted = todayRecord?.prayersCompleted ?? []
        isDayComplete = todayRecord?.completed == true

        let times = goal.goalType == .quranDaily ? nil : PrayerTimeService.shared.cachedTimesForTodaySync()

        schedule = PrayerSchedule(
            goalType: goal.goalType,
            prayerTimes: times,
            quranReminderTime: goal.fajrTime,
            accountabilityWindowMinutes: goal.notificationWindowMinutes
        )

        applyRingPresentation(completed: prayersCompleted)

        streakCount = StreakViewModel.currentStreak(from: records)
        hasAnyDayRecords = !records.isEmpty
        streakViewModel.rebuild(records: records, goalStartDate: goal.startDate)
        updateCountdown()
    }

    private func resetEmpty() {
        hasGoal = false
        goalTitle = ""
        userName = ""
        streakCount = 0
        isDayComplete = false
        isActivePrayerCheckedIn = false
        canCheckIn = false
        isMissedPrayerState = false
        prayersCompleted = []
        activePrayer = nil
        showsPrayerDots = true
        windowCountdown = ""
        countdownUrgency = .distant
        schedule = nil
        ringFocus = nil
        hasAnyDayRecords = false
    }

    private func applyRingPresentation(completed: [String]) {
        guard let schedule else {
            ringFocus = nil
            activePrayer = nil
            isActivePrayerCheckedIn = isDayComplete
            canCheckIn = false
            isMissedPrayerState = false
            return
        }

        if let open = schedule.openCheckInWindow(completed: completed) {
            ringFocus = RingFocus(
                displayName: open.displayName,
                code: open.code,
                isCheckedIn: false,
                windowEnd: open.windowEnd
            )
            activePrayer = PrayerSlot.from(code: open.code)
            isActivePrayerCheckedIn = false
            canCheckIn = true
            isMissedPrayerState = false
            return
        }

        if let active = schedule.activeAccountability(completed: completed),
           !completed.contains(active.code),
           Date() >= active.windowEnd {
            ringFocus = RingFocus(
                displayName: active.displayName,
                code: active.code,
                isCheckedIn: false,
                windowEnd: active.windowEnd
            )
            activePrayer = PrayerSlot.from(code: active.code)
            isActivePrayerCheckedIn = false
            canCheckIn = false
            isMissedPrayerState = true
            return
        }

        ringFocus = schedule.ringFocus(completed: completed)
        activePrayer = ringFocus.flatMap { PrayerSlot.from(code: $0.code) }

        if let focus = ringFocus {
            isActivePrayerCheckedIn = completed.contains(focus.code)
            canCheckIn = !isActivePrayerCheckedIn && schedule.activeAccountability(completed: completed) != nil
        } else {
            isActivePrayerCheckedIn = isDayComplete
            canCheckIn = false
        }

        isMissedPrayerState = false
    }

    private func save(_ modelContext: ModelContext) {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Home save failed: \(error)")
        }
    }
}

// MARK: - Prayer Time Cache (sync read)

extension PrayerTimeService {
    func cachedTimesForTodaySync() -> PrayerTimes? {
        guard let data = UserDefaults.standard.data(forKey: "bilal_prayer_times"),
              let cached = try? JSONDecoder().decode(CachedPrayerTimesSnapshot.self, from: data),
              Calendar.current.startOfDay(for: cached.date) == Calendar.current.startOfDay(for: Date()) else {
            return nil
        }
        return cached.times
    }
}

private struct CachedPrayerTimesSnapshot: Codable {
    let date: Date
    let times: PrayerTimes
}

// MARK: - PrayerSlot Code

extension PrayerSlot {
    static func from(code: String) -> PrayerSlot? {
        allCases.first { $0.rawValue == code }
    }
}

// MARK: - Copy

extension Theme.Copy {
    static func minutesUntil(_ name: String, minutes: Int) -> String {
        "\(minutes) min until \(name)"
    }
}

#Preview {
    let viewModel = HomeViewModel()
    Text("Streak: \(viewModel.streakCount)")
}
