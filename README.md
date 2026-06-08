# Bilal

**The call doesn't stop until you answer.**

Bilal is an iOS prayer accountability app — not a prayer-times widget, not a qibla compass, not another Muslim utility with twelve features you'll never open. One job: you made a commitment, and this app holds you to it.

Named after **Bilal ibn Rabah** — the freed slave who became Islam's first muezzin and never stopped calling the ummah to Fajr. This app does what he did. It calls. You check in. The record stays.

---

## The problem (honestly)

You already know how to pray. You already believe you should. What you don't have at 5:47 AM is a polite reminder that lets you swipe away and forget.

Bilal removes the escape hatch.

- Notifications at prayer time — and they **keep going** until you check in
- A permanent streak grid — missed days **stay visible**
- No resets. No "start fresh." No confetti when you finally show up

Accountable · Direct · Permanent.

---

## How it works

```
Prayer window opens
        ↓
Bilal notifies you
        ↓
You pray (or you don't)
        ↓
You check in — or the notifications continue
        ↓
Your record updates forever
```

**Three commitment types:**

| Goal | What you're signing up for |
|------|---------------------------|
| Pray all 5 on time | Every prayer window. Miss it and it's gone. |
| Pray Fajr on time | Fajr ends when the sun rises. No makeup. |
| Read Quran daily | A page a day is 365 pages a year. Zero is silence. |

**Home screen hierarchy:** When a prayer window is live, the check-in ring and countdown win. Everything else steps back. Monochrome urgency — opacity and motion, not green checkmarks and red shame badges.

---

## Onboarding (13 screens, intentional)

This is not a three-tap signup. Every screen increases investment before the notification permission ask.

1. **Splash** — dawn grain, minaret, wordmark
2. **Welcome** — The Declaration (*"Bilal never missed. Neither will you."*)
3. **Differentiator** — what makes this different from every other app you deleted
4. **Honest Question** — how many prayers did you miss last week?
5. **Personalized Response** — the app mirrors your answer back
6. **Name Entry** — silent keyboard; your name *is* the interface
7. **Goal Select** — pick one commitment. This is the only one.
8. **Stakes** — confrontation. Tap to continue when you're ready.
9. **Rules** — the contract. *"I accept this."*
10. **Time Setup** — Fajr time, custom scroll wheel
11. **Streak Preview** — GitHub-style grid preview
12. **Notification Setup** — *"Without notifications, Bilal can't work."*
13. **Commitment** — loading ritual, planet horizon, auto-advance to Home

Progress bar tracks steps 4–12 (7 form steps). Splash, Welcome, Stakes, and Commitment sit outside the bar on purpose.

---

## Design

Pure black `#000000`. White type. Gray scale for hierarchy. That's almost everything.

**The one exception:** warm amber on the commitment planet horizon, Fajr home glow, and milestone overlays. Dawn, not decoration.

**Typography — two fonts, on purpose:**

| Role | Font | Used for |
|------|------|----------|
| Emotional | New York serif | Headlines, stakes, milestones, streak numbers, commitment copy |
| Functional | SF Pro | Buttons, pills, dates, countdowns, settings, metadata |

All tokens live in `Theme.swift`. Views call `bilal*Text()` modifiers — no inline hex, no one-off font sizes.

**Signature elements:**

- Check-in ring (pulses during active window)
- GitHub-style streak grid (permanent, honest)
- White capsule CTAs on black
- Dawn grain via `BilalAtmosphericBackground` — opacity varies by screen role, never hardcoded in views

**Commitment screen** ships three atmospheric treatments (previews in `CommitmentView.swift`):

- **V1** — descending light + star point
- **V2** — planet horizon *(production default)*
- **V3** — beacon rays + minaret

---

## Tech stack

No third-party dependencies. Native all the way.

| Layer | Choice |
|-------|--------|
| Language | Swift 5.9+ |
| UI | SwiftUI 100% |
| Persistence | SwiftData |
| Notifications | `UNUserNotificationCenter` |
| Prayer times | [Aladhan API](https://aladhan.com/prayer-times-api) |
| Location | CoreLocation |
| Architecture | MVVM |
| Tests | Swift Testing (`BilalTests`) |

**Minimum deployment:** iOS 18.1 (Xcode project current target)

---

## Getting started

### Requirements

- macOS with **Xcode 16+**
- iOS Simulator or physical iPhone

### Run

```bash
git clone https://github.com/Doooli249/Bilal-Prayer-Accountability-App.git
cd Bilal-Prayer-Accountability-App
open Bilal/Bilal.xcodeproj
```

In Xcode: select an iPhone simulator → **⌘R**.

First launch goes through onboarding. To see Splash again: delete the app from the simulator and re-run.

### Previews

Open any view with a `#Preview` macro and enable Canvas (**⌥⌘↩**).

Good starting points:

- `Views/Onboarding/CommitmentView.swift` — all three commitment variants
- `Views/Onboarding/SplashView.swift` — brand moment
- `Design/Theme.swift` — typography + token preview
- `Design/MinaretShape.swift` — Canvas minaret

### Tests

```bash
cd Bilal
xcodebuild -scheme Bilal -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:BilalTests
```

---

## Project structure

```
Bilal-Prayer-Accountability-App/
├── README.md                 ← you are here
├── CONTEXT.md                ← product bible (read before coding)
├── CLAUDE.md                 ← design + AI session guide
├── Bilal/
│   ├── Bilal.xcodeproj
│   ├── Bilal/
│   │   ├── App/              ← @main entry
│   │   ├── Design/           ← Theme.swift, BilalEffects, MinaretShape
│   │   ├── Models/           ← UserGoal, DayRecord, AppSettings
│   │   ├── ViewModels/
│   │   ├── Views/
│   │   │   ├── Onboarding/   ← 13-screen flow
│   │   │   ├── Home/         ← ring, grid, milestones
│   │   │   ├── Settings/
│   │   │   └── Streak/
│   │   ├── Services/
│   │   └── Notifications/
│   ├── BilalTests/
│   └── BilalUITests/
```

**Source of truth for tokens and copy:** `Bilal/Bilal/Design/Theme.swift`

---

## Roadmap

| Version | Feature |
|---------|---------|
| **MVP (now)** | Onboarding, prayer-aware notifications, check-in ring, streak grid, milestones, weekly review |
| **v1.1** | Home Screen widgets |
| **v1.2** | Adhan audio |

---

## Voice & copy rules (for contributors)

- Speak like a **mirror**, not a cheerleader
- No *"Great job!"* — no *"You're crushing it!"*
- CTAs are specific: *"I accept this."* not *"Continue"*
- Missed days are **data**, not bugs to apologize for
- If you're adding color beyond black/white/gray, you probably need a design review

---

## License

TBD.

---

## Acknowledgments

Built for Muslims who already believe — and need something that doesn't let them lie to themselves.

*Bilal ibn Rabah never missed the call. Neither will you.*
