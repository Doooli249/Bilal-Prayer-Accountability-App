import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var notificationsEnabled = false
    @State private var goalTitle = ""
    @State private var goalStartDate = Date()
    @State private var notificationWindowMinutes = Theme.Notifications.defaultWindowMinutes
    @State private var showsWindowPicker = false

    private let windowOptions = [10, 15, 20, 30]

    private static let startDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    var body: some View {
        ZStack {
            BilalAtmosphericBackground(screen: .settings)

            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sectionGap) {
                    Text(Theme.Copy.settingsTitle)
                        .bilalCaptionText()
                        .frame(maxWidth: .infinity)
                        .padding(.top, Theme.Spacing.settingsTitleTop)

                    commitmentSection

                    notificationsSection

                    aboutSection
                }
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.bottom, Theme.Spacing.onboardingCTABottom)
            }
        }
        .onAppear(perform: loadSettings)
        .sheet(isPresented: $showsWindowPicker) {
            NotificationWindowPickerSheet(
                selectedMinutes: notificationWindowMinutes,
                options: windowOptions
            ) { minutes in
                notificationWindowMinutes = minutes
                saveNotificationWindow(minutes)
            }
        }
    }

    // MARK: - Sections

    private var commitmentSection: some View {
        SettingsGroupCard {
            VStack(alignment: .leading, spacing: 0) {
                Text(goalTitle.isEmpty ? Theme.Copy.settingsEmptyGoal : goalTitle)
                    .bilalBodyText()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: Theme.Spacing.settingsRowHeight)
                    .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)

                Text(Theme.Copy.settingsStarted(on: goalStartDate, using: Self.startDateFormatter))
                    .bilalSettingsMetaText()
                    .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)
                    .padding(.bottom, Theme.Spacing.settingsCommitmentMetaBottom)
            }
        }
    }

    private var notificationsSection: some View {
        SettingsGroupCard {
            VStack(spacing: 0) {
                SettingRow(
                    label: Theme.Copy.settingsNotificationsSection,
                    isEnabled: notificationsEnabled,
                    action: toggleNotifications
                )

                SettingsCardDivider()

                Button(action: { showsWindowPicker = true }) {
                    HStack {
                        Text(Theme.Copy.settingsNotificationWindow)
                            .bilalBodyText()

                        Spacer()

                        Text(Theme.Copy.settingsNotificationWindowMinutes(notificationWindowMinutes))
                            .bilalBodySecondaryText()
                    }
                    .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)
                    .frame(height: Theme.Spacing.settingsRowHeight)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var aboutSection: some View {
        VStack(spacing: Theme.Spacing.settingsAboutSectionGap) {
            SettingsGroupCard {
                VStack(spacing: 0) {
                    HStack {
                        Text(Theme.Copy.settingsAboutProduct)
                            .bilalBodyText()

                        Spacer()
                    }
                    .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)
                    .frame(height: Theme.Spacing.settingsRowHeight)

                    SettingsCardDivider()

                    HStack {
                        Text(Theme.Copy.settingsVersion)
                            .bilalBodySecondaryText()

                        Spacer()
                    }
                    .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)
                    .frame(height: Theme.Spacing.settingsRowHeight)
                }
            }

            Text(Theme.Copy.settingsAboutTagline)
                .bilalSettingsMetaText()
                .italic()
                .foregroundStyle(Theme.Colors.settingsWatermark)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Persistence

    private func toggleNotifications() {
        notificationsEnabled.toggle()
        saveAppSettings()
    }

    private func loadSettings() {
        let settingsDescriptor = FetchDescriptor<AppSettings>()
        if let settings = try? modelContext.fetch(settingsDescriptor).first {
            notificationsEnabled = settings.notificationsEnabled
        }

        let goalDescriptor = FetchDescriptor<UserGoal>()
        if let goal = try? modelContext.fetch(goalDescriptor).first {
            goalTitle = goal.goalType.displayName
            goalStartDate = goal.startDate
            notificationWindowMinutes = goal.notificationWindowMinutes
        }
    }

    private func saveAppSettings() {
        let descriptor = FetchDescriptor<AppSettings>()
        if let settings = try? modelContext.fetch(descriptor).first {
            settings.notificationsEnabled = notificationsEnabled
        }
        persistContext()
    }

    private func saveNotificationWindow(_ minutes: Int) {
        let descriptor = FetchDescriptor<UserGoal>()
        if let goal = try? modelContext.fetch(descriptor).first {
            goal.notificationWindowMinutes = minutes
        }
        persistContext()

        Task {
            await NotificationManager.shared.syncReminderState()
        }
    }

    private func persistContext() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Settings save failed: \(error)")
        }
    }
}

// MARK: - Group Card

private struct SettingsGroupCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Colors.surfaceElevated)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.settingsCard))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.settingsCard)
                    .stroke(Theme.Colors.borderElevated, lineWidth: 0.5)
            }
    }
}

private struct SettingsCardDivider: View {
    var body: some View {
        Rectangle()
            .fill(Theme.Colors.borderElevated)
            .frame(height: 0.5)
            .padding(.leading, Theme.Spacing.settingsCardDividerInset)
    }
}

// MARK: - Setting Row

private struct SettingRow: View {
    let label: String
    let isEnabled: Bool
    let action: () -> Void

    @State private var toggleHapticTrigger = false

    var body: some View {
        Button(action: {
            toggleHapticTrigger.toggle()
            action()
        }) {
            HStack {
                Text(label)
                    .bilalBodyText()

                Spacer()

                BilalToggle(isOn: isEnabled)
            }
            .padding(.horizontal, Theme.Spacing.settingsRowHorizontal)
            .frame(height: Theme.Spacing.settingsRowHeight)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: toggleHapticTrigger)
    }
}

// MARK: - Notification Window Picker

private struct NotificationWindowPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let selectedMinutes: Int
    let options: [Int]
    let onSelect: (Int) -> Void

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text(Theme.Copy.settingsNotificationWindow)
                    .bilalBodySemiboldText()
                    .foregroundStyle(Theme.Colors.textPrimary)
                    .padding(.top, Theme.Spacing.settingsWindowPickerTitleTop)
                    .padding(.bottom, Theme.Spacing.settingsWindowPickerTitleBottom)

                VStack(spacing: 0) {
                    ForEach(options, id: \.self) { minutes in
                        Button(action: {
                            onSelect(minutes)
                            dismiss()
                        }) {
                            HStack {
                                Text(Theme.Copy.settingsNotificationWindowMinutes(minutes))
                                    .bilalBodyText()

                                Spacer()

                                if minutes == selectedMinutes {
                                    Image(systemName: "checkmark")
                                        .bilalSettingsCheckmarkIcon()
                                }
                            }
                            .padding(.vertical, Theme.Spacing.settingsWindowPickerRowVertical)
                            .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                        }
                        .buttonStyle(.plain)

                        if minutes != options.last {
                            Rectangle()
                                .fill(Theme.Colors.borderElevated)
                                .frame(height: 0.5)
                                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                        }
                    }
                }
                .bilalElevatedCard(inset: 0)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)

                Spacer()
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(Theme.Colors.background)
    }
}

// MARK: - Bilal Toggle

private struct BilalToggle: View {
    let isOn: Bool

    private var thumbOffset: CGFloat {
        let travel = (
            Theme.Layout.toggleTrackWidth - Theme.Layout.toggleThumbDiameter
        ) / 2 - Theme.Layout.toggleThumbInset
        return isOn ? travel : -travel
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Layout.toggleTrackCornerRadius)
                .fill(Theme.Colors.toggleTrack)
                .frame(
                    width: Theme.Layout.toggleTrackWidth,
                    height: Theme.Layout.toggleTrackHeight
                )

            Circle()
                .fill(Theme.Colors.buttonPrimaryBackground)
                .frame(width: Theme.Layout.toggleThumbDiameter, height: Theme.Layout.toggleThumbDiameter)
                .offset(x: thumbOffset)
                .animation(.easeOut(duration: Theme.Animation.toggleSlide), value: isOn)
        }
        .frame(
            width: Theme.Layout.toggleTrackWidth,
            height: Theme.Layout.toggleTrackHeight
        )
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
        .modelContainer(
            try! ModelContainer(
                for: UserGoal.self, AppSettings.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        )
}
