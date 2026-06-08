# CONTEXT.md — Bilal iOS App
# Read this file completely before touching any code, any file, any time.

---

## What this app is

Bilal is a Muslim prayer accountability app for iOS. It is named after Bilal ibn Rabah — the freed slave who became the first muezzin in Islam. He woke an entire ummah for Fajr every single day without fail. This app does what Bilal did. It calls you to prayer. It does not stop until you answer.

The core mechanic is simple: the app notifies you at prayer time. If you do not check in and confirm you prayed, it keeps notifying you. It tracks your consistency on a GitHub-style streak grid. That is the entire product.

---

## The story — never forget this

This is not a prayer times app. It is not a qibla app. It is not a Muslim utility with 10 features. It is a single-purpose accountability tool. Every design decision, every line of copy, every animation timing flows from this: the user made a commitment, and this app holds them to it.

The user is a practicing Muslim aged 18–35 who already believes in prayer but struggles with consistency. They are not a beginner. They do not need to be taught how to pray. They need something that holds them accountable when their nafs — their lower self — tells them to delay. They feel genuine guilt when they miss. They feel genuine pride when they keep a streak alive. They want to be the version of themselves that never misses. This app is that version of themselves, installed on their phone.

---

## Product decisions — locked

- **Name:** Bilal
- **Platform:** iOS only
- **Minimum deployment target:** iOS 17
- **Primary user:** Practicing Muslim, inconsistent, needs pressure not motivation
- **North star metric:** Percentage of users who complete their goal for 7 consecutive days
- **Monetization:** One-time purchase (price TBD)
- **Design:** Pure black and white, Notion/Opal accountability aesthetic. Serif for emotional display copy, SF Pro for interaction. See `Theme.swift` + `CLAUDE.md`.
- **MVP scope:** Onboarding + prayer-aware notifications + check-in + streak grid
- **Widgets:** v1.1
- **Adhan audio:** v1.2
- **Third party libraries:** Zero. Everything native.

---

## Tech stack — non negotiable

```
Language:           Swift 5.9+
UI:                 SwiftUI 100% — zero UIKit anywhere ever
Data:               SwiftData
Notifications:      UNUserNotificationCenter
Background:         BGAppRefreshTask
Widgets:            WidgetKit (v1.1)
Architecture:       MVVM
Prayer times:       Aladhan API (https://aladhan.com/prayer-times-api)
Location:           CoreLocation (for prayer time calculation)
Dependencies:       Zero third party libraries
```

---

## Design system — this is law

Every value lives in `Theme.swift` and `BilalEffects.swift`. Nothing is hardcoded in views. Ever.

### Colors (semantic — full palette in Theme.swift)
```swift
background:           #000000   // pure black
surface / surfaceAlt: #0F0F0F / #111111
textPrimary:          #FFFFFF
textSecondary:        #666666
textInactive:         #333333   // splash subtitle, muted labels
textMuted:            #888888   // overlay secondary serif lines
pillSelectedFill:     #FFFFFF   // selected onboarding pills + CTAs
progressBarFill:      #FFFFFF   // commitment loading bar (gradient end)
```

### Zero color rule
No chromatic color anywhere except the pre-dawn planet horizon (warm amber rim + sky glow) on the commitment screen, the Fajr home horizon, and milestone overlays. Everywhere else: black, white, and gray only. The commitment loading bar remains white on `#1C1C1C` track.

### Typography — serif display + sans interaction
**Canonical spec is `Theme.swift` + `CLAUDE.md` (overrides “SF Pro only” below if conflicting).**

- **Serif (New York):** titles, milestones, stakes, personalized responses, streak numbers, weekly review headlines
- **Sans (SF Pro):** pills, CTAs, captions, countdowns, settings, nav, body copy

All user-facing text uses scaled `bilal*Text()` modifiers from `Theme.swift` for Dynamic Type.

### Atmospheric texture
Use `BilalAtmosphericBackground(screen:)` — never hardcode grain opacity in views.
```swift
splash:       100%   // full hero grain
home:          20%   // daily driver
settings:      12%
confrontation:  5.5%  // stakes, rules, differentiator
commitment:     5%    // CommitmentBackground (atmosphericGrainOpacity) under V1/V2/V3 graphic
emotional:      4%    // welcome, personalized response, milestones (emotionalScreenGrainOpacity)
```

### Shared UI components (BilalEffects.swift)
- `BilalAtmosphericBackground` — per-screen grain + entrance fade + rasterize after reveal
- `BilalEmotionalGrain` — 4% dawn grain for emotional screens (personalized, milestones)
- `BilalHorizonGlow` — Fajr home + milestone overlays
- `MinaretShape` — Canvas minaret icon (commitment + beacon)
- `BilalSerifOverlayMessage` — milestone + Islamic check-in overlays
- `BilalPrimaryPressStyle` / `bilalReveal` — motion primitives
- `.bilalEdgeVignette()` — faint corner vignette for full-screen atmospheric text screens
- _Legacy (orphaned, pending removal):_ `BilalCommitmentBackground`, `BilalCommitmentPlanetHorizon` — superseded by the `CommitmentComponents.swift` shared graphics

### Commitment graphics (CommitmentComponents.swift)
- `CommitmentBackground` — pure black + 5% softLight grain
- `CommitmentHeadline` — centered two-tone serif headline (36pt, white / `#888888`)
- `CommitmentLoadingSection` — minaret + caption + progress bar
- `CommitmentDescendingLight` (V1), `CommitmentPlanetHorizon(rimTint:)` (V2), `CommitmentBeaconRays` (V3), `CommitmentStarPoint` — reused across onboarding + emotional screens

### Spacing & motion
All spacing, radii, and animation durations live in `Theme.Spacing`, `Theme.Radius`, `Theme.Animation`. Key examples:
```swift
screenPaddingHorizontal:  24pt
pillHeight:               50pt
cardRadius:               16pt
homeFocusTransition:      0.30s  // commitment card collapse when ring is live
splashTapHintDelay:       2.0s   // delayed tap affordance on splash
```

---

## File structure — never deviate from this

```
Bilal/Bilal/
├── App/BilalApp.swift
├── Design/
│   ├── Theme.swift                 ← tokens, copy, bilal*Text() modifiers
│   ├── BilalEffects.swift          ← atmospheric bg, commitment planet, serif overlays, motion
│   └── MinaretShape.swift          ← Canvas minaret for commitment screen
├── Models/
│   ├── UserGoal.swift
│   ├── DayRecord.swift
│   └── AppSettings.swift
├── ViewModels/
│   ├── OnboardingViewModel.swift   ← 13-step flow
│   ├── OnboardingProgress.swift    ← 7-step form progress bar
│   ├── HomeViewModel.swift
│   └── StreakViewModel.swift
├── Views/
│   ├── Onboarding/
│   │   ├── OnboardingContainerView.swift
│   │   ├── SplashView.swift
│   │   ├── WelcomeView.swift         ← The Declaration
│   │   ├── DifferentiatorView.swift
│   │   ├── HonestQuestionView.swift
│   │   ├── PersonalizedResponseView.swift
│   │   ├── NameEntryView.swift
│   │   ├── GoalSelectView.swift
│   │   ├── StakesView.swift
│   │   ├── RulesView.swift
│   │   ├── TimeSetupView.swift
│   │   ├── StreakPreviewView.swift
│   │   ├── NotifSetupView.swift
│   │   ├── CommitmentComponents.swift   ← shared chrome + graphics (V1/V2/V3)
│   │   ├── CommitmentViewV1.swift        ← descending light
│   │   ├── CommitmentViewV2.swift        ← planet horizon (default)
│   │   ├── CommitmentViewV3.swift        ← beacon rays
│   │   ├── CommitmentView.swift          ← wrapper → V2 + edge vignette
│   │   └── OnboardingNavHeader.swift
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── CheckInRingView.swift
│   │   ├── PrayerDotsView.swift
│   │   ├── MilestoneView.swift
│   │   ├── WeeklyReviewView.swift
│   │   └── FirstTimeOverlayView.swift
│   ├── Streak/StreakGridView.swift
│   └── Settings/SettingsView.swift
├── Notifications/NotificationManager.swift
├── Services/
│   ├── PrayerTimeService.swift
│   ├── PrayerSchedule.swift
│   ├── MilestoneManager.swift
│   └── IslamicCalendarService.swift
└── BilalTests/
```

---

## Data models

```swift
// GoalType — the three commitments
enum GoalType: String, Codable, CaseIterable {
    case allFive     = "Pray all 5 on time"
    case fajrOnly    = "Pray Fajr on time"
    case quranDaily  = "Read Quran daily"
}

// MissedLevel — captured in onboarding, used for personalized copy
enum MissedLevel: String, Codable {
    case none    = "None. I pray consistently."
    case few     = "A few. Life got in the way."
    case most    = "Most of them."
    case all     = "All of them."
}

// PrayerSlot — the 5 daily prayers
enum PrayerSlot: String, CaseIterable {
    case fajr    = "F"
    case dhuhr   = "D"
    case asr     = "A"
    case maghrib = "M"
    case isha    = "I"
}

// UserGoal — SwiftData model
@Model class UserGoal {
    var goalType: GoalType
    var startDate: Date
    var userName: String
    var missedLevel: MissedLevel
    var fajrTime: Date
    var notificationWindowMinutes: Int  // default 20
}

// DayRecord — one entry per calendar day
@Model class DayRecord {
    var date: Date           // always normalized to midnight
    var completed: Bool
    var completedAt: Date?
    var prayersCompleted: [String]  // which prayer slots checked in
}

// AppSettings — global flags
@Model class AppSettings {
    var onboardingCompleted: Bool
    var notificationsEnabled: Bool
}
```

---

## Onboarding flow — 13 screens in exact order

Managed by `OnboardingViewModel` + `OnboardingContainerView`. Progressive commitment before notifications.

| # | Screen | Purpose |
|---|--------|---------|
| 1 | SplashView | Full dawn grain. Logo + delayed "Tap to begin" pulse (2s). |
| 2 | WelcomeView | The Declaration — serif lines, auto-reveal. |
| 3 | DifferentiatorView | Three contrast statements vs generic apps. Auto-advance. |
| 4 | HonestQuestionView | Missed-prayer pills. Stores `missedLevel`. |
| 5 | PersonalizedResponseView | Bridge echo + serif response from missed level. Auto-advance. |
| 6 | NameEntryView | Name capture. Stores `userName`. |
| 7 | GoalSelectView | Goal pills with white fill animation. Stores `goalType`. |
| 8 | StakesView | Goal-specific confrontation chunks. Tap-to-continue. |
| 9 | RulesView | Contract rules. "I accept this." |
| 10 | TimeSetupView | Fajr/Quran time picker. Stores `fajrTime`. |
| 11 | StreakPreviewView | Animated 91-cell grid preview. |
| 12 | NotifSetupView | Notification permission — always advances to commitment; denied state handled on Home |
| 13 | CommitmentView | Wraps `CommitmentViewV2` (planet horizon, default) + edge vignette. V1 (descending light) / V3 (beacon rays) preserved as alternates. "Setting the call…" → "Ready." Auto-advances to Home in 2.65s. No back nav. |

**Form progress bar** (7 steps): Honest Question → Name → Goal → Rules → Time → Streak Preview → Notifications. Implemented in `OnboardingProgress` + `OnboardingFormHeader`.

---

## Home screen

**One hero per screen:** during an active check-in window, the ring + countdown dominate. Commitment card collapses to a dim date line; streak and 90-day grid recede (opacity + compact streak number).

### Layout top to bottom:
1. Wordmark: `[NAME]'S BILAL` — caption, settings gear (44pt target)
2. **Idle:** Commitment card (goal + date on elevated surface). **Focus:** date line only at 55% opacity
3. Check-in ring — 140pt, pulses during active window, scales 1.02× in focus mode
4. Countdown — urgency tiers via opacity/size (`HomeCountdownUrgency`). Missed state: "Window closed."
5. Prayer dots row (5-pill goal only)
6. Separator → streak number + label (demoted during focus)
7. PAST 90 DAYS + streak grid (demoted during focus)

### Retention overlays (HomeView)
- **MilestoneView** — streak milestones (7, 30, …) via `MilestoneManager`
- **WeeklyReviewView** — Sunday sheet via `WeeklyReviewStorage`
- **FirstTimeOverlayView** — one-time ring/dots/grid tutorial
- **Islamic check-in message** — Friday/Ramadan via `IslamicCalendarService`

### Home arrival animation
Staggered reveal on first launch (`bilal.hasPlayedHomeArrival`). Respects Reduce Motion.

---

## Notification system — two-phase, build with the most care

This is the core product. Read this carefully.

### Phase 1 — Prayer time trigger
One notification fires exactly at prayer time. Title: "Bilal". Body uses prayer name: "It's time for Asr." Sound: default (adhan audio in v1.2). interruptionLevel: `.timeSensitive`. This is the call.

### Phase 2 — Accountability escalation
If no check-in within `notificationWindowMinutes` (default 20), escalation begins. Schedule 64 notifications staggered every 5 minutes. iOS hard limit is 64 pending per app — 64 × 5min = 5.3 hours of coverage. Use `BGAppRefreshTask` to refill if needed.

Escalation notifications:
```
title:              "Bilal"
interruptionLevel:  .timeSensitive
sound:              .default
body — rotate exactly through these four:
  "Still waiting."
  "You said you were serious."
  "Your streak is watching."
  "This isn't going away."
```

### Check-in clears everything
```swift
UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
UNUserNotificationCenter.current().removeAllDeliveredNotifications()
```

### Goal-specific behavior
- `.allFive` — all 5 prayer triggers active, 20-minute window each
- `.fajrOnly` — Fajr trigger only, 15-minute window (Fajr time is short)
- `.quranDaily` — one daily trigger at user's chosen time, escalation until midnight

---

## Prayer time service

Use the Aladhan API. Free, no API key required.

```
Endpoint: https://api.aladhan.com/v1/timings/{timestamp}
Params:   latitude, longitude, method (2 = ISNA, good default for North America)
Returns:  Fajr, Dhuhr, Asr, Maghrib, Isha times as HH:mm strings
```

Fetch once daily. Cache in UserDefaults. Refresh on app foreground if cached date is not today. Request location permission with purpose string: "Bilal uses your location to calculate accurate prayer times."

---

## Copywriting rules — follow in every file

The copy in this app is as important as the UI. Violating these rules breaks the product.

- Short sentences. Always.
- Never use the word "reminder." This app does not remind. It calls.
- Never use exclamation marks anywhere in the app.
- Never say "great job", "well done", "amazing", or any congratulatory filler.
- When the user checks in the only response is the ring filling and notifications clearing. No celebration. No confetti. No "You did it." The act is its own reward.
- Speak to the user like they already know what they need to do. The app is not teaching them. It is holding them.
- The app name is always "Bilal" — never "the app", never "we", never "your assistant."
- Buttons are actions not labels. "This is my commitment." not "Submit." "I'm ready." not "Continue."

---

## App Store copy — for reference

**Name:** Bilal — Prayer Accountability

**Subtitle:** The call doesn't stop.

**Description:**
Bilal ibn Rabah was the first to make the call to prayer. He never missed.

This app does what Bilal did. It calls you to prayer and does not stop until you answer.

Pick one commitment. Pray all five. Pray Fajr. Read Quran daily. The app notifies you at the right time. If you don't check in, it keeps going. Your streak tracks every day — done or missed. No gray area.

Built for Muslims who are serious. If you plan to turn off the notifications, this app is not for you.

**Keywords:** prayer, salah, fajr, muslim, accountability, streak, quran, islamic, reminder, consistency

---

## How to work with me

These are the rules for every Claude Code session:

1. Read CONTEXT.md completely before writing anything.
2. Read any existing file before editing it. Never overwrite without reading first.
3. Build one file at a time. Show the complete file. Ask "Ready for the next file?" and wait.
4. Every value — color, size, spacing, duration — references Theme.swift. Nothing inline ever.
5. Every View has a `#Preview` block.
6. Never truncate. Never use "// ... rest of code". Show everything.
7. If something in CONTEXT.md conflicts with what you think is best practice, follow CONTEXT.md and flag the conflict to me. Do not silently make a different decision.
8. When Xcode throws a build error, read the error completely before fixing it. Do not guess.
9. If a task requires more than one file change, list all the files you need to touch before touching any of them.
10. This is a production app going to the App Store. Write production quality code. No TODOs. No placeholder UI. No "you can add this later."

---

## Current build status

Updated June 2026 — MVP feature-complete. Onboarding redesign + retention system complete.

```
Theme.swift                         [x] complete — tokens, commitment planet, horizon glow
BilalApp.swift                      [x] complete
Models/UserGoal.swift               [x] complete
Models/DayRecord.swift              [x] complete
Models/AppSettings.swift            [x] complete
ViewModels/OnboardingViewModel      [x] complete — always advances to commitment after notif prompt
ViewModels/HomeViewModel            [x] complete — missed state + countdown urgency
ViewModels/StreakViewModel          [x] complete
Views/Onboarding/SplashView         [x] complete — grain + tap affordance
Views/Onboarding/WelcomeView        [x] complete — The Declaration
Views/Onboarding/DifferentiatorView [x] complete — three contrast statements
Views/Onboarding/HonestQuestion     [x] complete
Views/Onboarding/Personalized       [x] complete
Views/Onboarding/NameEntry          [x] complete
Views/Onboarding/GoalSelect         [x] complete
Views/Onboarding/StakesView         [x] complete — goal-specific confrontation
Views/Onboarding/RulesView          [x] complete — contract + I accept this
Views/Onboarding/TimeSetup          [x] complete — custom scroll wheels + a11y
Views/Onboarding/StreakPreview      [x] complete
Views/Onboarding/NotifSetup         [x] complete — single Allow CTA; denied handled on Home
Views/Onboarding/Commitment         [x] complete — planet + minaret + 2.65s + Reduce Motion
Views/Onboarding/Container          [x] complete — full 13-screen flow
Views/Home/CheckInRingView          [x] complete — VoiceOver + missed state
Views/Home/PrayerDotsView           [x] complete — pill layout + a11y
Views/Home/StreakGridView           [x] complete — empty-state serif copy
Views/Home/HomeView                 [x] complete — Fajr horizon glow + retention overlays
Views/Home/MilestoneView            [x] complete — horizon glow + per-day commitment graphic (7/21/40) + Day 100 copy + vignette
Views/Home/WeeklyReviewView         [x] complete — Sunday weekly review sheet
Views/Home/FirstTimeOverlayView     [x] complete — one-time home tutorial
Views/Settings/SettingsView         [x] complete — grouped cards + grain 12%
Notifications/NotificationManager   [x] complete — two-phase escalation
Services/PrayerTimeService          [x] complete
Services/MilestoneManager           [x] complete — streak milestone evaluation
Services/IslamicCalendarService     [x] complete — Friday/Ramadan check-in messages
Services/PrayerSchedule             [x] complete — open check-in window detection
BilalTests                          [x] streak, notification, commitment timing tests
ViewModels/OnboardingProgress       [x] complete — 7-step unified progress bar
Views/Onboarding/OnboardingNavHeader [x] complete — nav + OnboardingFormHeader
Design/BilalEffects.swift           [x] complete — BilalEmotionalGrain, BilalHorizonGlow (legacy commitment planet orphaned)
Design/MinaretShape.swift           [x] complete — Canvas minaret icon
Views/Onboarding/CommitmentComponents [x] complete — shared chrome + reusable graphics (V1/V2/V3)
Views/Onboarding/CommitmentViewV1/2/3 [x] complete — descending light / planet horizon / beacon rays
```

**Recent session work (June 2026):**
- **Commitment screen versions** — Built V1 (descending light), V2 (planet horizon, default), V3 (beacon rays) on shared `CommitmentComponents`; `CommitmentView` wraps V2. Centered 36pt two-tone serif headline, tokenized 2.65s sequence, Reduce Motion, no interaction.
- **Design language propagation** — Reused the commitment graphics across PersonalizedResponse (descending light 30% + two-tone headline), Stakes (center glow), Welcome (headline match + 4% grain), Splash (star-point glow 20%), Milestones (day 7 light / day 21 beacon / day 40 amber planet).
- **Edge vignette** — `.bilalEdgeVignette()` on PersonalizedResponse, Stakes, all Milestones, CommitmentView.
- **Grain tokens** — `atmosphericGrainOpacity` (5%, commitment family) vs `emotionalScreenGrainOpacity` (4%, other emotional screens); legacy `commitmentGrainOpacity` (5.5%) retained.

**Prior work:** Onboarding redesign (13 screens); retention system (milestones, weekly review, tutorial, Islamic calendar, missed state, countdown urgency); personalization loop + stakes intro.

**Not in MVP:** Widgets (v1.1), Adhan audio (v1.2), change-commitment flow in Settings.

---

## Opening prompt for every Claude Code session

Start every new session by saying:

"Read CONTEXT.md completely. Then read the build status section and tell me which files are complete and which we are working on next. Do not write any code until you have confirmed your understanding of the current state."
