import SwiftUI

// MARK: - StreakGridView

/// GitHub-style streak history — 90 days in a fixed square grid.
struct StreakGridView: View {
    let weekColumns: [StreakWeekColumn]
    var revealedColumnIDs: Set<Int>?
    var showsEmptyRecordLabel: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var containerWidth: CGFloat = 0

    private enum Metrics {
        static let cellSize: CGFloat = 11
        static let cellGap: CGFloat = 3
        static let cornerRadius: CGFloat = 2
        static let columnStride: CGFloat = 14
        static let dayCount = 90
    }

    var body: some View {
        VStack(spacing: 0) {
            if showsEmptyRecordLabel {
                VStack(spacing: Theme.Spacing.streakEmptyHeaderGap) {
                    Text(Theme.Copy.homeRecordEmptyPrimary)
                        .bilalStreakEmptySerifText()
                    Text(Theme.Copy.homeRecordEmptySecondary)
                        .bilalStreakEmptySerifSecondaryText()
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, Theme.Spacing.streakEmptyHeaderBottom)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                gridContent
                    .frame(height: gridHeight(for: containerWidth))
            }

            if showsEmptyRecordLabel {
                Text(Theme.Copy.homeRecordEmptyFooter)
                    .bilalStreakEmptyFooterText()
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, Theme.Spacing.streakEmptyFooterTop)
            }
        }
        .background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: StreakGridWidthKey.self, value: geometry.size.width)
            }
        )
        .onPreferenceChange(StreakGridWidthKey.self) { containerWidth = $0 }
        .accessibilityLabel(Theme.Copy.streakGridLabel)
    }

    @ViewBuilder
    private var gridContent: some View {
        let contentWidth = max(0, containerWidth - Theme.Spacing.screenPaddingHorizontal * 2)
        let columnCount = self.columnCount(for: contentWidth)
        let columns = Array(
            repeating: GridItem(.fixed(Metrics.cellSize), spacing: Metrics.cellGap),
            count: columnCount
        )
        let days = buildGridDays()
        let naturalWidth = naturalGridWidth(columnCount: columnCount)

        LazyVGrid(columns: columns, alignment: .leading, spacing: Metrics.cellGap) {
            ForEach(days) { day in
                StreakDayCellView(state: day.displayState)
                    .opacity(isColumnRevealed(day.index % columnCount) ? 1 : 0)
                    .animation(
                        reduceMotion ? nil : .easeOut(duration: Theme.Animation.homeGridColumnFade),
                        value: isColumnRevealed(day.index % columnCount)
                    )
            }
        }
        .frame(width: max(contentWidth, naturalWidth), alignment: .leading)
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
    }

    // MARK: - Grid layout

    private func naturalGridWidth(columnCount: Int) -> CGFloat {
        CGFloat(columnCount) * Metrics.cellSize + CGFloat(max(columnCount - 1, 0)) * Metrics.cellGap
    }

    private func columnCount(for contentWidth: CGFloat) -> Int {
        guard contentWidth > 0 else { return 25 }
        return max(1, Int(floor(contentWidth / Metrics.columnStride)))
    }

    private func rowCount(for columnCount: Int) -> Int {
        Int(ceil(Double(Metrics.dayCount) / Double(columnCount)))
    }

    private func gridHeight(for width: CGFloat) -> CGFloat {
        let contentWidth = max(0, width - Theme.Spacing.screenPaddingHorizontal * 2)
        let columns = columnCount(for: contentWidth)
        let rows = rowCount(for: columns)
        return CGFloat(rows) * Metrics.cellSize + CGFloat(max(rows - 1, 0)) * Metrics.cellGap
    }

    // MARK: - Day data

    private func buildGridDays() -> [StreakGridDay] {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let gridStart = calendar.date(byAdding: .day, value: -(Metrics.dayCount - 1), to: today) ?? today

        var stateByDate: [Date: StreakDayState] = [:]
        for column in weekColumns {
            for cell in column.days where cell.state != .padding {
                stateByDate[cell.id] = cell.state
            }
        }

        return (0..<Metrics.dayCount).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: gridStart) ?? today
            let normalized = DayRecord.normalizedDate(from: date)
            return StreakGridDay(
                index: offset,
                date: normalized,
                displayState: displayState(for: normalized, today: today, vmState: stateByDate[normalized])
            )
        }
    }

    private func displayState(for date: Date, today: Date, vmState: StreakDayState?) -> StreakGridDisplayState {
        if date == today {
            switch vmState {
            case .todayCompleted, .completed:
                return .completed
            default:
                return .today
            }
        }

        guard let vmState else { return .empty }

        switch vmState {
        case .completed, .todayCompleted:
            return .completed
        case .missed:
            return .missed
        case .padding, .todayPending:
            return .empty
        }
    }

    private func isColumnRevealed(_ columnID: Int) -> Bool {
        guard let revealedColumnIDs else { return true }
        return revealedColumnIDs.contains(columnID)
    }
}

// MARK: - Width preference

private struct StreakGridWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Streak Grid Day

private struct StreakGridDay: Identifiable {
    let index: Int
    let date: Date
    let displayState: StreakGridDisplayState

    var id: Int { index }
}

private enum StreakGridDisplayState {
    case empty
    case completed
    case missed
    case today
}

// MARK: - Streak Day Cell View

private struct StreakDayCellView: View {
    let state: StreakGridDisplayState

    private enum Metrics {
        static let cellSize: CGFloat = 11
        static let cornerRadius: CGFloat = 2
        static let todayBorderWidth: CGFloat = 1
    }

    var body: some View {
        RoundedRectangle(cornerRadius: Metrics.cornerRadius, style: .continuous)
            .fill(fillColor)
            .overlay(borderOverlay)
            .frame(width: Metrics.cellSize, height: Metrics.cellSize)
            .fixedSize()
    }

    private var fillColor: Color {
        switch state {
        case .empty:
            Theme.Colors.streakGridEmpty
        case .completed:
            Theme.Colors.completed
        case .missed:
            Theme.Colors.missed
        case .today:
            Color.clear
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        if case .today = state {
            RoundedRectangle(cornerRadius: Theme.Radius.streakCell, style: .continuous)
                .strokeBorder(Theme.Colors.textPrimary, lineWidth: Metrics.todayBorderWidth)
        }
    }
}

// MARK: - Preview

#Preview("Streak Grid") {
    StreakGridView(
        weekColumns: [],
        showsEmptyRecordLabel: true
    )
    .bilalScreenBackground()
}
