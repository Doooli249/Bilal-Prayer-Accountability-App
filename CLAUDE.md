# CLAUDE.md — Bilal Project Guide

Read `CONTEXT.md` completely before any code changes. It is the product bible.

---

## Design Context

### Users

Practicing Muslims aged 18–35 who already believe in prayer but struggle with consistency. They are not beginners — they do not need to be taught how to pray. They need pressure, not motivation.

**Context of use:** Prayer windows, often early morning or between life obligations. The phone appears at the moment of decision: pray now or delay. The app’s job is to remove the escape hatch.

**Job to be done:** Hold the user to a commitment they explicitly made. Notify until they check in. Record permanently. No resets, no apologies.

**North star:** Users who complete their goal for 7 consecutive days.

---

### Brand Personality

**Three words:** Accountable · Direct · Permanent

**Voice:** Speaks like a mirror, not a cheerleader. No “Great job!” No gamified fluff. Copy is short, declarative, and specific. Bilal ibn Rabah is the north star — the muezzin who never stopped calling.

**Emotional arc:**
- **Onboarding:** Confrontational and progressive-commitment (Declaration → Differentiator → Stakes → Rules contract). CalAI-style investment loop: each answer and acceptance increases sunk cost before notifications.
- **Home & daily use:** Mirror tone — neutral, factual, non-judgmental (“Missed”, “Window closed.”) while still holding the line. Milestones and weekly review can be firm but earned, not celebratory confetti.
- **Never:** Soft wellness app, fitness streak dopamine, or generic SaaS optimism.

---

### Aesthetic Direction

**Visual tone:** Notion’s typographic restraint + Opal’s dark accountability seriousness. Utilitarian, honest, monochrome. The dawn grain texture is the single atmospheric signature — subtle on daily screens (Home ~20%, onboarding confrontation screens ~5.5%), full on Splash.

**Theme:** Dark only. Pure black `#000000` backgrounds. Zero color rule — black, white, and gray scale only. The one exception is the commitment loading bar gradient (`#444` → `#FFFFFF`).

**Typography (canonical — overrides stale CONTEXT.md “SF Pro only” note):**
- **Display / emotional copy:** New York serif (`Font.Design.serif`) — headlines, milestones, stakes, personalized responses, streak numbers
- **Body / interaction:** SF Pro system sans (`Font.Design.default`) — pills, CTAs, captions, countdowns, settings, nav labels

**References:** Notion (clean hierarchy, left-aligned type, no decorative chrome), Opal (dark accountability product, single-purpose hero action).

**Anti-references:**
- Generic AI/SaaS — purple/cyan gradients, glassmorphism, glowing accents, hero metric dashboards, identical card grids
- Muslim utility apps — feature bloat, colorful prayer widgets, qibla clutter
- Wellness/fitness streak apps — confetti, green success states, “You’re crushing it!”

**Signature elements:**
- Check-in ring (primary action, pulses during active window)
- GitHub-style streak grid (permanent record, no reset)
- White capsule CTAs on black (only filled interactive color)
- Dawn texture via `BilalAtmosphericBackground` — never hardcode opacity in views

---

### Design Principles

1. **Accountability over comfort.** Every screen should make the commitment feel real. Onboarding earns the right to ask for notifications; Home enforces without nagging copy.

2. **Theme.swift is law.** Colors, spacing, motion, copy, and texture opacities live in `Theme.swift` / `Theme.Copy`. No inline hex in views. No one-off animation durations.

3. **One hero per screen.** Home hierarchy: ring + countdown win during active prayer window; streak demotes when check-in is live. Onboarding: one focal element per step (Declaration lines, Differentiator statement, Stakes text block).

4. **Monochrome communicates state.** Urgency through opacity, size, and motion — not color. Active countdown: white at 70%. Missed ring: 30% opacity. Distant countdown: `#444`. No green/red success/failure.

5. **Progressive commitment in onboarding.** Long flow is intentional. Auto-advance presentations (Differentiator), confrontation pauses (Stakes tap-to-continue), contract language (“I accept this.”), and personalized name/goal feed-back loops increase investment before the system permission ask.

6. **Accessibility is part of the aesthetic.** Dynamic Type via scaled modifiers, 44pt touch targets, VoiceOver labels on ring and pills, Reduce Motion branches on all staged reveals. Contrast targets ~4.5:1 minimum on grain backgrounds.

7. **Permanent record is a feature.** Missed days stay visible. Streak grid does not lie. Copy and UI should reinforce that this is the point — not a bug to apologize for.

---

### Implementation Notes for AI Sessions

| Area | Source of truth |
|------|-----------------|
| Product scope & copy voice | `CONTEXT.md` |
| Tokens, modifiers, texture | `Bilal/Bilal/Design/Theme.swift` |
| Atmospheric background | `Bilal/Bilal/Design/BilalEffects.swift` |
| Onboarding flow (13 screens) | `OnboardingViewModel` + `OnboardingContainerView` |
| Build status | `CONTEXT.md` → Current build status |

When `CONTEXT.md` and `Theme.swift` disagree (e.g. typography), **follow `Theme.swift` and update CONTEXT.md**.

---

### Quick Copy Rules

- CTAs are specific: “Show me how”, “That’s what I need”, “I accept this.” — never generic “Continue” on contract moments
- No AI slop: “embark on your journey”, “crush your goals”, “we’re here for you”
- Personalized strings must pass `Theme.Copy.isValidPersonalizedName(_:)` before rendering user names in wordmarks
