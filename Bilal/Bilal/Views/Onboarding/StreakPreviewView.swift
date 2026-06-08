import SwiftUI

// MARK: - StreakPreviewView

struct StreakPreviewView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var revealedCells: Set<GridCell> = []
    @State private var todayPulseScale: CGFloat = 1.0
    @State private var copyVisible = false
    @State private var showCTA = false
    @State private var ctaArrived = false
    @State private var isSequenceComplete = false

    var onContinue: () -> Void
    var onBack: () -> Void

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .streakPreview)

            // Layer 3 — all existing screen content unchanged
            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.onboardingNavYourRecord,
                    step: .streakPreview,
                    onBack: onBack
                )

                VStack(alignment: .leading, spacing: 22) {
                    PreviewGrid(
                        revealedCells: revealedCells,
                        todayPulseScale: todayPulseScale,
                        reduceMotion: reduceMotion
                    )

                    VStack(alignment: .leading, spacing: Theme.Spacing.homeGoalToDate) {
                        Text(Theme.Copy.streakPreviewTitle)
                            .bilalTitleText()
                            .opacity(copyVisible ? 1 : 0)
                            .animation(
                                reduceMotion ? nil : .easeOut(duration: Theme.Animation.streakCopyFadeDuration),
                                value: copyVisible
                            )

                        Text(Theme.Copy.streakPreviewBody)
                            .bilalBodySecondaryText()
                            .opacity(copyVisible ? 1 : 0)
                            .animation(
                                reduceMotion ? nil : .easeOut(duration: Theme.Animation.streakCopyFadeDuration),
                                value: copyVisible
                            )

                        Text(Theme.Copy.streakPreviewFooter)
                            .bilalSerifBodyText()
                            .foregroundStyle(Theme.Colors.textDisabled)
                            .opacity(copyVisible ? 1 : 0)
                            .animation(
                                reduceMotion ? nil : .easeOut(duration: Theme.Animation.streakCopyFadeDuration),
                                value: copyVisible
                            )
                    }
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)

                Spacer()

                if showCTA {
                    Button(action: onContinue) {
                        Text(Theme.Copy.streakPreviewCTA)
                            .bilalPrimaryCTAStyle(isEnabled: isSequenceComplete)
                    }
                    .buttonStyle(.bilalPrimaryCTA)
                    .disabled(!isSequenceComplete)
                    .opacity(ctaArrived ? 1 : 0)
                    .offset(y: ctaArrived ? 0 : Theme.Animation.streakCTAOffset)
                    .animation(reduceMotion ? nil : Theme.Animation.streakSpring, value: ctaArrived)
                    .onAppear(perform: animateCTAArrival)
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.onboardingCTABottom)
                }
            }
        }
        .onAppear(perform: runEntranceAnimations)
    }

    private func runEntranceAnimations() {
        let columnCount = StreakPreviewGridMetrics.columnCount(
            for: StreakPreviewGridMetrics.defaultContentWidth
        )

        if reduceMotion {
            revealedCells = Set(allGridCellIndices(columnCount: columnCount))
            copyVisible = true
            showCTA = true
            ctaArrived = true
            isSequenceComplete = true
            return
        }

        for col in 0..<columnCount {
            let rowCount = StreakPreviewGridMetrics.rowCount(for: columnCount)
            for row in 0..<rowCount {
                let index = row * columnCount + col
                guard index < StreakPreviewGridMetrics.cellCount else { continue }

                let delay = revealDelay(col: col, row: row)

                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(.easeOut(duration: Theme.Animation.streakCellAppearDuration)) {
                        _ = revealedCells.insert(GridCell(index: index))
                    }
                }
            }
        }

        var lastCellDelay: Double = 0
        for col in 0..<columnCount {
            let rowCount = StreakPreviewGridMetrics.rowCount(for: columnCount)
            for row in 0..<rowCount {
                let index = row * columnCount + col
                guard index < StreakPreviewGridMetrics.cellCount else { continue }
                lastCellDelay = max(lastCellDelay, revealDelay(col: col, row: row))
            }
        }
        let gridCompleteTime = lastCellDelay + Theme.Animation.streakCellAppearDuration

        DispatchQueue.main.asyncAfter(deadline: .now() + gridCompleteTime) {
            animateTodayPulse()
        }

        let pulseCompleteTime = gridCompleteTime + Theme.Animation.streakTodayPulseDuration

        DispatchQueue.main.asyncAfter(deadline: .now() + pulseCompleteTime) {
            withAnimation(.easeOut(duration: Theme.Animation.streakCopyFadeDuration)) {
                copyVisible = true
            }
        }

        let copyCompleteTime = pulseCompleteTime + Theme.Animation.streakCopyFadeDuration

        DispatchQueue.main.asyncAfter(deadline: .now() + copyCompleteTime) {
            showCTA = true
            isSequenceComplete = true
        }
    }

    private func revealDelay(col: Int, row: Int) -> Double {
        Double(col) * Theme.Animation.streakColumnStagger
            + Double(row) * Theme.Animation.streakCellStagger
    }

    private func allGridCellIndices(columnCount: Int) -> [GridCell] {
        (0..<StreakPreviewGridMetrics.cellCount).map { GridCell(index: $0) }
    }

    private func animateTodayPulse() {
        guard !reduceMotion else { return }

        let half = Theme.Animation.streakTodayPulseDuration / 2
        withAnimation(.easeOut(duration: half)) {
            todayPulseScale = Theme.Animation.streakTodayPulseScale
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + half) {
            withAnimation(.easeOut(duration: half)) {
                todayPulseScale = 1.0
            }
        }
    }

    private func animateCTAArrival() {
        guard !ctaArrived else { return }

        if reduceMotion {
            ctaArrived = true
            return
        }

        withAnimation(Theme.Animation.streakSpring) {
            ctaArrived = true
        }
    }
}

// MARK: - Grid metrics

private enum StreakPreviewGridMetrics {
    static let cellCount = 91
    static let todayIndex = 90
    static let cellSize: CGFloat = 11
    static let cellGap: CGFloat = 3
    static let columnStride: CGFloat = 14
    static let cornerRadius: CGFloat = 2
    static let defaultContentWidth: CGFloat = 342

    static func columnCount(for contentWidth: CGFloat) -> Int {
        max(1, Int(floor(contentWidth / columnStride)))
    }

    static func rowCount(for columnCount: Int) -> Int {
        Int(ceil(Double(cellCount) / Double(columnCount)))
    }

    static func gridHeight(for contentWidth: CGFloat) -> CGFloat {
        let columns = columnCount(for: contentWidth)
        let rows = rowCount(for: columns)
        return CGFloat(rows) * cellSize + CGFloat(max(rows - 1, 0)) * cellGap
    }
}

// MARK: - GridCell

private struct GridCell: Hashable {
    let index: Int
}

// MARK: - PreviewGrid

private struct PreviewGrid: View {
    let revealedCells: Set<GridCell>
    let todayPulseScale: CGFloat
    let reduceMotion: Bool

    @State private var containerWidth: CGFloat = 0

    var body: some View {
        let contentWidth = max(containerWidth, StreakPreviewGridMetrics.defaultContentWidth)
        let columnCount = StreakPreviewGridMetrics.columnCount(for: contentWidth)
        let columns = Array(
            repeating: GridItem(.fixed(StreakPreviewGridMetrics.cellSize), spacing: StreakPreviewGridMetrics.cellGap),
            count: columnCount
        )

        LazyVGrid(columns: columns, alignment: .leading, spacing: StreakPreviewGridMetrics.cellGap) {
            ForEach(0..<StreakPreviewGridMetrics.cellCount, id: \.self) { index in
                PreviewGridCell(
                    isToday: index == StreakPreviewGridMetrics.todayIndex,
                    isRevealed: revealedCells.contains(GridCell(index: index)),
                    todayPulseScale: todayPulseScale,
                    reduceMotion: reduceMotion
                )
            }
        }
        .frame(height: StreakPreviewGridMetrics.gridHeight(for: contentWidth))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Theme.Spacing.goalSectionTop)
        .background(
            GeometryReader { geometry in
                Color.clear
                    .preference(key: PreviewGridWidthKey.self, value: geometry.size.width)
            }
        )
        .onPreferenceChange(PreviewGridWidthKey.self) { containerWidth = $0 }
        .accessibilityLabel(Theme.Copy.streakGridLabel)
    }
}

private struct PreviewGridWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - PreviewGridCell

private struct PreviewGridCell: View {
    let isToday: Bool
    let isRevealed: Bool
    let todayPulseScale: CGFloat
    let reduceMotion: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.streakCell)
            .fill(isToday ? Color.clear : Theme.Colors.completed)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.streakCell)
                    .stroke(
                        isToday ? Theme.Colors.textPrimary : Color.clear,
                        lineWidth: Theme.Border.todayRingWidth
                    )
            )
            .frame(
                width: StreakPreviewGridMetrics.cellSize,
                height: StreakPreviewGridMetrics.cellSize
            )
            .scaleEffect(cellScale)
            .opacity(isRevealed ? 1 : 0)
            .animation(
                reduceMotion ? nil : .easeOut(duration: Theme.Animation.streakCellAppearDuration),
                value: isRevealed
            )
            .animation(
                reduceMotion ? nil : .easeOut(duration: Theme.Animation.streakTodayPulseDuration / 2),
                value: todayPulseScale
            )
    }

    private var cellScale: CGFloat {
        guard isRevealed else { return 0 }
        return isToday ? todayPulseScale : 1
    }
}

// MARK: - Preview

#Preview("Streak Preview") {
    StreakPreviewView(onContinue: {}, onBack: {})
}
