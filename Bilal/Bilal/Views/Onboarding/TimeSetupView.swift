import SwiftUI

// MARK: - TimeSetupView

struct TimeSetupView: View {
    let goalType: GoalType

    @State private var hour = 5
    @State private var minute = 30
    @State private var period = Theme.Copy.timeSetupAM

    var onSetTime: (Int, Int, String) -> Void
    var onContinue: () -> Void
    var onBack: () -> Void

    private var isQuranGoal: Bool {
        goalType == .quranDaily
    }

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                OnboardingFormHeader(
                    title: Theme.Copy.onboardingNavTiming,
                    step: .timeSetup,
                    onBack: onBack
                )

                VStack(alignment: .leading, spacing: Theme.Spacing.timePickerSectionGap) {
                    Text(isQuranGoal ? Theme.Copy.timeSetupQuranTitle : Theme.Copy.timeSetupFajrTitle)
                        .bilalTitleText()
                        .accessibilityAddTraits(.isHeader)

                    timePickerCard
                        .padding(.top, Theme.Spacing.timePickerTitleToCard)

                    if !isQuranGoal {
                        Text(Theme.Copy.timeSetupFajrCaption)
                            .bilalBodySecondaryText()
                            .padding(.top, Theme.Spacing.timePickerCaptionTop)
                    }
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)

                Spacer()

                Button(action: submit) {
                    Text(Theme.Copy.timeSetupSet)
                        .bilalPrimaryCTAStyle()
                }
                .buttonStyle(.bilalPrimaryCTA)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.bottom, Theme.Spacing.onboardingCTABottom)
            }
        }
        .onAppear {
            guard !isQuranGoal else { return }
            PrayerTimeService.shared.requestLocationPermission()
        }
    }

    private var timePickerCard: some View {
        VStack(spacing: Theme.Spacing.timePickerCardGap) {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.timePickerHighlight)
                    .fill(Theme.Colors.surfaceHighlight)
                    .frame(height: Theme.Spacing.timePickerRowHeight)
                    .padding(.horizontal, -Theme.Spacing.timePickerHighlightInset)

                HStack(spacing: 0) {
                    TimeWheelColumn(
                        selection: $hour,
                        values: Array(1...12),
                        format: { "\($0)" },
                        accessibilityLabel: Theme.Copy.timeSetupHourLabel
                    )

                    Text(":")
                        .bilalTimePickerColonText()
                        .frame(width: Theme.Typography.timePickerColonSize)
                        .accessibilityHidden(true)

                    TimeWheelColumn(
                        selection: $minute,
                        values: Array(0...59),
                        format: { String(format: "%02d", $0) },
                        accessibilityLabel: Theme.Copy.timeSetupMinuteLabel
                    )
                }
            }

            periodToggle
        }
        .padding(Theme.Spacing.timePickerCardPadding)
        .background(Theme.Colors.surfaceInput)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.Colors.borderElevated, lineWidth: 0.5)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(isQuranGoal ? Theme.Copy.timeSetupQuranTitle : Theme.Copy.timeSetupFajrTitle)
        .accessibilityValue(Theme.Copy.timeSetupAccessibilityValue(hour: hour, minute: minute, period: period))
    }

    private var periodToggle: some View {
        HStack(spacing: Theme.Spacing.periodToggleGap) {
            periodButton(Theme.Copy.timeSetupAM)
            periodButton(Theme.Copy.timeSetupPM)
        }
        .accessibilityElement(children: .contain)
    }

    private func periodButton(_ value: String) -> some View {
        Button(action: { period = value }) {
            Text(value)
                .bilalCaptionText()
                .fontWeight(period == value ? Theme.Typography.semiboldWeight : Theme.Typography.captionWeight)
                .foregroundStyle(period == value ? Theme.Colors.textPrimary : Theme.Colors.textInactive)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(value)
        .accessibilityAddTraits(period == value ? .isSelected : [])
    }

    private func submit() {
        onSetTime(hour, minute, period)
        onContinue()
    }
}

// MARK: - TimeWheelColumn

private struct TimeWheelColumn: View {
    @Binding var selection: Int
    let values: [Int]
    let format: (Int) -> String
    let accessibilityLabel: String

    @State private var scrollPosition: Int?

    var body: some View {
        ScrollView(.vertical) {
            LazyVStack(spacing: 0) {
                ForEach(values, id: \.self) { value in
                    wheelRow(for: value)
                }
            }
            .scrollTargetLayout()
        }
        .frame(height: Theme.Spacing.timePickerRowHeight * CGFloat(Theme.Spacing.timePickerVisibleRows))
        .frame(maxWidth: .infinity)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $scrollPosition, anchor: .center)
        .scrollIndicators(.hidden)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(format(selection))
        .accessibilityAdjustableAction { direction in
            guard let index = values.firstIndex(of: selection) else { return }
            switch direction {
            case .increment:
                let next = min(index + 1, values.count - 1)
                selection = values[next]
                scrollPosition = selection
            case .decrement:
                let prev = max(index - 1, 0)
                selection = values[prev]
                scrollPosition = selection
            @unknown default:
                break
            }
        }
        .onAppear {
            scrollPosition = selection
        }
        .onChange(of: scrollPosition) { _, newValue in
            guard let newValue else { return }
            selection = newValue
        }
        .onChange(of: selection) { _, newValue in
            if scrollPosition != newValue {
                scrollPosition = newValue
            }
        }
    }

    private func wheelRow(for value: Int) -> some View {
        let distance = rowDistance(for: value)
        let style = rowStyle(for: distance)

        return Text(format(value))
            .bilalTimePickerWheelText(
                size: style.fontSize,
                weight: style.fontWeight,
                color: style.color,
                opacity: style.opacity
            )
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Spacing.timePickerRowHeight)
            .id(value)
    }

    private func rowDistance(for value: Int) -> Int {
        guard let scrollPosition,
              let selectedIndex = values.firstIndex(of: scrollPosition),
              let valueIndex = values.firstIndex(of: value) else {
            return Int.max
        }
        return abs(selectedIndex - valueIndex)
    }

    private func rowStyle(for distance: Int) -> (fontSize: CGFloat, fontWeight: Font.Weight, color: Color, opacity: Double) {
        switch distance {
        case 0:
            return (
                Theme.Typography.timePickerCenterSize,
                Theme.Typography.semiboldWeight,
                Theme.Colors.textPrimary,
                1
            )
        case 1:
            return (
                Theme.Typography.timePickerNearSize,
                Theme.Typography.bodyWeight,
                Theme.Colors.textWheelNear,
                1
            )
        case 2:
            return (
                Theme.Typography.timePickerFarSize,
                Theme.Typography.bodyWeight,
                Theme.Colors.textWheelFar,
                1
            )
        default:
            return (
                Theme.Typography.timePickerFarSize,
                Theme.Typography.bodyWeight,
                Theme.Colors.textWheelFar,
                0
            )
        }
    }
}

// MARK: - Preview

#Preview("Time Setup — Fajr") {
    TimeSetupView(
        goalType: .fajrOnly,
        onSetTime: { _, _, _ in },
        onContinue: {},
        onBack: {}
    )
}

#Preview("Time Setup — Quran") {
    TimeSetupView(
        goalType: .quranDaily,
        onSetTime: { _, _, _ in },
        onContinue: {},
        onBack: {}
    )
}
