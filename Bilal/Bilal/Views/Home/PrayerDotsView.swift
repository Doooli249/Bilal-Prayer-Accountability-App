import SwiftUI

struct PrayerDotsView: View {
    let prayersCompleted: [String]
    let activePrayer: PrayerSlot?
    var revealedDotCount: Int?
    var pulsingPrayer: PrayerSlot?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Theme.Spacing.prayerPillRowGap) {
            ForEach(Array(PrayerSlot.allCases.enumerated()), id: \.element) { index, prayer in
                PrayerPill(
                    label: prayer.rawValue,
                    prayer: prayer,
                    isCompleted: prayersCompleted.contains(prayer.rawValue),
                    isActive: activePrayer == prayer,
                    isMissed: isPrayerMissed(prayer),
                    isRevealed: isDotRevealed(at: index),
                    shouldPulse: pulsingPrayer == prayer
                )
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func isDotRevealed(at index: Int) -> Bool {
        guard let revealedDotCount else { return true }
        return index < revealedDotCount
    }

    private func isPrayerMissed(_ prayer: PrayerSlot) -> Bool {
        guard !prayersCompleted.contains(prayer.rawValue),
              activePrayer != prayer,
              let active = activePrayer,
              let activeIndex = PrayerSlot.allCases.firstIndex(of: active),
              let prayerIndex = PrayerSlot.allCases.firstIndex(of: prayer) else {
            return false
        }
        return prayerIndex < activeIndex
    }
}

private enum PrayerPillVisualState {
    case completed
    case missed
    case active
    case upcoming
}

private enum PrayerPillLayout {
    static let width: CGFloat = 52
    static let height: CGFloat = 36
    static let cornerRadius: CGFloat = 18
    static let dotSize: CGFloat = 8
    static let dotBorderWidth: CGFloat = 1
    static let borderWidth: CGFloat = 0.5
    static let background = Theme.Colors.prayerPillBackground
    static let border = Theme.Colors.prayerPillBorder
    static let activeBackground = Theme.Colors.prayerPillActiveBackground
    static let activeBorder = Theme.Colors.prayerPillActiveBorder
    static let inactiveDotFill = Theme.Colors.borderInput
}

private struct PrayerPill: View {
    let label: String
    let prayer: PrayerSlot
    let isCompleted: Bool
    let isActive: Bool
    let isMissed: Bool
    let isRevealed: Bool
    let shouldPulse: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var activePulseScale: CGFloat = 1.0
    @State private var checkInPulseScale: CGFloat = 1.0
    @State private var showsCheckInFill: Bool = false

    private var visualState: PrayerPillVisualState {
        if isActive, !isCompleted, !showsCheckInFill { return .active }
        if isCompleted || showsCheckInFill { return .completed }
        if isMissed { return .missed }
        return .upcoming
    }

    private var pillBackground: Color {
        isActive ? PrayerPillLayout.activeBackground : PrayerPillLayout.background
    }

    private var pillBorder: Color {
        isActive ? PrayerPillLayout.activeBorder : PrayerPillLayout.border
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .bilalPrayerPillLabelText()

            statusDot
        }
        .frame(width: PrayerPillLayout.width, height: PrayerPillLayout.height)
        .background(
            RoundedRectangle(cornerRadius: PrayerPillLayout.cornerRadius, style: .continuous)
                .fill(pillBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: PrayerPillLayout.cornerRadius, style: .continuous)
                .stroke(pillBorder, lineWidth: PrayerPillLayout.borderWidth)
        )
        .scaleEffect(arrivalScale * checkInPulseScale)
        .opacity(isRevealed ? 1 : 0)
        .animation(reduceMotion ? nil : Theme.Animation.homeDotSpring, value: isRevealed)
        .onAppear {
            if isActive, isRevealed {
                startActivePulse()
            }
        }
        .onChange(of: isActive) { _, active in
            if active, isRevealed {
                startActivePulse()
            } else if !active {
                activePulseScale = 1.0
            }
        }
        .onChange(of: isRevealed) { _, revealed in
            if revealed, isActive {
                startActivePulse()
            }
        }
        .onChange(of: shouldPulse) { _, pulse in
            guard pulse else { return }
            runCheckInPulse()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pillAccessibilityLabel)
    }

    private var pillAccessibilityLabel: String {
        let state: String
        switch visualState {
        case .completed:
            state = Theme.Copy.prayerPillStateCompleted
        case .active:
            state = Theme.Copy.prayerPillStateActive
        case .missed:
            state = Theme.Copy.prayerPillStateMissed
        case .upcoming:
            state = Theme.Copy.prayerPillStateUpcoming
        }
        return Theme.Copy.prayerPillAccessibilityLabel(
            prayerName: prayer.displayName,
            state: state
        )
    }

    @ViewBuilder
    private var statusDot: some View {
        switch visualState {
        case .completed:
            Circle()
                .fill(Theme.Colors.completed)
                .frame(width: PrayerPillLayout.dotSize, height: PrayerPillLayout.dotSize)
                .fixedSize()

        case .missed:
            Circle()
                .fill(PrayerPillLayout.inactiveDotFill)
                .frame(width: PrayerPillLayout.dotSize, height: PrayerPillLayout.dotSize)
                .fixedSize()

        case .active:
            Circle()
                .strokeBorder(Theme.Colors.completed, lineWidth: PrayerPillLayout.dotBorderWidth)
                .frame(width: PrayerPillLayout.dotSize, height: PrayerPillLayout.dotSize)
                .fixedSize()
                .scaleEffect(activePulseScale)

        case .upcoming:
            Circle()
                .fill(PrayerPillLayout.inactiveDotFill)
                .frame(width: PrayerPillLayout.dotSize, height: PrayerPillLayout.dotSize)
                .fixedSize()
        }
    }

    private var arrivalScale: CGFloat {
        isRevealed ? 1 : Theme.Animation.homeDotInitialScale
    }

    private func startActivePulse() {
        guard !reduceMotion else {
            activePulseScale = 1.0
            return
        }

        activePulseScale = Theme.Animation.checkInDotPulseMinScale

        withAnimation(
            .easeInOut(duration: Theme.Animation.ringPulseCycle)
                .repeatForever(autoreverses: true)
        ) {
            activePulseScale = Theme.Animation.checkInDotPulseMaxScale
        }
    }

    private func runCheckInPulse() {
        if reduceMotion {
            showsCheckInFill = true
            checkInPulseScale = 1.0
            return
        }

        showsCheckInFill = true
        checkInPulseScale = Theme.Animation.checkInDotPulseMinScale

        withAnimation(Theme.Animation.checkInDotPulseSpring) {
            checkInPulseScale = Theme.Animation.checkInDotPulseMaxScale
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.checkInDotPulseDuration * 0.55) {
            withAnimation(Theme.Animation.checkInDotPulseSpring) {
                checkInPulseScale = 1.0
            }
        }
    }
}

#Preview {
    VStack(spacing: 32) {
        PrayerDotsView(
            prayersCompleted: ["F"],
            activePrayer: .dhuhr
        )
    }
    .padding(40)
    .background(Theme.Colors.background)
}
