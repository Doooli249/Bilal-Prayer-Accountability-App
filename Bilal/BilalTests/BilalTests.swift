//
//  BilalTests.swift
//  BilalTests
//

import Foundation
import SwiftUI
import Testing
@testable import Bilal

@MainActor
struct BilalTests {

    // MARK: - Streak Count

    @Test func currentStreakReturnsZeroWithNoRecords() {
        #expect(StreakViewModel.currentStreak(from: []) == 0)
    }

    @Test func currentStreakCountsCompletedDaysFromToday() {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!

        let records = [
            DayRecord(date: today, completed: true),
            DayRecord(date: yesterday, completed: true),
            DayRecord(date: twoDaysAgo, completed: false)
        ]

        #expect(StreakViewModel.currentStreak(from: records) == 2)
    }

    @Test func currentStreakUsesYesterdayWhenTodayIsIncomplete() {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!

        let records = [
            DayRecord(date: today, completed: false),
            DayRecord(date: yesterday, completed: true),
            DayRecord(date: twoDaysAgo, completed: true)
        ]

        #expect(StreakViewModel.currentStreak(from: records) == 2)
    }

    @Test func currentStreakReturnsZeroWhenTodayAndYesterdayAreIncomplete() {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        let records = [
            DayRecord(date: today, completed: false),
            DayRecord(date: yesterday, completed: false)
        ]

        #expect(StreakViewModel.currentStreak(from: records) == 0)
    }

    // MARK: - Streak Grid

    @Test func streakGridMarksTodayPendingAndPastDays() {
        let calendar = Calendar.current
        let today = DayRecord.normalizedDate(from: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!

        let records = [
            DayRecord(date: yesterday, completed: true),
            DayRecord(date: today, completed: false)
        ]

        let viewModel = StreakViewModel()
        viewModel.rebuild(records: records, goalStartDate: yesterday)

        let states = viewModel.weekColumns.flatMap(\.days).map(\.state)
        #expect(states.contains(.completed))
        #expect(states.contains(.todayPending))
    }

    // MARK: - Notifications

    @Test func notificationCopyIncludesPrayerName() {
        let body = Theme.Copy.notificationPrayerTime("Fajr")
        #expect(body.contains("Fajr"))
        #expect(!Theme.Notifications.title.isEmpty)
        #expect(Theme.Notifications.defaultWindowMinutes > 0)
    }

    @Test func timeSetupAccessibilityValueFormatsTime() {
        let value = Theme.Copy.timeSetupAccessibilityValue(hour: 5, minute: 30, period: "AM")
        #expect(value == "5:30 AM")
    }

    // MARK: - Commitment Screen

    @Test func commitmentSequenceTimingIsLocked() {
        #expect(Theme.Animation.commitmentAutoAdvance == 3.4)
        #expect(Theme.Animation.commitmentTextChangeTime == 1.96)
        #expect(Theme.Animation.commitmentProgressFill == 2.8)
        #expect(Theme.Animation.commitmentProgressStartDelay == 0.25)
        #expect(Theme.Animation.commitmentReduceMotionCompleteDelay > 0)
        #expect(Theme.Animation.commitmentReduceMotionCompleteDelay < Theme.Animation.commitmentAutoAdvance)
    }

    @Test func typographyUsesTwoFontSystem() {
        #expect(Theme.Typography.displayDesign == .serif)
        #expect(Theme.Typography.bodyDesign == .default)
        #expect(Font.bilalDisplay(36, weight: .bold) == .system(size: 36, weight: .bold, design: .serif))
        #expect(Font.bilalBody(15) == .system(size: 15, weight: .regular, design: .default))
    }

    @Test func commitmentVisualTokensMatchApprovedDesign() {
        #expect(Theme.Layout.atmosphericGrainOpacity == 0.05)
        #expect(Theme.Commitment.Planet.diameterScale == 1.5)
        // Updated to match approved mockup — previously 40pt / #4A4A4A.
        #expect(Theme.Typography.commitmentHeadlineSize == 36)
        #expect(Theme.Colors.commitmentSecondaryGray == Color(hex: 0x888888))
        #expect(Theme.Spacing.commitmentHorizontalPadding == 28)
    }

    @Test func commitmentCopyIsPresent() {
        #expect(Theme.Copy.commitmentSettingUp == "Setting the call...")
        #expect(Theme.Copy.commitmentReady == "Ready.")
        #expect(Theme.Copy.commitmentHeadlinePrimary == "Bilal never missed.")
        #expect(Theme.Copy.commitmentHeadlineSecondary == "Neither will you.")
    }

    // MARK: - Onboarding Progress

    @Test func commitmentScreenHasNoFormProgress() {
        #expect(OnboardingProgress.fraction(for: .commitment) == nil)
        #expect(OnboardingProgress.stepLabel(for: .commitment) == nil)
    }

    @Test func notifSetupIsLastFormProgressStep() {
        #expect(OnboardingProgress.fraction(for: .notifSetup) == 1.0)
        #expect(OnboardingProgress.stepLabel(for: .notifSetup) == "Step 7 of 7")
    }

    @Test func splashAndCommitmentAreOutsideFormProgress() {
        #expect(OnboardingProgress.fraction(for: .splash) == nil)
        #expect(OnboardingProgress.fraction(for: .welcome) == nil)
        #expect(OnboardingProgress.fraction(for: .stakes) == nil)
    }
}
