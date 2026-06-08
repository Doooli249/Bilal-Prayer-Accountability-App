# Bilal — Open in Xcode

The Swift source lives in `Bilal/`. There is no `.xcodeproj` yet — create one once, then add files.

## 1. Create the Xcode project

1. Open **Xcode**.
2. **File → New → Project…**
3. Choose **iOS → App** → Next.
4. Configure:
   - **Product Name:** `Bilal`
   - **Team:** your Apple ID / team
   - **Organization Identifier:** e.g. `com.yourname`
   - **Interface:** SwiftUI
   - **Storage:** SwiftData
   - **Include Tests:** optional
5. **Save inside** this folder: `/Users/adilsalih/Desktop/Bilal v1/`
   - Xcode will create `Bilal.xcodeproj` next to the existing `Bilal/` source folder.
6. When Xcode asks about the default `Bilal` folder it created, **delete** the template `ContentView.swift` and default model files Xcode generated (keep `BilalApp.swift` only if you prefer — we already have `Bilal/App/BilalApp.swift`).

## 2. Point the target at our source files

1. In the Project Navigator, **remove** the auto-generated `Bilal` group files you do not need.
2. **File → Add Files to "Bilal"…**
3. Select the **`Bilal`** folder (the one containing `App/`, `Design/`, `Models/`).
4. Check:
   - **Copy items if needed:** OFF (files already live here)
   - **Create groups**
   - **Add to targets:** Bilal ✓
5. If Xcode created a duplicate `BilalApp.swift`, remove the template version and keep `Bilal/App/BilalApp.swift` as the `@main` entry.

## 3. Target settings

| Setting | Value |
|--------|--------|
| **Minimum Deployments** | iOS 17.0 |
| **Supported Destinations** | iPhone |
| **Info → Bundle display name** | Bilal |

## 4. Run and preview

- **Run:** `⌘R` — you should see a black screen with **Bilal** and a line saying onboarding or home ships next.
- **Canvas preview:** open `Bilal/Design/Theme.swift` → **Editor → Canvas** (`⌥⌘↩`) → **Resume** on the preview.
- Per-file previews also exist on `UserGoal.swift`, `DayRecord.swift`, `AppSettings.swift`, and `BilalApp.swift`.

## 5. What is built so far

```
Bilal/
├── App/BilalApp.swift          ← @main, SwiftData container, routing shell
├── Design/Theme.swift          ← design system + copy + modifiers
└── Models/
    ├── UserGoal.swift          ← GoalType + UserGoal
    ├── DayRecord.swift         ← daily check-in records
    └── AppSettings.swift       ← onboarding + snooze flags
```

## 6. Troubleshooting

| Issue | Fix |
|-------|-----|
| “Cannot find Theme in scope” | Ensure all `Bilal/**/*.swift` files are in the app target (Target Membership in File Inspector). |
| Duplicate `@main` | Only one `BilalApp.swift` with `@main` in the target. |
| Preview failed | Select an iPhone simulator, then Resume Canvas. |
| SF Pro looks wrong in Simulator | Expected on some simulators; device uses SF Pro correctly. |

## Next files (in build order)

1. `OnboardingViewModel.swift`
2. `WelcomeView.swift` → full onboarding flow
3. `NotificationManager.swift`
4. `HomeViewModel.swift` + `HomeView.swift`
