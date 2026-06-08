import Foundation
import SwiftUI

// MARK: - Streak Day State

enum StreakDayState: Equatable {
    case padding
    case completed
    case missed
    case todayPending
    case todayCompleted
}

// MARK: - Streak Day Cell

struct StreakDayCell: Identifiable, Equatable {
    let id: Date
    let state: StreakDayState

    static func paddingCell(for date: Date) -> StreakDayCell {
        StreakDayCell(id: date, state: .padding)
    }
}

// MARK: - Streak Week Column

/// One vertical column in the grid (seven weekday rows).
struct StreakWeekColumn: Identifiable, Equatable {
    let id: Int
    let days: [StreakDayCell]
}

// MARK: - Streak View Model

@Observable
@MainActor
final class StreakViewModel {

    private(set) var weekColumns: [StreakWeekColumn] = []

    func rebuild(records: [DayRecord], goalStartDate: Date) {
        let calendar = Calendar.current
        let goalStart = DayRecord.normalizedDate(from: goalStartDate)
        let today = DayRecord.normalizedDate(from: Date())

        guard goalStart <= today else {
            weekColumns = []
            return
        }

        let recordByDay = Dictionary(
            records.map { (DayRecord.normalizedDate(from: $0.date), $0) },
            uniquingKeysWith: { first, _ in first }
        )

        let gridStart = startOfWeek(containing: goalStart, calendar: calendar)
        let dayCount = calendar.dateComponents([.day], from: gridStart, to: today).day ?? 0
        let totalSlots = dayCount + 1

        var allCells: [StreakDayCell] = []
        allCells.reserveCapacity(totalSlots)

        for offset in 0..<totalSlots {
            guard let date = calendar.date(byAdding: .day, value: offset, to: gridStart) else { continue }

            if date < goalStart {
                allCells.append(.paddingCell(for: date))
                continue
            }

            if date > today { continue }

            let state = dayState(
                for: date,
                today: today,
                record: recordByDay[date]
            )
            allCells.append(StreakDayCell(id: date, state: state))
        }

        weekColumns = chunkIntoWeekColumns(allCells)
    }

    // MARK: - Streak Count

    static func currentStreak(from records: [DayRecord]) -> Int {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let recordByDay = Dictionary(
            records.map { (DayRecord.normalizedDate(from: $0.date), $0) },
            uniquingKeysWith: { first, _ in first }
        )

        var cursor: Date
        if recordByDay[today]?.completed == true {
            cursor = today
        } else if let yesterday = calendar.date(byAdding: .day, value: -1, to: today) {
            cursor = DayRecord.normalizedDate(from: yesterday)
        } else {
            return 0
        }

        var streak = 0
        while let record = recordByDay[cursor], record.completed {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = DayRecord.normalizedDate(from: previous)
        }

        return streak
    }

    // MARK: - Helpers

    private func dayState(for date: Date, today: Date, record: DayRecord?) -> StreakDayState {
        if date == today {
            return record?.completed == true ? .todayCompleted : .todayPending
        }
        return record?.completed == true ? .completed : .missed
    }

    private func startOfWeek(containing date: Date, calendar: Calendar) -> Date {
        let normalized = DayRecord.normalizedDate(from: date)
        let weekday = calendar.component(.weekday, from: normalized)
        let offset = (weekday - calendar.firstWeekday + 7) % 7
        return calendar.date(byAdding: .day, value: -offset, to: normalized)
            ?? normalized
    }

    private func chunkIntoWeekColumns(_ cells: [StreakDayCell]) -> [StreakWeekColumn] {
        guard !cells.isEmpty else { return [] }

        var columns: [StreakWeekColumn] = []
        var index = 0
        var columnID = 0

        while index < cells.count {
            let end = min(index + Theme.StreakGrid.columnCount, cells.count)
            let slice = Array(cells[index..<end])
            var days = slice

            if days.count < Theme.StreakGrid.columnCount {
                let padCount = Theme.StreakGrid.columnCount - days.count
                let padStart = (days.first?.id ?? Date()).addingTimeInterval(-86_400)
                let padding = (0..<padCount).map { offset in
                    StreakDayCell.paddingCell(
                        for: Calendar.current.date(byAdding: .day, value: -padCount + offset, to: padStart) ?? padStart
                    )
                }
                days = padding + days
            }

            columns.append(StreakWeekColumn(id: columnID, days: days))
            columnID += 1
            index += Theme.StreakGrid.columnCount
        }

        return columns
    }
}
