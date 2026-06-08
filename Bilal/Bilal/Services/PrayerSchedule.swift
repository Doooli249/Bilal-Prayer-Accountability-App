import Foundation

// MARK: - Prayer Schedule

/// Resolves prayer windows, active accountability, and day completion from goal + times.
struct PrayerSchedule {
    let goalType: GoalType
    let prayerTimes: PrayerTimes?
    let quranReminderTime: Date
    let accountabilityWindowMinutes: Int
    let now: Date
    let calendar: Calendar

    init(
        goalType: GoalType,
        prayerTimes: PrayerTimes?,
        quranReminderTime: Date,
        accountabilityWindowMinutes: Int = Theme.Notifications.defaultWindowMinutes,
        now: Date = Date(),
        calendar: Calendar = .current
    ) {
        self.goalType = goalType
        self.prayerTimes = prayerTimes
        self.quranReminderTime = quranReminderTime
        self.accountabilityWindowMinutes = accountabilityWindowMinutes
        self.now = now
        self.calendar = calendar
    }

    // MARK: - Goal Rules

    var windowMinutes: Int {
        switch goalType {
        case .fajrOnly:
            return Theme.Notifications.fajrWindowMinutes
        case .allFive, .quranDaily:
            return accountabilityWindowMinutes
        }
    }

    var tracksPrayerDots: Bool {
        goalType != .quranDaily
    }

    var requiredPrayerCodes: [String] {
        switch goalType {
        case .allFive:
            return PrayerSlot.allCases.map(\.rawValue)
        case .fajrOnly:
            return [PrayerSlot.fajr.rawValue]
        case .quranDaily:
            return [PrayerSchedule.quranCode]
        }
    }

    static let quranCode = "Q"

    // MARK: - Active State

    /// Earliest unchecked obligation whose start time has passed (accountability holds until check-in).
    func activeAccountability(now: Date = Date(), completed: [String]) -> ActiveObligation? {
        switch goalType {
        case .quranDaily:
            guard !completed.contains(Self.quranCode) else { return nil }
            let start = quranReminderTime(on: now)
            guard now >= start else { return nil }
            return ActiveObligation(
                code: Self.quranCode,
                displayName: Theme.Copy.quranDisplayName,
                start: start,
                windowMinutes: windowMinutes
            )

        case .allFive, .fajrOnly:
            let slots = goalType == .fajrOnly ? [PrayerSlot.fajr] : PrayerSlot.allCases
            for slot in slots {
                guard !completed.contains(slot.rawValue) else { continue }
                guard let start = prayerStart(for: slot, on: now) else { continue }
                guard now >= start else { continue }
                return ActiveObligation(
                    code: slot.rawValue,
                    displayName: slot.displayName,
                    start: start,
                    windowMinutes: windowMinutes
                )
            }
            return nil
        }
    }

    /// Current or next ring focus for the home screen.
    func ringFocus(completed: [String]) -> RingFocus? {
        if let active = activeAccountability(now: now, completed: completed) {
            return RingFocus(
                displayName: active.displayName,
                code: active.code,
                isCheckedIn: false,
                windowEnd: active.windowEnd
            )
        }

        if let upcoming = nextUpcoming(completed: completed) {
            return RingFocus(
                displayName: upcoming.displayName,
                code: upcoming.code,
                isCheckedIn: false,
                windowEnd: upcoming.start
            )
        }

        if isDayComplete(completed: completed) {
            return nil
        }

        return nil
    }

    func isDayComplete(completed: [String]) -> Bool {
        Set(requiredPrayerCodes).isSubset(of: Set(completed))
    }

    /// Next unchecked prayer with a start time after `moment` (today only).
    func nextUncompletedPrayer(after moment: Date, completed: [String]) -> ActiveObligation? {
        let today = calendar.startOfDay(for: moment)

        switch goalType {
        case .quranDaily:
            guard !completed.contains(Self.quranCode) else { return nil }
            let start = quranReminderTime(on: today)
            guard moment < start else { return nil }
            return ActiveObligation(
                code: Self.quranCode,
                displayName: Theme.Copy.quranDisplayName,
                start: start,
                windowMinutes: windowMinutes
            )

        case .allFive, .fajrOnly:
            let slots = goalType == .fajrOnly ? [PrayerSlot.fajr] : PrayerSlot.allCases
            for slot in slots {
                guard !completed.contains(slot.rawValue) else { continue }
                guard let start = prayerStart(for: slot, on: today), moment < start else { continue }
                return ActiveObligation(
                    code: slot.rawValue,
                    displayName: slot.displayName,
                    start: start,
                    windowMinutes: windowMinutes
                )
            }
            return nil
        }
    }

    func shouldRunEscalation(completed: [String]) -> Bool {
        guard let active = activeAccountability(now: now, completed: completed) else { return false }
        return now >= active.windowEnd
    }

    /// Unchecked obligation whose check-in window is currently open.
    func openCheckInWindow(completed: [String]) -> ActiveObligation? {
        switch goalType {
        case .quranDaily:
            guard !completed.contains(Self.quranCode) else { return nil }
            let start = quranReminderTime(on: now)
            let obligation = ActiveObligation(
                code: Self.quranCode,
                displayName: Theme.Copy.quranDisplayName,
                start: start,
                windowMinutes: windowMinutes
            )
            guard now >= obligation.start, now < obligation.windowEnd else { return nil }
            return obligation

        case .allFive, .fajrOnly:
            let slots = goalType == .fajrOnly ? [PrayerSlot.fajr] : PrayerSlot.allCases
            var latestOpen: ActiveObligation?

            for slot in slots {
                guard !completed.contains(slot.rawValue) else { continue }
                guard let start = prayerStart(for: slot, on: now) else { continue }

                let obligation = ActiveObligation(
                    code: slot.rawValue,
                    displayName: slot.displayName,
                    start: start,
                    windowMinutes: windowMinutes
                )

                guard now >= obligation.start, now < obligation.windowEnd else { continue }

                if let latestOpen, obligation.start <= latestOpen.start { continue }
                latestOpen = obligation
            }

            return latestOpen
        }
    }

    func minutesRemaining(until end: Date) -> Int {
        max(0, Int(end.timeIntervalSince(now) / 60))
    }

    // MARK: - Notification Triggers

    struct PrayerTrigger: Identifiable {
        let id: String
        let fireDate: Date
        let displayName: String
        let code: String
        let phase: NotificationPhase
    }

    enum NotificationPhase {
        case prayerTime
        case escalation
    }

    func upcomingPhase1Triggers(
        completed: [String],
        limit: Int
    ) -> [PrayerTrigger] {
        var triggers: [PrayerTrigger] = []
        let today = calendar.startOfDay(for: now)

        switch goalType {
        case .quranDaily:
            guard !completed.contains(Self.quranCode) else { return [] }
            let start = quranReminderTime(on: today)
            if start > now {
                triggers.append(
                    PrayerTrigger(
                        id: "phase1.quran.\(dayKey(today))",
                        fireDate: start,
                        displayName: Theme.Copy.quranDisplayName,
                        code: Self.quranCode,
                        phase: .prayerTime
                    )
                )
            }

        case .allFive, .fajrOnly:
            let slots = goalType == .fajrOnly ? [PrayerSlot.fajr] : PrayerSlot.allCases
            for slot in slots {
                guard !completed.contains(slot.rawValue) else { continue }
                guard let start = prayerStart(for: slot, on: today), start > now else { continue }
                triggers.append(
                    PrayerTrigger(
                        id: "phase1.\(slot.rawValue).\(dayKey(today))",
                        fireDate: start,
                        displayName: slot.displayName,
                        code: slot.rawValue,
                        phase: .prayerTime
                    )
                )
            }
        }

        return Array(triggers.sorted { $0.fireDate < $1.fireDate }.prefix(limit))
    }

    // MARK: - Private

    private func nextUpcoming(completed: [String]) -> ActiveObligation? {
        let today = calendar.startOfDay(for: now)

        switch goalType {
        case .quranDaily:
            guard !completed.contains(Self.quranCode) else { return nil }
            let start = quranReminderTime(on: today)
            guard now < start else { return nil }
            return ActiveObligation(
                code: Self.quranCode,
                displayName: Theme.Copy.quranDisplayName,
                start: start,
                windowMinutes: windowMinutes
            )

        case .allFive, .fajrOnly:
            let slots = goalType == .fajrOnly ? [PrayerSlot.fajr] : PrayerSlot.allCases
            for slot in slots {
                guard !completed.contains(slot.rawValue) else { continue }
                guard let start = prayerStart(for: slot, on: today), now < start else { continue }
                return ActiveObligation(
                    code: slot.rawValue,
                    displayName: slot.displayName,
                    start: start,
                    windowMinutes: windowMinutes
                )
            }
            return nil
        }
    }

    private func prayerStart(for slot: PrayerSlot, on day: Date) -> Date? {
        guard let prayerTimes else { return nil }
        let timeString: String
        switch slot {
        case .fajr: timeString = prayerTimes.fajr
        case .dhuhr: timeString = prayerTimes.dhuhr
        case .asr: timeString = prayerTimes.asr
        case .maghrib: timeString = prayerTimes.maghrib
        case .isha: timeString = prayerTimes.isha
        }
        return PrayerTimeParser.date(from: timeString, on: day, calendar: calendar)
    }

    private func quranReminderTime(on day: Date) -> Date {
        let dayStart = calendar.startOfDay(for: day)
        let components = calendar.dateComponents([.hour, .minute], from: quranReminderTime)
        return calendar.date(
            bySettingHour: components.hour ?? 5,
            minute: components.minute ?? 30,
            second: 0,
            of: dayStart
        ) ?? quranReminderTime
    }

    private func dayKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
}

// MARK: - Active Obligation

struct ActiveObligation {
    let code: String
    let displayName: String
    let start: Date
    let windowMinutes: Int

    var windowEnd: Date {
        start.addingTimeInterval(TimeInterval(windowMinutes * 60))
    }
}

// MARK: - Ring Focus

struct RingFocus {
    let displayName: String
    let code: String
    let isCheckedIn: Bool
    let windowEnd: Date
}

// MARK: - Prayer Time Parser

enum PrayerTimeParser {
    static func date(from timeString: String, on day: Date, calendar: Calendar = .current) -> Date? {
        let trimmed = timeString
            .split(separator: " ")
            .first
            .map(String.init) ?? timeString

        let parts = trimmed.split(separator: ":")
        guard parts.count >= 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1]) else {
            return nil
        }

        let dayStart = calendar.startOfDay(for: day)
        return calendar.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: dayStart
        )
    }
}
