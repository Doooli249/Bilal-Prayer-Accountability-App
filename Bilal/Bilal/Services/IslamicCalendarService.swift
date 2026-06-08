import Foundation

// MARK: - IslamicCalendarService

struct IslamicCalendarService {
    static var isFriday: Bool {
        Calendar.current.component(.weekday, from: Date()) == 6
    }

    static var isFirstOfRamadan: Bool {
        let islamicCalendar = Calendar(identifier: .islamicUmmAlQura)
        let components = islamicCalendar.dateComponents([.month, .day], from: Date())
        return components.month == 9 && components.day == 1
    }

    static var isLaylatAlQadr: Bool {
        let islamicCalendar = Calendar(identifier: .islamicUmmAlQura)
        let components = islamicCalendar.dateComponents([.month, .day], from: Date())
        return components.month == 9 && components.day == 27
    }

    static var checkInMessage: String? {
        if isLaylatAlQadr { return "The night of a thousand months.\nPray like it." }
        if isFirstOfRamadan { return "Ramadan begins.\nEvery prayer counts." }
        if isFriday { return "Jumu'ah." }
        return nil
    }
}

// MARK: - Message Tracking

extension IslamicCalendarService {
    enum MessageKind: String {
        case laylatAlQadr = "laylat_al_qadr"
        case firstOfRamadan = "ramadan_first"
        case friday = "friday"

        static func current() -> MessageKind? {
            if IslamicCalendarService.isLaylatAlQadr { return .laylatAlQadr }
            if IslamicCalendarService.isFirstOfRamadan { return .firstOfRamadan }
            if IslamicCalendarService.isFriday { return .friday }
            return nil
        }
    }

    static func hasShownMessageToday(_ kind: MessageKind) -> Bool {
        UserDefaults.standard.string(forKey: storageKey(for: kind)) == todayDateString
    }

    static func markMessageShownToday(_ kind: MessageKind) {
        UserDefaults.standard.set(todayDateString, forKey: storageKey(for: kind))
    }

    static func pendingCheckInMessage() -> (kind: MessageKind, message: String)? {
        guard let kind = MessageKind.current(),
              let message = checkInMessage,
              !hasShownMessageToday(kind) else { return nil }
        return (kind, message)
    }

    private static func storageKey(for kind: MessageKind) -> String {
        "islamic_check_in_message_shown_\(kind.rawValue)"
    }

    private static var todayDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
