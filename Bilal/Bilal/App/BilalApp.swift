import SwiftUI
import SwiftData

@main
struct BilalApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserGoal.self,
            DayRecord.self,
            AppSettings.self
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            AppRootView()
        }
        .modelContainer(sharedModelContainer)
    }

    init() {
        NotificationManager.shared.configure(modelContainer: sharedModelContainer)
        NotificationManager.shared.registerBackgroundTasks()
    }
}

// MARK: - App Root

struct AppRootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]

    var body: some View {
        Group {
            if isOnboardingComplete {
                HomeView()
            } else {
                OnboardingContainerView()
            }
        }
        .bilalScreenBackground()
        .onAppear(perform: ensureDefaultSettingsExist)
    }

    private var isOnboardingComplete: Bool {
        settings.first?.onboardingCompleted == true
    }

    private func ensureDefaultSettingsExist() {
        guard settings.isEmpty else { return }
        modelContext.insert(AppSettings())
    }
}

#Preview("App Root — Fresh Install") {
    let schema = Schema([UserGoal.self, DayRecord.self, AppSettings.self])
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [configuration])

    return AppRootView()
        .modelContainer(container)
}
