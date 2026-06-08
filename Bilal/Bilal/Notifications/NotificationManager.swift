import BackgroundTasks
import Foundation
import SwiftData
import UserNotifications

// MARK: - Notification Delegate

private final class BilalNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    var onForegroundFromNotification: (() -> Void)?

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        onForegroundFromNotification?()
        completionHandler()
    }
}

// MARK: - Notification Manager

/// Two-phase local notifications: prayer-time call, then accountability escalation.
@Observable
@MainActor
final class NotificationManager {

    static let shared = NotificationManager()

    private(set) var foregroundNotificationToken: UInt = 0

    private let center = UNUserNotificationCenter.current()
    private var modelContainer: ModelContainer?
    private var isBackgroundTasksRegistered = false
    private var notificationDelegate: BilalNotificationDelegate?

    private init() {}

    // MARK: Configuration

    func configure(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer

        let delegate = BilalNotificationDelegate()
        delegate.onForegroundFromNotification = { [weak self] in
            Task { @MainActor in
                self?.signalForegroundFromNotification()
            }
        }
        notificationDelegate = delegate
        center.delegate = delegate
    }

    func signalForegroundFromNotification() {
        foregroundNotificationToken &+= 1
    }

    func registerBackgroundTasks() {
        guard !isBackgroundTasksRegistered else { return }

        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Theme.Notifications.backgroundTaskIdentifier,
            using: nil
        ) { task in
            guard let refreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }

            Task { @MainActor in
                await self.handleBackgroundRefresh(task: refreshTask)
            }
        }

        isBackgroundTasksRegistered = true
    }

    // MARK: Authorization

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func isAuthorizedForReminders() async -> Bool {
        switch await authorizationStatus() {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    // MARK: Public API

    /// Rebuilds pending notifications from goal, prayer times, and today's check-ins.
    func syncReminderState() async {
        guard await isAuthorizedForReminders() else { return }
        guard let snapshot = await buildSchedulingSnapshot() else { return }

        await center.removeAllPendingNotificationRequests()

        let requests = buildAllRequests(snapshot: snapshot)
        for request in requests {
            do {
                try await center.add(request)
            } catch {
                assertionFailure("Failed to schedule \(request.identifier): \(error)")
            }
        }

        if let lastBadge = requests.last?.content.badge as? Int {
            try? await center.setBadgeCount(lastBadge)
        } else {
            try? await center.setBadgeCount(0)
        }

        scheduleBackgroundRefresh()
    }

    /// Clears every pending and delivered notification. Call on check-in.
    func clearAllOnCheckIn() async {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
        try? await center.setBadgeCount(0)
        cancelBackgroundRefresh()
        await syncReminderState()
    }

    // MARK: Background Refresh

    private func handleBackgroundRefresh(task: BGAppRefreshTask) async {
        scheduleBackgroundRefresh()

        let work = Task {
            await PrayerTimeService.shared.refreshTodayIfNeeded()
            await syncReminderState()
        }

        task.expirationHandler = { work.cancel() }
        await work.value
        task.setTaskCompleted(success: !work.isCancelled)
    }

    func scheduleBackgroundRefresh() {
        let request = BGAppRefreshTaskRequest(
            identifier: Theme.Notifications.backgroundTaskIdentifier
        )
        request.earliestBeginDate = Date(
            timeIntervalSinceNow: Theme.Notifications.backgroundRefreshLeadSeconds
        )

        try? BGTaskScheduler.shared.submit(request)
    }

    private func cancelBackgroundRefresh() {
        BGTaskScheduler.shared.cancel(
            taskRequestWithIdentifier: Theme.Notifications.backgroundTaskIdentifier
        )
    }

    // MARK: Scheduling Snapshot

    private struct SchedulingSnapshot {
        let schedule: PrayerSchedule
        let completedToday: [String]
    }

    private func buildSchedulingSnapshot() async -> SchedulingSnapshot? {
        guard let modelContainer else { return nil }

        let context = ModelContext(modelContainer)
        let goals = (try? context.fetch(FetchDescriptor<UserGoal>())) ?? []
        guard let goal = goals.first else { return nil }

        let records = (try? context.fetch(FetchDescriptor<DayRecord>())) ?? []
        let today = Calendar.current.startOfDay(for: Date())
        let todayRecord = records.first {
            Calendar.current.startOfDay(for: $0.date) == today
        }
        let completed = todayRecord?.prayersCompleted ?? []

        let times: PrayerTimes?
        if goal.goalType == .quranDaily {
            times = nil
        } else {
            times = await PrayerTimeService.shared.prayerTimesForToday()
        }

        let schedule = PrayerSchedule(
            goalType: goal.goalType,
            prayerTimes: times,
            quranReminderTime: goal.fajrTime,
            accountabilityWindowMinutes: goal.notificationWindowMinutes
        )

        return SchedulingSnapshot(schedule: schedule, completedToday: completed)
    }

    // MARK: Request Building

    private func buildAllRequests(snapshot: SchedulingSnapshot) -> [UNNotificationRequest] {
        let schedule = snapshot.schedule
        let completed = snapshot.completedToday
        let limit = Theme.Notifications.pendingLimit

        if schedule.shouldRunEscalation(completed: completed) {
            return buildEscalationRequests(limit: limit)
        }

        let phase1 = schedule.upcomingPhase1Triggers(
            completed: completed,
            limit: limit
        ).map { buildPhase1Request(trigger: $0) }

        return phase1
    }

    private func buildPhase1Request(
        trigger: PrayerSchedule.PrayerTrigger
    ) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = Theme.Notifications.title
        content.body = Theme.Copy.notificationPrayerTime(trigger.displayName)
        content.sound = .default
        content.interruptionLevel = .timeSensitive

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: trigger.fireDate
        )
        let notificationTrigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: false
        )

        return UNNotificationRequest(
            identifier: "\(Theme.Notifications.requestIDPrefix).\(trigger.id)",
            content: content,
            trigger: notificationTrigger
        )
    }

    private func buildEscalationRequests(limit: Int) -> [UNNotificationRequest] {
        let copy = Theme.Notifications.copyRotation
        let interval = Theme.Notifications.staggerIntervalSeconds

        return (0..<limit).map { index in
            let content = UNMutableNotificationContent()
            content.title = Theme.Notifications.title
            content.body = copy[index % copy.count]
            content.sound = .default
            content.badge = NSNumber(value: index + 1)
            content.interruptionLevel = .timeSensitive

            let fireDate = Date().addingTimeInterval(interval * Double(index + 1))
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: fireDate
            )
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: false
            )

            return UNNotificationRequest(
                identifier: "\(Theme.Notifications.requestIDPrefix).esc.\(index)",
                content: content,
                trigger: trigger
            )
        }
    }
}
