import SwiftUI

struct CheckInRingView: View {
    let prayerName: String
    let isCompleted: Bool
    var isMissed: Bool = false
    var pulseEnabled: Bool = true
    var urgentPulseToken: Int = 0
    let action: () -> Void
    var onDotPulse: (() -> Void)?
    var onStreakTransition: (() -> Void)?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var pressScale: CGFloat = 1.0
    @State private var urgentPulseScale: CGFloat = 1.0
    @State private var ringOpacity: Double = 0.4
    @State private var fillOpacity: Double = 0
    @State private var prayerOpacity: Double = 1
    @State private var checkmarkOpacity: Double = 0
    @State private var isSettled: Bool = false
    @State private var rippleActive: Bool = false
    @State private var rippleScale: CGFloat = 1.0
    @State private var rippleOpacity: Double = 0
    @State private var isAnimating: Bool = false
    @State private var isUrgentPulsing: Bool = false
    @State private var displayedPrayerName: String = ""
    @State private var lastHandledUrgentToken: Int = 0
    @State private var checkInHapticTrigger = false
    @State private var settleHapticTrigger = false
    @State private var settledPresentationScale: CGFloat = 1.0

    private var combinedScale: CGFloat {
        pressScale * urgentPulseScale
    }

    private var resolvedPrayerName: String {
        displayedPrayerName.isEmpty ? prayerName : displayedPrayerName
    }

    private var checkInAccessibilityLabel: String {
        if isMissed {
            return "Missed \(resolvedPrayerName)"
        }
        if isSettled {
            return Theme.Copy.checkInAccessibilityValue(prayerName: resolvedPrayerName)
        }
        return Theme.Copy.checkInAccessibilityLabel(prayerName: resolvedPrayerName)
    }

    private var ringLabelText: String {
        isMissed ? "Missed" : displayedPrayerName
    }

    var body: some View {
        Button(action: handleTap) {
            ZStack {
                if rippleActive {
                    Circle()
                        .stroke(Theme.Colors.textPrimary, lineWidth: Theme.Layout.ringBorderWidth)
                        .scaleEffect(rippleScale)
                        .opacity(rippleOpacity)
                }

                if isSettled {
                    Circle()
                        .fill(Theme.Colors.textPrimary)

                    Text(Theme.Copy.checkInCheckmark)
                        .bilalCheckmarkGlyphText()
                        .foregroundStyle(Theme.Colors.background)
                } else {
                    Circle()
                        .stroke(
                            Theme.Colors.textPrimary.opacity(isMissed ? 1 : ringOpacity),
                            lineWidth: Theme.Layout.ringBorderWidth
                        )

                    Circle()
                        .fill(Theme.Colors.textPrimary)
                        .opacity(fillOpacity)

                    Text(ringLabelText)
                        .bilalRingPrayerNameText(isMissed: isMissed)
                        .foregroundStyle(isMissed ? Theme.Colors.homeTimeContext : Theme.Colors.textPrimary)
                        .opacity(isMissed ? 1 : prayerOpacity)

                    Text(Theme.Copy.checkInCheckmark)
                        .bilalCheckmarkGlyphText()
                        .foregroundStyle(Theme.Colors.background)
                        .opacity(checkmarkOpacity)
                }
            }
            .frame(width: Theme.Layout.ringDiameter, height: Theme.Layout.ringDiameter)
            .scaleEffect(combinedScale * (isSettled ? settledPresentationScale : 1))
        }
        .buttonStyle(.plain)
        .disabled(isAnimating || isSettled || isMissed)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(checkInAccessibilityLabel)
        .accessibilityHint(isSettled ? "" : Theme.Copy.checkInAccessibilityHint)
        .accessibilityValue(isSettled ? Theme.Copy.checkInAccessibilityValue(prayerName: resolvedPrayerName) : "")
        .onAppear {
            displayedPrayerName = prayerName
            if isCompleted {
                applyCompletedState(animated: false)
            } else if isMissed {
                applyMissedState()
            } else if pulseEnabled {
                startPulseAnimation()
            }
        }
        .onChange(of: prayerName) { _, name in
            guard !isAnimating else { return }
            if isSettled, !isCompleted {
                resetForNewPrayer(name)
            } else if !isSettled, !isMissed {
                displayedPrayerName = name
            }
        }
        .onChange(of: pulseEnabled) { _, enabled in
            if enabled, !isCompleted, !isAnimating, !isSettled, !isUrgentPulsing, !isMissed {
                startPulseAnimation()
            } else if !enabled || isMissed {
                pauseBreathingPulse()
            }
        }
        .onChange(of: isMissed) { _, missed in
            guard !isAnimating, !isSettled, !isCompleted else { return }
            if missed {
                applyMissedState()
            } else {
                resetForNewPrayer(prayerName)
            }
        }
        .onChange(of: isCompleted) { _, completed in
            guard !isAnimating else { return }
            if completed, !isSettled {
                applyCompletedState(animated: !reduceMotion)
            }
        }
        .onChange(of: urgentPulseToken) { _, token in
            guard token > lastHandledUrgentToken else { return }
            lastHandledUrgentToken = token
            tryUrgentNotificationPulse()
        }
        .sensoryFeedback(.impact(weight: .light), trigger: checkInHapticTrigger)
        .sensoryFeedback(.success, trigger: settleHapticTrigger)
    }

    // MARK: - Tap

    private func handleTap() {
        guard !isSettled, !isAnimating else { return }

        displayedPrayerName = prayerName
        checkInHapticTrigger.toggle()

        if reduceMotion {
            action()
            applyCompletedState(animated: false)
            onDotPulse?()
            onStreakTransition?()
            return
        }

        isAnimating = true
        pauseBreathingPulse()
        ringOpacity = 1.0
        runPressSequence()
    }

    // MARK: - Press (steps 1–2)

    private func runPressSequence() {
        withAnimation(.easeOut(duration: Theme.Animation.checkInCompressDuration)) {
            pressScale = Theme.Animation.checkInCompressScale
        }

        schedule(after: Theme.Animation.checkInCompressDuration) {
            withAnimation(.easeOut(duration: Theme.Animation.checkInReleaseDuration)) {
                pressScale = 1.0
            }
        }

        schedule(after: Theme.Animation.checkInPressDuration) {
            action()
            runFillCrossfadeRipple()
        }

        schedule(after: Theme.Animation.checkInDotPulseDelay) {
            onDotPulse?()
        }

        schedule(after: Theme.Animation.checkInStreakDelay) {
            onStreakTransition?()
        }

        let settleDelay = Theme.Animation.checkInStreakDelay
            + Theme.Animation.checkInStreakTransitionDuration
        schedule(after: settleDelay) {
            completeSettlePresentation()

            if !isCompleted {
                resetForNewPrayer(prayerName)
            }
        }
    }

    private func completeSettlePresentation() {
        isSettled = true
        isAnimating = false
        rippleActive = false
        settleHapticTrigger.toggle()

        guard !reduceMotion else {
            settledPresentationScale = 1.0
            return
        }

        settledPresentationScale = Theme.Animation.checkInSettleScaleStart
        withAnimation(Theme.Animation.checkInSpring) {
            settledPresentationScale = 1.0
        }
    }

    // MARK: - Fill, crossfade, ripple (steps 3–5)

    private func runFillCrossfadeRipple() {
        withAnimation(.easeIn(duration: Theme.Animation.checkInFillDuration)) {
            fillOpacity = 1
        }

        withAnimation(.easeOut(duration: Theme.Animation.checkInCrossfadeDuration)) {
            prayerOpacity = 0
            checkmarkOpacity = 1
        }

        rippleActive = true
        rippleScale = 1.0
        rippleOpacity = Theme.Animation.checkInRippleOpacity

        withAnimation(.easeOut(duration: Theme.Animation.checkInRippleDuration)) {
            rippleScale = Theme.Animation.checkInRippleMaxScale
            rippleOpacity = 0
        }
    }

    // MARK: - Notification urgent pulse

    private func tryUrgentNotificationPulse() {
        guard pulseEnabled, !isCompleted, !isSettled, !isAnimating, !isUrgentPulsing else { return }

        if reduceMotion {
            startPulseAnimation()
            return
        }

        runUrgentNotificationPulse()
    }

    private func runUrgentNotificationPulse() {
        isUrgentPulsing = true
        pauseBreathingPulse()
        urgentPulseScale = 1.0

        runUrgentPulseCycle(index: 0)
    }

    private func runUrgentPulseCycle(index: Int) {
        let half = Theme.Animation.notificationPulseHalfDuration

        withAnimation(.easeOut(duration: half)) {
            urgentPulseScale = Theme.Animation.notificationPulseScale
        }

        schedule(after: half) {
            withAnimation(.easeIn(duration: half)) {
                urgentPulseScale = 1.0
            }
        }

        let cycleEnd = Theme.Animation.notificationPulseDuration
        if index == 0 {
            schedule(after: cycleEnd + Theme.Animation.notificationPulseGap) {
                runUrgentPulseCycle(index: 1)
            }
        } else {
            schedule(after: cycleEnd) {
                isUrgentPulsing = false
                urgentPulseScale = 1.0
                if pulseEnabled, !isCompleted, !isSettled, !isAnimating {
                    startPulseAnimation()
                }
            }
        }
    }

    // MARK: - Completed / idle

    private func applyCompletedState(animated: Bool) {
        pauseBreathingPulse()
        ringOpacity = 1.0

        if animated {
            withAnimation(.easeIn(duration: Theme.Animation.checkInFillDuration)) {
                fillOpacity = 1
                prayerOpacity = 0
                checkmarkOpacity = 1
            }
            schedule(after: Theme.Animation.checkInFillDuration) {
                completeSettlePresentation()
            }
        } else {
            fillOpacity = 1
            prayerOpacity = 0
            checkmarkOpacity = 1
            isSettled = true
            settledPresentationScale = 1.0
        }
    }

    private func applyMissedState() {
        pauseBreathingPulse()
        displayedPrayerName = prayerName
        fillOpacity = 0
        prayerOpacity = 1
        checkmarkOpacity = 0
        ringOpacity = 1.0
        isUrgentPulsing = false
        urgentPulseScale = 1.0
    }

    private func resetForNewPrayer(_ name: String) {
        displayedPrayerName = name
        isSettled = false
        settledPresentationScale = 1.0
        fillOpacity = 0
        prayerOpacity = 1
        checkmarkOpacity = 0
        pressScale = 1.0
        urgentPulseScale = 1.0
        ringOpacity = 0.4
        rippleActive = false
        isUrgentPulsing = false

        if pulseEnabled {
            startPulseAnimation()
        }
    }

    private func startPulseAnimation() {
        guard !isUrgentPulsing, !isAnimating else { return }

        ringOpacity = Theme.Animation.pulseMinOpacity
        withAnimation(
            .easeInOut(duration: Theme.Animation.ringPulseCycle)
                .repeatForever(autoreverses: true)
        ) {
            ringOpacity = Theme.Animation.pulseMaxOpacity
        }
    }

    private func pauseBreathingPulse() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            ringOpacity = Theme.Animation.pulseMinOpacity
        }
    }

    private func schedule(after delay: Double, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
    }
}

#Preview {
    VStack(spacing: 32) {
        VStack(spacing: 16) {
            Text("Missed")
                .font(.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
            CheckInRingView(
                prayerName: "Asr",
                isCompleted: false,
                isMissed: true,
                pulseEnabled: false,
                action: {}
            )
        }

        VStack(spacing: 16) {
            Text("Pending")
                .font(.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
            CheckInRingView(
                prayerName: "Asr",
                isCompleted: false,
                action: {}
            )
        }

        VStack(spacing: 16) {
            Text("Pulse Deferred")
                .font(.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
            CheckInRingView(
                prayerName: "Fajr",
                isCompleted: false,
                pulseEnabled: false,
                action: {}
            )
        }

        VStack(spacing: 16) {
            Text("Completed")
                .font(.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
            CheckInRingView(
                prayerName: "Fajr",
                isCompleted: true,
                action: {}
            )
        }
    }
    .padding(40)
    .background(Theme.Colors.background)
}
