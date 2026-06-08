import Foundation
import SwiftData
import SwiftUI

// MARK: - DayRecord

@Model
final class DayRecord {
    var date: Date
    var completed: Bool
    var completedAt: Date?
    var prayersCompleted: [String]

    init(
        date: Date,
        completed: Bool = false,
        completedAt: Date? = nil,
        prayersCompleted: [String] = []
    ) {
        self.date = DayRecord.normalizedDate(from: date)
        self.completed = completed
        self.completedAt = completedAt
        self.prayersCompleted = prayersCompleted
    }

    static func normalizedDate(from date: Date) -> Date {
        Calendar.current.startOfDay(for: date)
    }

    func addPrayerCompleted(_ code: String) {
        guard !prayersCompleted.contains(code) else { return }
        prayersCompleted.append(code)
    }

    func markCompleted(at moment: Date = .now) {
        completed = true
        completedAt = moment
    }
}

// MARK: - Preview Support

extension DayRecord {
    static var previewCompleted: DayRecord {
        let record = DayRecord(date: .now, completed: true, prayersCompleted: ["F", "D", "A", "M", "I"])
        record.completedAt = .now
        return record
    }

    static var previewMissed: DayRecord {
        DayRecord(
            date: Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now,
            completed: false
        )
    }
}

#Preview("DayRecord Model") {
    let schema = Schema([DayRecord.self])
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])
    container.mainContext.insert(DayRecord.previewCompleted)
    container.mainContext.insert(DayRecord.previewMissed)

    return List {
        Text("Today: \(DayRecord.previewCompleted.completed ? "done" : "missed")")
        Text("Yesterday: \(DayRecord.previewMissed.completed ? "done" : "missed")")
    }
    .scrollContentBackground(.hidden)
    .bilalScreenBackground()
    .modelContainer(container)
}
