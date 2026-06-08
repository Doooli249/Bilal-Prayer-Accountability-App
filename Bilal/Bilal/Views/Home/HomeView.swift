import SwiftUI
import SwiftData

// MARK: - HomeView

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.openURL) private var openURL

    @AppStorage("bilal.hasPlayedHomeArrival") private var hasPlayedHomeArrival = false

    @State private var viewModel = HomeViewModel()
    @State private var notificationManager = NotificationManager.shared
    @State private var showsSettings = false

    @State private var labelVisible = false
    @State private var goalVisible = false
    @State private var dateVisible = false
    @State private var revealedDotCount: Int?
    @State private var ringRevealed = false
    @State private var ringPulseEnabled = false
    @State private var countdownVisible = false
    @State private var displayedStreakCount = 0
    @State private var streakLabelVisible = false
    @State private var gridLabelVisible = false
    @State private var revealedColumnIDs: Set<Int>?
    @State private var pulsingPrayer: PrayerSlot?
    @State private var checkedInPrayer: PrayerSlot?
    @State private var streakOutgoing: Int?
    @State private var streakOutgoingOffset: CGFloat = 0
    @State private var streakOutgoingOpacity: Double = 1
    @State private var streakIncomingOffset: CGFloat = 0
    @State private var streakIncomingOpacity: Double = 1
    @State private var isStreakTransitioning = false
    @State private var urgentPulseToken = 0
    @State private var pendingNotificationPulse = false
    @State private var isArrivalPlaying = false
    @State private var showMilestone = false
    @State private var activeMilestone: Milestone?
    @State private var showWeeklyReview = false
    @State private var weeklyReviewDays: [WeeklyReviewDay] = []
    @State private var showFirstTimeTutorial = false
    @State private var tutorialAnchorFrames: [HomeTutorialAnchor: CGRect] = [:]
    @State private var showIslamicCheckInMessage = false
    @State private var islamicCheckInMessage: String?

    private let countdownTimer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private var isCheckInFocus: Bool {
        viewModel.canCheckIn && !viewModel.isMissedPrayerState
    }

    private var ringZoneIsPrimary: Bool {
        isCheckInFocus || viewModel.isMissedPrayerState
    }

    private var commitmentToRingSpacing: CGFloat {
        ringZoneIsPrimary
            ? Theme.Spacing.homeCommitmentToRingFocus
            : Theme.Spacing.homeCommitmentToRingIdle
    }

    private var ringZoneTopSpacer: CGFloat {
        ringZoneIsPrimary
            ? Theme.Spacing.homeRingZoneTopSpacerFocus
            : Theme.Spacing.homeRingZoneTopSpacerIdle
    }

    private var streakSeparatorPadding: CGFloat {
        ringZoneIsPrimary
            ? Theme.Spacing.homeStreakSeparatorPaddingFocus
            : Theme.Spacing.homeStreakSeparatorPaddingIdle
    }

    private var recordSectionOpacity: Double {
        ringZoneIsPrimary ? Theme.Layout.homeRecordSectionFocusOpacity : 1
    }

    private var streakSectionOpacity: Double {
        ringZoneIsPrimary ? Theme.Layout.homeStreakSectionFocusOpacity : 1
    }

    private var focusLayoutAnimation: Animation? {
        reduceMotion ? nil : .easeInOut(duration: Theme.Animation.homeFocusTransition)
    }

    private var ringSectionOpacity: Double {
        if viewModel.isMissedPrayerState { return 0.3 }
        if viewModel.canCheckIn || viewModel.isActivePrayerCheckedIn { return 1 }
        return 0.45
    }

    private var ringGlowOpacity: Double {
        isCheckInFocus ? Theme.Layout.ringActiveGlowOpacity : Theme.Layout.ringIdleGlowOpacity
    }

    private var isZeroStreakState: Bool {
        if isStreakTransitioning {
            return viewModel.streakCount == 0
        }
        return displayedStreakCount == 0
    }

    private var showsStreakEmptyCopy: Bool {
        isZeroStreakState && !viewModel.hasAnyDayRecords
    }

    private var showsFajrHorizonGlow: Bool {
        viewModel.activePrayer == .fajr && !viewModel.isActivePrayerCheckedIn
    }

    private var windowActivePrayer: PrayerSlot? {
        viewModel.canCheckIn ? viewModel.activePrayer : nil
    }

    private var commitmentCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.homeGoalToDate) {
            Text(viewModel.goalTitle)
                .bilalHomeGoalText()
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
                .opacity(goalVisible ? 1 : 0)
                .offset(y: goalVisible ? 0 : Theme.Animation.homeGoalRiseOffset)
                .animation(goalAnimation, value: goalVisible)

            Text(viewModel.formattedDate)
                .bilalHomeDateText()
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(dateVisible ? 1 : 0)
                .offset(y: dateVisible ? 0 : Theme.Animation.homeDateRiseOffset)
                .animation(dateAnimation, value: dateVisible)
        }
        .padding(Theme.Spacing.homeCommitmentCardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Colors.surfaceElevated)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Colors.borderElevated, lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var commitmentSection: some View {
        if ringZoneIsPrimary {
            Text(viewModel.formattedDate)
                .bilalHomeDateText()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .opacity(dateVisible ? Theme.Layout.homeCommitmentFocusOpacity : 0)
                .animation(dateAnimation, value: dateVisible)
                .transition(.opacity)
                .id(HomeCommitmentMode.compact)
        } else {
            commitmentCard
                .transition(
                    .opacity.combined(with: .scale(scale: 0.98, anchor: .topLeading))
                )
                .id(HomeCommitmentMode.full)
        }
    }

    private enum HomeCommitmentMode: Hashable {
        case full
        case compact
    }

    private var ringZone: some View {
        VStack(spacing: Theme.Spacing.homeRingToCountdown) {
            ZStack {
                if !showsFajrHorizonGlow {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Theme.Colors.textPrimary.opacity(ringGlowOpacity),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: Theme.Layout.ringGlowRadius * 0.65
                            )
                        )
                        .frame(
                            width: Theme.Layout.ringGlowRadius * 1.4,
                            height: Theme.Layout.ringGlowRadius * 1.4
                        )
                }

                CheckInRingView(
                    prayerName: viewModel.activePrayerName,
                    isCompleted: viewModel.isActivePrayerCheckedIn,
                    isMissed: viewModel.isMissedPrayerState,
                    pulseEnabled: ringPulseEnabled && !viewModel.isMissedPrayerState,
                    urgentPulseToken: urgentPulseToken,
                    action: performCheckInAction,
                    onDotPulse: triggerDotPulse,
                    onStreakTransition: animateCheckInStreakTransition
                )
                .scaleEffect(ringRevealed ? 1 : Theme.Animation.homeRingInitialScale)
                .animation(ringAnimation, value: ringRevealed)
            }
            .opacity(ringSectionOpacity)
            .scaleEffect(isCheckInFocus ? Theme.Layout.ringFocusScale : 1)
            .animation(focusLayoutAnimation, value: ringSectionOpacity)
            .animation(focusLayoutAnimation, value: ringZoneIsPrimary)
            .animation(focusLayoutAnimation, value: isCheckInFocus)
            .homeTutorialAnchor(.ring)

            Group {
                if viewModel.isMissedPrayerState {
                    Text(Theme.Copy.homeWindowClosed)
                        .bilalHomeWindowClosedText()
                } else {
                    Text(viewModel.windowCountdown)
                        .bilalHomeCountdownText(urgency: viewModel.countdownUrgency)
                }
            }
            .opacity(countdownVisible ? 1 : 0)
            .animation(labelAnimation, value: countdownVisible)
            .animation(labelAnimation, value: viewModel.countdownUrgency)

            if viewModel.showsPrayerDots {
                PrayerDotsView(
                    prayersCompleted: viewModel.prayersCompleted,
                    activePrayer: windowActivePrayer,
                    revealedDotCount: revealedDotCount,
                    pulsingPrayer: pulsingPrayer
                )
                .opacity(revealedDotCount == nil || (revealedDotCount ?? 0) > 0 ? 1 : 0)
                .padding(.top, Theme.Spacing.homeSectionToDots - Theme.Spacing.homeRingToCountdown)
                .homeTutorialAnchor(.prayerDots)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var streakSection: some View {
        VStack(spacing: Theme.Spacing.homeStreakLabelGap) {
            if !showsStreakEmptyCopy {
                ZStack {
                    if isStreakTransitioning, let outgoing = streakOutgoing, outgoing > 0 {
                        Text("\(outgoing)")
                            .bilalHomeStreakNumberText(isCompact: ringZoneIsPrimary)
                            .offset(y: streakOutgoingOffset)
                            .opacity(streakOutgoingOpacity)
                    }

                    if isStreakTransitioning, viewModel.streakCount > 0 {
                        Text("\(viewModel.streakCount)")
                            .bilalHomeStreakNumberText(isCompact: ringZoneIsPrimary)
                            .offset(y: streakIncomingOffset)
                            .opacity(streakIncomingOpacity)
                    } else if !isStreakTransitioning {
                        Text("\(displayedStreakCount)")
                            .bilalHomeStreakNumberText(isCompact: ringZoneIsPrimary)
                    }
                }
                .animation(labelAnimation, value: ringZoneIsPrimary)

                Text(Theme.Copy.homeStreakLabel)
                    .bilalCaptionText()
                    .foregroundStyle(ringZoneIsPrimary ? Theme.Colors.textTertiary : Theme.Colors.textDisabled)
                    .opacity(streakLabelVisible ? 1 : 0)
                    .animation(labelAnimation, value: streakLabelVisible)
                    .animation(labelAnimation, value: ringZoneIsPrimary)
            }
        }
        .padding(.bottom, Theme.Spacing.homeBottomPadding)
    }

    private var recordSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.homeGridLabelToGrid) {
            Text(Theme.Copy.homePastDays)
                .bilalHomeSectionLabelText()
                .opacity(gridLabelVisible ? 1 : 0)
                .animation(labelAnimation, value: gridLabelVisible)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)

            StreakGridView(
                weekColumns: viewModel.weekColumns,
                revealedColumnIDs: revealedColumnIDs,
                showsEmptyRecordLabel: !viewModel.hasAnyDayRecords
            )
        }
        .homeTutorialAnchor(.streakGrid)
    }

    var body: some View {
        let _ = notificationManager.foregroundNotificationToken

        ZStack {
            BilalAtmosphericBackground(screen: .home)

            if showsFajrHorizonGlow {
                BilalHorizonGlow(preset: .homeFajr)
                    .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                HStack {
                    if Theme.Copy.isValidPersonalizedName(viewModel.userName) {
                        Text(Theme.Copy.homeWordmark(name: viewModel.userName))
                            .bilalHomeWordmarkText()
                    }

                    Spacer()

                    Button(action: { showsSettings = true }) {
                        Image(systemName: "gearshape")
                            .bilalSettingsIcon()
                            .frame(width: Theme.Spacing.minTouchTarget, height: Theme.Spacing.minTouchTarget)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(Theme.Copy.settingsTitle)
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.homeWordmarkTop)
                .padding(.bottom, Theme.Spacing.homeWordmarkBottom)
                .opacity(labelVisible ? 1 : 0)
                .animation(labelAnimation, value: labelVisible)

                if viewModel.showNotificationsDeniedBanner {
                    NotificationsDeniedBanner {
                        openURL(Theme.Links.systemSettings)
                    }
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.bottom, Theme.Spacing.homeSectionToDots)
                    .opacity(goalVisible ? 1 : 0)
                    .animation(goalAnimation, value: goalVisible)
                }

                commitmentSection
                    .padding(.bottom, commitmentToRingSpacing)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                Spacer(minLength: ringZoneTopSpacer)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                ringZone

                Spacer(minLength: ringZoneTopSpacer)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                Rectangle()
                    .fill(Theme.Colors.homeSeparator)
                    .frame(height: 1)
                    .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                    .padding(.vertical, streakSeparatorPadding)
                    .opacity(streakLabelVisible ? 1 : 0)
                    .animation(labelAnimation, value: streakLabelVisible)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                streakSection
                    .opacity(streakSectionOpacity)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                recordSection
                    .opacity(recordSectionOpacity)
                    .animation(focusLayoutAnimation, value: ringZoneIsPrimary)

                Spacer()
            }

            if showFirstTimeTutorial {
                FirstTimeOverlayView(
                    anchorFrames: tutorialAnchorFrames,
                    includesPrayerDots: viewModel.showsPrayerDots
                ) {
                    showFirstTimeTutorial = false
                    presentWeeklyReviewIfNeeded()
                }
            }

            if showIslamicCheckInMessage, let islamicCheckInMessage {
                IslamicCheckInMessageOverlay(message: islamicCheckInMessage) {
                    showIslamicCheckInMessage = false
                    self.islamicCheckInMessage = nil
                }
            }
        }
        .onPreferenceChange(HomeTutorialAnchorPreferenceKey.self) { tutorialAnchorFrames = $0 }
        .sheet(isPresented: $showsSettings) {
            SettingsView()
                .bilalScreenBackground()
        }
        .fullScreenCover(isPresented: $showMilestone) {
            if let activeMilestone {
                MilestoneView(milestone: activeMilestone) {
                    showMilestone = false
                    self.activeMilestone = nil
                }
            }
        }
        .sheet(isPresented: $showWeeklyReview) {
            WeeklyReviewView(weekDays: weeklyReviewDays) {
                showWeeklyReview = false
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .onAppear {
            viewModel.load(using: modelContext)
            beginArrivalIfNeeded()
            if hasPlayedHomeArrival {
                presentFirstTimeTutorialIfNeeded()
            } else {
                presentWeeklyReviewIfNeeded()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task {
                await viewModel.refreshSchedule(using: modelContext)
            }
            presentWeeklyReviewIfNeeded()
        }
        .onChange(of: notificationManager.foregroundNotificationToken) { _, _ in
            requestNotificationPulse()
        }
        .onChange(of: ringPulseEnabled) { _, enabled in
            if enabled {
                deliverPendingNotificationPulseIfReady()
            }
        }
        .onChange(of: hasPlayedHomeArrival) { _, done in
            if done {
                isArrivalPlaying = false
                deliverPendingNotificationPulseIfReady()
                presentFirstTimeTutorialIfNeeded()
            }
        }
        .onReceive(countdownTimer) { _ in
            viewModel.updateCountdown()
        }
    }

    private var labelAnimation: Animation? {
        reduceMotion ? nil : .easeOut(duration: Theme.Animation.homeLabelFade)
    }

    private var goalAnimation: Animation? {
        reduceMotion ? nil : .easeOut(duration: Theme.Animation.homeGoalRise)
    }

    private var dateAnimation: Animation? {
        reduceMotion ? nil : .easeOut(duration: Theme.Animation.homeDateRise)
    }

    private var ringAnimation: Animation? {
        reduceMotion ? nil : Theme.Animation.homeRingSpring
    }

    private func beginArrivalIfNeeded() {
        if reduceMotion || hasPlayedHomeArrival {
            showFinalArrivalState()
            if !hasPlayedHomeArrival {
                hasPlayedHomeArrival = true
            }
            deliverPendingNotificationPulseIfReady()
            return
        }

        isArrivalPlaying = true
        revealedDotCount = viewModel.showsPrayerDots ? 0 : nil
        revealedColumnIDs = []
        runArrivalSequence()
    }

    private func showFinalArrivalState() {
        labelVisible = true
        goalVisible = true
        dateVisible = true
        revealedDotCount = nil
        ringRevealed = true
        ringPulseEnabled = true
        countdownVisible = true
        displayedStreakCount = viewModel.streakCount
        streakLabelVisible = true
        gridLabelVisible = true
        revealedColumnIDs = nil
    }

    private func runArrivalSequence() {
        labelVisible = true

        schedule(after: Theme.Animation.homeGoalDelay) {
            goalVisible = true
        }

        schedule(after: Theme.Animation.homeDateDelay) {
            dateVisible = true
        }

        schedule(after: Theme.Animation.homeRingDelay) {
            ringRevealed = true
            ringPulseEnabled = true
            countdownVisible = true
        }

        if viewModel.showsPrayerDots {
            let dotCount = PrayerSlot.allCases.count
            for index in 0..<dotCount {
                let delay = Theme.Animation.homeDotsStartDelay
                    + Double(index) * Theme.Animation.homeDotStagger
                schedule(after: delay) {
                    revealedDotCount = index + 1
                }
            }
        }

        schedule(after: Theme.Animation.homeStreakDelay) {
            streakLabelVisible = true
            animateStreakCount(to: viewModel.streakCount)
        }

        schedule(after: Theme.Animation.homeGridDelay) {
            gridLabelVisible = true
            revealGridColumns()
        }

        let gridColumnCount = 24
        let gridCompleteDelay = Theme.Animation.homeGridDelay
            + Double(max(gridColumnCount - 1, 0)) * Theme.Animation.homeGridColumnStagger
            + Theme.Animation.homeGridColumnFade

        schedule(after: gridCompleteDelay) {
            revealedDotCount = nil
            revealedColumnIDs = nil
            hasPlayedHomeArrival = true
            isArrivalPlaying = false
            deliverPendingNotificationPulseIfReady()
        }
    }

    private func requestNotificationPulse() {
        guard !reduceMotion else { return }
        guard !viewModel.isActivePrayerCheckedIn else { return }

        if canDeliverNotificationPulseNow {
            triggerNotificationPulse()
        } else {
            pendingNotificationPulse = true
        }
    }

    private var canDeliverNotificationPulseNow: Bool {
        ringPulseEnabled && !isArrivalPlaying && hasPlayedHomeArrival
    }

    private func deliverPendingNotificationPulseIfReady() {
        guard pendingNotificationPulse, canDeliverNotificationPulseNow else { return }
        pendingNotificationPulse = false
        triggerNotificationPulse()
    }

    private func triggerNotificationPulse() {
        guard !reduceMotion, !viewModel.isActivePrayerCheckedIn else { return }
        urgentPulseToken += 1
    }

    private func revealGridColumns() {
        let columnCount = 24
        for index in 0..<columnCount {
            let delay = Double(index) * Theme.Animation.homeGridColumnStagger
            schedule(after: delay) {
                revealedColumnIDs?.insert(index)
            }
        }
    }

    private func animateStreakCount(to target: Int) {
        guard target > 0 else {
            displayedStreakCount = 0
            return
        }

        let steps = min(target, Theme.Animation.homeStreakCountSteps)
        let duration = Theme.Animation.homeStreakCountDuration

        for step in 0...steps {
            let progress = Double(step) / Double(steps)
            let eased = 1 - pow(1 - progress, 3)
            let value = Int(round(eased * Double(target)))
            let delay = duration * progress

            schedule(after: delay) {
                displayedStreakCount = value
            }
        }
    }

    private func schedule(after delay: Double, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
    }

    private func performCheckInAction() {
        checkedInPrayer = viewModel.activePrayer
        viewModel.checkIn(using: modelContext)
    }

    private func triggerDotPulse() {
        pulsingPrayer = checkedInPrayer

        guard !reduceMotion else { return }

        schedule(after: Theme.Animation.checkInDotPulseDuration) {
            pulsingPrayer = nil
        }
    }

    private func animateCheckInStreakTransition() {
        let newCount = viewModel.streakCount
        guard newCount != displayedStreakCount else {
            presentPostCheckInOverlays(for: newCount)
            return
        }

        if reduceMotion {
            displayedStreakCount = newCount
            presentPostCheckInOverlays(for: newCount)
            return
        }

        streakOutgoing = displayedStreakCount
        isStreakTransitioning = true
        streakOutgoingOffset = 0
        streakOutgoingOpacity = 1
        streakIncomingOffset = Theme.Animation.checkInStreakOffset
        streakIncomingOpacity = 0

        withAnimation(.easeOut(duration: Theme.Animation.checkInStreakTransitionDuration)) {
            streakOutgoingOffset = Theme.Animation.checkInStreakOffset
            streakOutgoingOpacity = 0
            streakIncomingOffset = 0
            streakIncomingOpacity = 1
        }

        schedule(after: Theme.Animation.checkInStreakTransitionDuration) {
            displayedStreakCount = newCount
            isStreakTransitioning = false
            streakOutgoing = nil
            presentPostCheckInOverlays(for: newCount)
        }
    }

    private func presentPostCheckInOverlays(for streak: Int) {
        if let milestone = MilestoneManager.milestone(for: streak),
           !MilestoneManager.hasShownMilestone(milestone) {
            evaluateMilestoneIfNeeded(for: streak)
            return
        }

        presentIslamicCheckInMessageIfNeeded()
    }

    private func presentIslamicCheckInMessageIfNeeded() {
        guard let pending = IslamicCalendarService.pendingCheckInMessage() else { return }

        IslamicCalendarService.markMessageShownToday(pending.kind)
        islamicCheckInMessage = pending.message
        showIslamicCheckInMessage = true
    }

    private func evaluateMilestoneIfNeeded(for streak: Int) {
        guard let milestone = MilestoneManager.milestone(for: streak),
              !MilestoneManager.hasShownMilestone(milestone) else { return }

        MilestoneManager.markMilestoneShown(milestone)
        activeMilestone = milestone
        showMilestone = true
    }

    private func presentWeeklyReviewIfNeeded() {
        guard viewModel.hasGoal,
              WeeklyReviewStorage.shouldPresent,
              !showWeeklyReview,
              !showMilestone,
              !showFirstTimeTutorial,
              !FirstTimeTutorialStorage.shouldPresent else { return }

        let records = (try? modelContext.fetch(FetchDescriptor<DayRecord>())) ?? []
        weeklyReviewDays = WeeklyReviewBuilder.weekDays(from: records)
        guard !weeklyReviewDays.isEmpty else { return }

        showWeeklyReview = true
    }

    private func presentFirstTimeTutorialIfNeeded() {
        guard viewModel.hasGoal,
              hasPlayedHomeArrival,
              FirstTimeTutorialStorage.shouldPresent,
              !showFirstTimeTutorial,
              !showMilestone else { return }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            guard FirstTimeTutorialStorage.shouldPresent else { return }
            showFirstTimeTutorial = true
        }
    }
}

// MARK: - Islamic Check-In Message Overlay

private struct IslamicCheckInMessageOverlay: View {
    let message: String
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var contentOpacity: Double = 0

    private var messageLines: [String] {
        message.components(separatedBy: "\n")
    }

    private var firstLine: String {
        messageLines.first ?? message
    }

    private var remainingLines: String {
        messageLines.dropFirst().joined(separator: "\n")
    }

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .islamicMessage)

            BilalSerifOverlayMessage(
                style: .checkIn,
                firstLine: firstLine,
                remainingLines: remainingLines
            )
            .opacity(contentOpacity)
        }
        .allowsHitTesting(false)
        .onAppear(perform: runPresentationSequence)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message.replacingOccurrences(of: "\n", with: " "))
    }

    private func runPresentationSequence() {
        if reduceMotion {
            contentOpacity = 1
            schedule(after: Theme.Animation.overlayVisibleDuration) {
                onDismiss()
            }
            return
        }

        withAnimation(.easeInOut(duration: Theme.Animation.overlayFadeIn)) {
            contentOpacity = 1
        }

        schedule(after: Theme.Animation.overlayVisibleDuration) {
            withAnimation(.easeInOut(duration: Theme.Animation.overlayFadeOut)) {
                contentOpacity = 0
            }

            schedule(after: Theme.Animation.overlayFadeOut) {
                onDismiss()
            }
        }
    }

    private func schedule(after delay: Double, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
    }
}

// MARK: - Notifications Denied Banner

private struct NotificationsDeniedBanner: View {
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.itemGap) {
            Text(Theme.Copy.homeNotifDeniedBody)
                .bilalBodySecondaryText()
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onOpenSettings) {
                Text(Theme.Copy.homeNotifDeniedAction)
                    .bilalCaptionText()
                    .foregroundStyle(Theme.Colors.textPrimary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .bilalElevatedCard(inset: Theme.Spacing.itemGap + 6)
    }
}

// MARK: - Preview

#Preview("Home") {
    HomeView()
        .modelContainer(
            try! ModelContainer(
                for: UserGoal.self,
                DayRecord.self,
                AppSettings.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        )
}
