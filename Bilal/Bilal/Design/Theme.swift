import SwiftUI

// MARK: - Theme

/// Single source of truth for Bilal. Colors, typography, spacing, motion, and copy.
enum Theme {

    // MARK: - Colors

    enum Colors {
        static let background = Color(hex: 0x000000)
        static let surface = Color(hex: 0x0F0F0F)
        static let surfaceAlt = Color(hex: 0x111111)
        static let surfaceElevated = Color(hex: 0x0A0A0A)
        static let border = Color(hex: 0x1E1E1E)
        static let pillBorderUnselected = Color(hex: 0x262626)
        static let pillSelectedFill = buttonPrimaryBackground
        static let pillSelectedStroke = buttonPrimaryBackground
        static let progressBarFill = progressGradientEnd
        static let progressBarTrack = borderElevated
        static let borderElevated = Color(hex: 0x1A1A1A)
        static let borderFaint = Color(hex: 0x2A2A2A)
        static let homeSeparator = Color(hex: 0x111111)
        static let homeTimeContext = Color(hex: 0x555555)
        static let streakGridEmpty = Color(hex: 0x111111)
        static let streakGridEmptyLabel = Color(hex: 0x2A2A2A)

        static let textPrimary = Color(hex: 0xFFFFFF)
        static let textSecondary = Color(hex: 0x666666)
        static let textTertiary = Color(hex: 0x3A3A3A)
        static let textDisabled = Color(hex: 0x444444)
        static let splashSubtitle = Color(hex: 0x666666)
        static let homeLabel = Color(hex: 0x666666)

        static let preDawnGlow = Color(red: 255 / 255, green: 210 / 255, blue: 120 / 255)
        /// Warm amber horizon — commitment, Fajr home, milestones only.
        static let horizonGlowWarm = Color(red: 0.8, green: 0.45, blue: 0.1)
        static let horizonGlowDeep = Color(red: 0.6, green: 0.3, blue: 0.05)
        static let streakEmptySecondary = Color(hex: 0x282828)

        static let commitmentPlanetBody = Color(hex: 0x050505)
        /// Second line of the two-tone commitment headline ("Neither will you.").
        /// Updated to match approved mockup — previously #4A4A4A.
        static let commitmentSecondaryGray = Color(hex: 0x888888)
        static let commitmentLoadingReady = Color(hex: 0x777777)
        /// Warm atmospheric glow above the V2 planet rim.
        static let commitmentPlanetGlowWarm = Color(red: 0.85, green: 0.65, blue: 0.35)
        /// Day 40 milestone — warm amber atmospheric rim (vs. pure white on commitment V2).
        static let commitmentPlanetRimAmber = Color(red: 0.9, green: 0.7, blue: 0.45)
        static let planetRimWarm = Color(red: 0.85, green: 0.52, blue: 0.18)
        static let planetRimBright = Color(red: 0.9, green: 0.58, blue: 0.2)
        static let planetSkyGlowNear = Color(red: 0.75, green: 0.38, blue: 0.08)
        static let planetSkyGlowFar = Color(red: 0.65, green: 0.3, blue: 0.05)

        static let buttonPrimaryBackground = Color.white
        static let buttonPrimaryForeground = Color.black
        static let buttonDisabledBackground = Color(hex: 0x1A1A1A)
        static let buttonDisabledForeground = Color(hex: 0x444444)

        static let prayerDotPending = Color(hex: 0x1A1A1A)
        static let completed = Color(hex: 0xFFFFFF)
        static let missed = Color(hex: 0x1A1A1A)

        static let progressGradientStart = Color(hex: 0x444444)
        static let progressGradientEnd = Color(hex: 0xFFFFFF)

        static let surfaceInput = Color(hex: 0x0D0D0D)
        static let surfaceHighlight = Color(hex: 0x161616)
        static let borderInput = Color(hex: 0x1C1C1C)
        static let borderInputFocused = Color(hex: 0x2A2A2A)
        static let textInactive = Color(hex: 0x333333)
        static let textMuted = Color(hex: 0x888888)
        static let textWheelNear = Color(hex: 0x444444)
        static let textWheelFar = Color(hex: 0x222222)
        static let settingsWatermark = Color(hex: 0x2A2A2A)
        static let toggleTrack = Color(hex: 0x2A2A2A)

        static let prayerPillBackground = surfaceAlt
        static let prayerPillBorder = borderInput
        static let prayerPillActiveBackground = surfaceHighlight
        static let prayerPillActiveBorder = textInactive
        static let prayerPillDot = borderInput
    }

    // MARK: - Links

    enum Links {
        static let systemSettings = URL(string: "app-settings:")!
    }

    // MARK: - Typography

    enum Typography {
        static let heroSize: CGFloat = 56
        static let titleSize: CGFloat = 36
        static let headingSize: CGFloat = 26
        static let bodySize: CGFloat = 15
        static let captionSize: CGFloat = 11
        static let subSize: CGFloat = 14
        static let nameInputSize: CGFloat = 28
        static let nameEntryTitleSize: CGFloat = 28
        static let nameEntryDisplaySize: CGFloat = 62
        static let nameEntryCaptionSize: CGFloat = 10
        static let nameEntryContinueSize: CGFloat = 16
        static let welcomeDeclarationSize: CGFloat = 32
        static let welcomeAccountabilitySize: CGFloat = 10
        static let welcomeAccountabilityTracking: CGFloat = 0.15
        static let differentiatorComparisonSize: CGFloat = 14
        static let differentiatorClaimSize: CGFloat = 24
        static let stakesPrimarySize: CGFloat = 28
        static let stakesSecondarySize: CGFloat = 24
        static let stakesTapHintSize: CGFloat = 12
        static let rulesRuleSize: CGFloat = 17
        static let rulesDeclarationSize: CGFloat = 13
        static let personalizedResponseSize: CGFloat = 24
        static let streakNumberSize: CGFloat = 42
        static let homeGoalSize: CGFloat = 28
        static let homeDateSize: CGFloat = 13
        static let homeTimeContextSize: CGFloat = 12
        static let homeCountdownActiveSize: CGFloat = 14
        static let homeStreakCompactSize: CGFloat = 28
        static let settingsMetaSize: CGFloat = 12
        static let prayerDotLabelSize: CGFloat = 10
        static let notifFooterSize: CGFloat = 13
        static let notifFooterTracking: CGFloat = 0
        static let timePickerCenterSize: CGFloat = 28
        static let timePickerNearSize: CGFloat = 22
        static let timePickerFarSize: CGFloat = 18
        static let timePickerColonSize: CGFloat = 24
        static let timePickerLabelTracking: CGFloat = 0.18
        static let onboardingNavChevronSize: CGFloat = 17
        static let splashAppNameSize: CGFloat = 52
        static let overlaySerifSecondarySize: CGFloat = 18
        static let overlaySerifBodySize: CGFloat = 20
        static let weeklyReviewTitleSize: CGFloat = 22
        static let tutorialCalloutPrimarySize: CGFloat = 22
        static let settingsIconSize: CGFloat = 16
        static let streakEmptySerifSize: CGFloat = 13
        static let milestoneHundredPersonalSize: CGFloat = 10
        static let milestoneHundredPersonalTracking: CGFloat = 2.5
        static let streakEmptyFooterTracking: CGFloat = 0.3
        // Updated to match approved mockup — previously 40pt.
        static let commitmentHeadlineSize: CGFloat = 36
        static let commitmentLoadingSize: CGFloat = 13
        /// Two-tone headline on PersonalizedResponse — smaller than the commitment hero.
        static let personalizedHeadlineSize: CGFloat = 30

        static let heroWeight = Font.Weight.black
        static let titleWeight = Font.Weight.bold
        static let headingWeight = Font.Weight.bold
        static let bodyWeight = Font.Weight.regular
        static let captionWeight = Font.Weight.regular
        static let semiboldWeight = Font.Weight.semibold

        static let heroTracking: CGFloat = -3
        static let titleTracking: CGFloat = -1
        static let headingTracking: CGFloat = -0.5
        static let bodyTracking: CGFloat = 0
        static let captionTracking: CGFloat = 0.1
        static let personalizedResponseTracking: CGFloat = -0.5
        static let nameInputTracking: CGFloat = -0.5
        static let nameEntryCaptionTracking: CGFloat = 0.1
        static let streakNumberTracking: CGFloat = -0.5

        /// New York — activated via `Font.Design.serif` on display / emotional styles.
        static let displayDesign: Font.Design = .serif
        /// SF Pro — default system sans for labels, buttons, metadata, and controls.
        static let bodyDesign: Font.Design = .default

        // Two-font system (mockup law):
        // Serif  → onboarding headlines, commitment, milestones, streak numbers,
        //           home goal, stakes, rules title, name entry, splash wordmark.
        // Sans   → buttons, captions, pills, dates, countdown, nav, grid labels,
        //           progress text, contract rule items, metadata.
    }

    // MARK: - Spacing

    enum Spacing {
        static let screenPadding: CGFloat = 24
        static let screenPaddingHorizontal: CGFloat = 24
        static let screenHorizontal: CGFloat = 24
        static let screenPaddingVertical: CGFloat = 60
        static let sectionGap: CGFloat = 28
        static let itemGap: CGFloat = 9
        static let pillHeight: CGFloat = 50
        static let ctaHeight: CGFloat = 52
        static let pillListGap: CGFloat = 10
        static let onboardingTitleTop: CGFloat = 88
        static let onboardingNavHeight: CGFloat = 44
        static let onboardingCTABottom: CGFloat = 38
        static let goalTitleSectionGap: CGFloat = 30
        static let timePickerCardPadding: CGFloat = 20
        static let timePickerCardGap: CGFloat = 16
        static let timePickerHighlightInset: CGFloat = 20
        static let timePickerSectionGap: CGFloat = 18
        static let timePickerTitleToCard: CGFloat = 30
        static let timePickerCaptionTop: CGFloat = 14
        static let timePickerRowHeight: CGFloat = 44
        static let timePickerVisibleRows: Int = 5
        static let periodToggleGap: CGFloat = 20
        static let progressBarInsetTop: CGFloat = 12
        static let progressBarInsetBottom: CGFloat = 20
        static let progressBarTop: CGFloat = 54
        static let progressBarHeight: CGFloat = 3
        static let commitmentTopMinSpacer: CGFloat = 80
        static let commitmentMinaretToHeadline: CGFloat = 28
        static let commitmentHeadlineLineGap: CGFloat = 2
        static let commitmentHorizontalPadding: CGFloat = 28
        static let commitmentLoadingSectionGap: CGFloat = 10
        static let commitmentLoadingRowGap: CGFloat = 10
        static let commitmentBottomPadding: CGFloat = 52
        static let goalSectionTop: CGFloat = 24
        static let nameSectionTop: CGFloat = 88
        static let nameFieldGap: CGFloat = 42
        static let nameEntryTopPadding: CGFloat = 80
        static let nameEntryCaptionGap: CGFloat = 16
        static let personalizedBridgeGap: CGFloat = 20
        static let nameEntryContinueHeight: CGFloat = 56
        static let splashBottomPadding: CGFloat = 36
        static let welcomeDeclarationLeading: CGFloat = 28
        static let welcomeDeclarationLineGap: CGFloat = 4
        static let welcomeAccountabilityTop: CGFloat = 20
        static let welcomeContentToCTA: CGFloat = 40
        static let welcomeCTABottom: CGFloat = 32
        static let differentiatorStatementGap: CGFloat = 12
        static let differentiatorProgressBottom: CGFloat = 32
        static let differentiatorCTABottom: CGFloat = 16
        static let stakesHorizontalPadding: CGFloat = 32
        static let stakesChunkGap: CGFloat = 20
        static let stakesTapHintBottom: CGFloat = 32
        static let rulesContentTop: CGFloat = 32
        static let rulesTitleToRules: CGFloat = 28
        static let rulesListGap: CGFloat = 16
        static let rulesDeclarationTop: CGFloat = 32
        static let splashTapHintTop: CGFloat = 28
        static let splashLogoToWordmark: CGFloat = 18
        static let splashWordmarkToSubtitle: CGFloat = 8
        static let splashSubtitleToTapHint: CGFloat = 16
        static let splashContentOffset: CGFloat = -20
        static let homeWordmarkTop: CGFloat = 32
        static let homeWordmarkBottom: CGFloat = 28
        static let homeGoalToDate: CGFloat = 6
        static let homeCommitmentCardPadding: CGFloat = 16
        static let homeCommitmentToRingIdle: CGFloat = 24
        static let homeCommitmentToRingFocus: CGFloat = 12
        static let homeRingZoneTopSpacerIdle: CGFloat = 8
        static let homeRingZoneTopSpacerFocus: CGFloat = 20
        static let homeSectionToDots: CGFloat = 20
        static let homeDotsToRing: CGFloat = 32
        static let homeRingToCountdown: CGFloat = 16
        static let homeCountdownToStreak: CGFloat = 32
        static let homeStreakLabelGap: CGFloat = 4
        static let homeStreakToGridLabel: CGFloat = 32
        static let homeStreakSeparatorPaddingIdle: CGFloat = 24
        static let homeStreakSeparatorPaddingFocus: CGFloat = 16
        static let homeGridLabelToGrid: CGFloat = 12
        static let homeBottomPadding: CGFloat = 16
        static let overlayMessageGap: CGFloat = 10
        static let overlayMessageGapLarge: CGFloat = 16
        static let milestoneHundredFooterGap: CGFloat = 24
        static let streakEmptyHeaderGap: CGFloat = 8
        static let streakEmptyHeaderBottom: CGFloat = 16
        static let streakEmptyFooterTop: CGFloat = 12
        static let settingsRowHorizontal: CGFloat = 16
        static let settingsRowHeight: CGFloat = 52
        static let settingsCardDividerInset: CGFloat = 16
        static let settingsTitleTop: CGFloat = 20
        static let settingsAboutSectionGap: CGFloat = 12
        static let settingsCommitmentMetaBottom: CGFloat = 16
        static let settingsWindowPickerTitleTop: CGFloat = 28
        static let settingsWindowPickerTitleBottom: CGFloat = 20
        static let settingsWindowPickerRowVertical: CGFloat = 14
        static let weeklyReviewStackGap: CGFloat = 32
        static let weeklyReviewDayLabelGap: CGFloat = 6
        static let tutorialCalloutGap: CGFloat = 8
        static let prayerDotLabelGap: CGFloat = 6
        static let prayerDotRowGap: CGFloat = 20
        static let prayerPillRowGap: CGFloat = 8
        static let minTouchTarget: CGFloat = 44
    }

    // MARK: - Radius

    enum Radius {
        static let pill: CGFloat = 100
        static let card: CGFloat = 16
        static let settingsCard: CGFloat = 14
        static let timePickerHighlight: CGFloat = 8
        static let streakCell: CGFloat = 2
        static let progressBar: CGFloat = 1
    }

    // MARK: - Border

    enum Border {
        static let widthDefault: CGFloat = 1
        static let widthRing: CGFloat = 1.5
        static let todayRingWidth: CGFloat = 1
    }

    // MARK: - Layout

    enum Layout {
        static let ringDiameter: CGFloat = 140
        static let ringBorderWidth: CGFloat = 1.5
        static let ringPrayerNameSize: CGFloat = 22
        static let ringGlowRadius: CGFloat = 140
        static let ringActiveGlowOpacity: Double = 0.06
        static let ringIdleGlowOpacity: Double = 0.03
        static let ringFocusScale: CGFloat = 1.02
        static let homeCommitmentFocusOpacity: Double = 0.55
        static let homeStreakSectionFocusOpacity: Double = 0.55
        static let homeRecordSectionFocusOpacity: Double = 0.45
        static let checkmarkSize: CGFloat = 48
        static let prayerDotSize: CGFloat = 14
        static let prayerDotActiveSize: CGFloat = 16
        static let prayerDotActiveRingSize: CGFloat = 22
        static let prayerDotBorderWidth: CGFloat = 1
        static let streakCellSize: CGFloat = 7
        static let streakCellGap: CGFloat = 3
        static let streakGridColumns: Int = 13
        static let streakGridRows: Int = 7
        static let streakGridVisibleDays: Int = 90
        static let daysPerWeek: Int = 7
        static let weeklyReviewCellSize: CGFloat = 24
        static let weeklyReviewCellGap: CGFloat = 3
        static let milestoneDividerWidth: CGFloat = 40
        static let milestoneDividerHeight: CGFloat = 1
        static let milestoneHundredPersonalDividerWidth: CGFloat = 32
        static let milestoneHundredPersonalDividerHeight: CGFloat = 0.5
        static let commitmentGrainOpacity: Double = 0.055
        /// Dawn grain for the CommitmentView family only.
        static let atmosphericGrainOpacity: Double = 0.05
        /// Dawn grain for the other emotional atmospheric screens
        /// (Welcome, Splash, non-Day100 milestones). Intentionally lighter than commitment.
        static let emotionalScreenGrainOpacity: Double = 0.04
        /// Edge vignette darkening on all full-screen atmospheric text screens.
        static let vignetteOpacity: Double = 0.3
        /// Edge vignette radii as fractions of the screen width (GeometryReader-driven).
        static let vignetteInnerRadiusScale: CGFloat = 0.4
        static let vignetteOuterRadiusScale: CGFloat = 0.85
        /// Stakes confrontation screen — faint white center glow ("lit from within").
        static let stakesCenterGlowOpacity: Double = 0.03
        static let stakesCenterGlowRadius: CGFloat = 200
        /// Reduced-intensity reuse of the commitment graphics on emotional screens.
        static let personalizedDescendingLightOpacity: Double = 0.3
        static let splashStarGlowOpacity: Double = 0.2
        static let splashStarGlowOffsetY: CGFloat = 10
        static let milestoneDay7LightOpacity: Double = 0.2
        static let milestoneDay21BeaconOpacity: Double = 0.15
        static let commitmentMinaretHeroWidth: CGFloat = 18
        static let commitmentMinaretHeroHeight: CGFloat = 36
        static let commitmentMinaretLoadingWidth: CGFloat = 9
        static let commitmentMinaretLoadingHeight: CGFloat = 18
        static let commitmentPlanetDiameterScale: CGFloat = 1.45
        static let commitmentPlanetCenterY: CGFloat = 0.82
        static let commitmentPlanetRimLineWidth: CGFloat = 10
        static let commitmentProgressBarHeight: CGFloat = 1
        static let homeFajrHorizonHeight: CGFloat = 300
        static let tutorialRingHighlightDiameter: CGFloat = 160
        static let tutorialOverlayOpacity: Double = 0.85
        static let tutorialHighlightPadding: CGFloat = 12
        static let splashGlowRadius: CGFloat = 280
        static let splashLogoHeight: CGFloat = 52
        static let personalizedResponseMaxWidth: CGFloat = 260
        static let toggleTrackWidth: CGFloat = 50
        static let toggleTrackHeight: CGFloat = 28
        static let toggleTrackCornerRadius: CGFloat = 14
        static let toggleThumbDiameter: CGFloat = 22
        static let toggleThumbInset: CGFloat = 3
    }

    // MARK: - Horizon Glow

    /// Pre-dawn amber horizon — active Fajr home and milestone overlays.
    enum HorizonGlow {
        static let homeFajrPrimaryOpacity: Double = 0.08
        static let homeFajrSecondaryOpacity: Double = 0.04
        static let homeFajrEndY: CGFloat = 0.6

        static let milestoneEndY: CGFloat = 0.45

        static func milestonePrimaryOpacity(for milestone: Milestone) -> Double {
            switch milestone {
            case .seven: return 0.04
            case .twentyOne: return 0.06
            case .forty: return 0.09
            case .hundred: return 0.14
            default: return 0.0
            }
        }
    }

    /// Commitment loading screen — shared chrome plus three graphic treatments (V1/V2/V3).
    enum Commitment {
        // Shared hero minaret + headline reveal
        static let minaretVisibleOpacity: Double = 0.85
        static let minaretHiddenScale: CGFloat = 0.85
        static let loadingMinaretActiveOpacity: Double = 0.8
        static let loadingMinaretIdleOpacity: Double = 0.35
        static let headlineRiseOffset: CGFloat = 10

        // Legacy planet horizon (BilalCommitmentPlanetHorizon) — retained, not used by V1/V2/V3.
        static let planetRimWarmOpacity: Double = 0.22
        static let planetRimBrightOpacity: Double = 0.28
        static let planetSkyGlowNearOpacity: Double = 0.07
        static let planetSkyGlowFarOpacity: Double = 0.04
        static let planetSkyGradientStartY: CGFloat = 0.9
        static let planetSkyGradientEndY: CGFloat = 0.38
        static let planetRimStartDegrees: Double = 200
        static let planetRimEndDegrees: Double = 340

        /// V1 — descending light: a thin vertical line terminating in a star-point glow.
        enum Descending {
            static let lineStartYFraction: CGFloat = 0.52
            static let lineEndYFraction: CGFloat = 0.78
            static let lineWidth: CGFloat = 0.5
            static let lineMidStop: CGFloat = 0.3
            static let lineMidOpacity: Double = 0.2
            static let lineBottomOpacity: Double = 0.7
            static let starPointYFraction: CGFloat = 0.78
            static let glowOuterOpacity: Double = 0.35
            static let glowMidOpacity: Double = 0.1
            static let glowOuterRadius: CGFloat = 20
            static let glowOuterFrame: CGFloat = 40
            static let coreMidOpacity: Double = 0.6
            static let coreRadius: CGFloat = 3
            static let coreFrame: CGFloat = 6
            static let fieldOpacity: Double = 0.04
            static let fieldRadius: CGFloat = 80
            static let fieldFrame: CGFloat = 160
        }

        /// V2 — planet horizon (default): dark sphere with a thin bright atmospheric rim.
        enum Planet {
            static let diameterScale: CGFloat = 1.5
            static let topYFraction: CGFloat = 0.6
            static let rimLineWidth: CGFloat = 1.0
            static let rimStopClearLow: CGFloat = 0.28
            static let rimStopFadeInLow: CGFloat = 0.35
            static let rimStopRise: CGFloat = 0.42
            static let rimStopPeak: CGFloat = 0.5
            static let rimStopFall: CGFloat = 0.58
            static let rimStopFadeOutHigh: CGFloat = 0.65
            static let rimStopClearHigh: CGFloat = 0.72
            static let rimOpacityLow: Double = 0.15
            static let rimOpacityMid: Double = 0.55
            static let rimOpacityHigh: Double = 0.8
            static let glowOpacity: Double = 0.08
            static let glowStartRadiusScale: CGFloat = 0.48
            static let glowEndRadiusScale: CGFloat = 0.56
            static let glowFrameScale: CGFloat = 1.2
        }

        /// V3 — beacon: a fan of light rays converging on a minaret in the lower third.
        enum Beacon {
            static let originXFraction: CGFloat = 0.5
            static let originYFraction: CGFloat = 0.68
            static let rayCount: Int = 16
            static let rayMaxLengthFraction: CGFloat = 0.75
            static let rayStartAngleDegrees: Double = -160
            static let raySweepDegrees: Double = 140
            static let rayBaseOpacity: Double = 0.25
            static let rayCenterFalloff: Double = 0.15
            static let rayMidStop: CGFloat = 0.6
            static let rayMidOpacityScale: Double = 0.3
            static let rayLineWidth: CGFloat = 0.5
            static let glowOuterOpacity: Double = 0.4
            static let glowMidOpacity: Double = 0.1
            static let glowRadius: CGFloat = 24
            static let glowFrame: CGFloat = 48
            static let minaretWidth: CGFloat = 20
            static let minaretHeight: CGFloat = 40
            static let minaretYOffset: CGFloat = 12
            static let minaretOpacity: Double = 0.95
        }
    }

    // MARK: - Atmospheric Texture

    /// Per-screen dawn grain — brand hero on Splash, restrained on Home (daily driver).
    enum AtmosphericTexture {
        enum Screen {
            case splash
            case welcome
            case differentiator
            case stakes
            case rules
            case streakPreview
            case home
            case settings
            case milestone
            case islamicMessage
        }

        static let assetName = "dawn-texture"

        /// Peak opacity after entrance fade. Splash full — daily screens restrained.
        static func opacity(for screen: Screen) -> Double {
            switch screen {
            case .splash: return 1.0
            case .welcome: return Layout.emotionalScreenGrainOpacity
            case .differentiator: return 0.055
            case .stakes: return 0.055
            case .rules: return 0.055
            case .streakPreview: return 0.38
            case .home: return 0.20
            case .settings: return 0.12
            case .milestone, .islamicMessage: return 0.055
            }
        }

        static func blendMode(for screen: Screen) -> BlendMode {
            switch screen {
            case .splash, .home, .settings, .welcome, .differentiator, .rules,
                 .milestone, .islamicMessage:
                return .normal
            case .streakPreview, .stakes:
                return .overlay
            }
        }

        static func entranceDuration(for screen: Screen) -> Double {
            switch screen {
            case .splash: return Animation.splashFadeIn
            case .welcome: return Animation.fadeTransition
            case .differentiator: return Animation.fadeTransition
            case .stakes: return Animation.fadeTransition
            case .rules: return Animation.fadeTransition
            case .streakPreview: return 0.35
            case .home, .settings, .milestone, .islamicMessage: return Animation.fadeTransition
            }
        }
    }

    // MARK: - Animation

    enum Animation {
        static let screenTransition: Double = 0.25
        static let fadeTransition: Double = 0.25
        static let overlayFadeIn: Double = 0.4
        static let overlayFadeOut: Double = 0.3
        static let overlayVisibleDuration: Double = 2.5
        static let milestoneFadeIn: Double = 0.6
        static let milestoneFadeOut: Double = 0.3
        static let tutorialStepFade: Double = 0.25
        static let homeFocusTransition: Double = 0.30
        static let toggleSlide: Double = 0.20
        static let homeArrival: Double = 0.30
        static let homeArrivalOffset: CGFloat = 8
        static let pillBreath: Double = 0.15
        static let pillBreathScale: CGFloat = 1.015
        static let checkInFill: Double = 0.18

        // Check-In Interaction (~800ms total)
        static let checkInCompressDuration: Double = 0.08
        static let checkInReleaseDuration: Double = 0.06
        static let checkInCompressScale: CGFloat = 0.96
        static let checkInFillDuration: Double = 0.18
        static let checkInCrossfadeDuration: Double = 0.15
        static let checkInRippleDuration: Double = 0.40
        static let checkInRippleMaxScale: CGFloat = 1.4
        static let checkInRippleOpacity: Double = 0.30
        static let checkInDotPulseDuration: Double = 0.30
        static let checkInDotPulseMinScale: CGFloat = 0.8
        static let checkInDotPulseMaxScale: CGFloat = 1.1
        static let checkInStreakTransitionDuration: Double = 0.20
        static let checkInStreakOffset: CGFloat = 8
        static let checkInDotPulseDelay: Double = 0.32
        static let checkInStreakDelay: Double = 0.58
        static let checkInSettleScaleStart: CGFloat = 0.94
        static let checkInSpringStiffness: Double = 120
        static let checkInSpringDamping: Double = 14

        static var checkInPressDuration: Double {
            checkInCompressDuration + checkInReleaseDuration
        }

        static var checkInSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: checkInSpringStiffness,
                damping: checkInSpringDamping,
                initialVelocity: 0
            )
        }

        static var checkInDotPulseSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: checkInSpringStiffness,
                damping: checkInSpringDamping,
                initialVelocity: 0
            )
        }

        static let pulseExpand: Double = 2.40
        static let pulseMinOpacity: Double = 0.4
        static let pulseMaxOpacity: Double = 1.0
        static let loadingAutoAdvance: Double = 0.40

        // MARK: Splash — staggered reveal (tap to advance; no auto-advance)
        static let splashWordmarkReveal: Double = 0.8
        static let splashWordmarkHold: Double = 0.6
        static let splashSubtitleReveal: Double = 0.5
        static let splashSubtitleDelay: Double = 1.4
        static let splashCTAReveal: Double = 0.4
        static let splashCTADelay: Double = 1.9
        static let splashTapHintPulseCycle: Double = 2.0
        static let splashTapHintMinOpacity: Double = 0.4
        static let splashTapHintMaxOpacity: Double = 0.55
        /// Legacy aliases — prefer splashWordmarkReveal / splashCTADelay.
        static let splashFadeIn: Double = splashWordmarkReveal
        static let splashMarkFadeIn: Double = splashWordmarkReveal
        static let splashTapHintDelay: Double = splashCTADelay
        static let splashTapHintFade: Double = splashCTAReveal

        // MARK: Welcome (Declaration) — ~3.2s to CTA
        static let welcomeLine1Reveal: Double = 0.6
        static let welcomeLine1Delay: Double = 0.2
        static let welcomeLine2Reveal: Double = 0.6
        static let welcomeLine2Delay: Double = 0.9
        static let welcomeLabelReveal: Double = 0.4
        static let welcomeLabelDelay: Double = 1.6
        static let welcomeCTAReveal: Double = 0.45
        static let welcomeCTADelay: Double = 2.2
        static let welcomeCTAHiddenOffset: CGFloat = 16
        static let welcomeCTASpringResponse: Double = 0.5
        static let welcomeCTASpringDamping: Double = 0.8
        /// Legacy aliases — prefer welcomeLine1Reveal / welcomeLine2Delay.
        static let welcomeLineFade: Double = welcomeLine1Reveal
        static let welcomeLinePause: Double = welcomeLine2Delay - welcomeLine1Delay - welcomeLine1Reveal
        static let welcomeSecondLinePause: Double = welcomeLabelDelay - welcomeLine2Delay - welcomeLine2Reveal
        static let welcomeAccountabilityFade: Double = welcomeLabelReveal
        static let welcomeAccountabilityPause: Double = welcomeCTADelay - welcomeLabelDelay - welcomeLabelReveal
        static let welcomeCTARise: Double = welcomeCTAReveal

        // MARK: Differentiator — 2.8s per statement
        static let differentiatorStatementDuration: Double = 2.8
        static let differentiatorFadeOut: Double = 0.3
        static let differentiatorFadeIn: Double = 0.4
        static let differentiatorCTARevealDelay: Double = 0.8
        static let differentiatorCTAFade: Double = 0.35
        static let differentiatorCTAHiddenOffset: CGFloat = 16

        // MARK: Onboarding pills + title (HonestQuestion, GoalSelect)
        static let onboardingTitleReveal: Double = 0.5
        static let onboardingTitleDelay: Double = 0.2
        static let pillStaggerInterval: Double = 0.12
        static let pillFirstDelay: Double = 0.5
        static let ctaSlideUp: Double = 0.4
        /// Legacy HonestQuestion aliases.
        static let honestTitleWordStagger: Double = 0.06
        static let honestTitleWordOffset: CGFloat = 4
        static let honestPillCascadeStagger: Double = pillStaggerInterval
        static let honestPillCascadeOffset: CGFloat = 8
        static let honestPillSelectScale: CGFloat = 1.03
        static let honestSpringStiffness: Double = 120
        static let honestSpringDamping: Double = 14
        static let honestCTAOffset: CGFloat = 16
        static let pillSelectPulseReset: Double = 0.10

        static var honestSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: honestSpringStiffness,
                damping: honestSpringDamping,
                initialVelocity: 0
            )
        }

        // MARK: PersonalizedResponse — ~5.5s minimum screen time
        static let responseContextReveal: Double = 0.6
        static let responseContextDelay: Double = 0.3
        static let responseLine1Reveal: Double = 0.6
        static let responseLine1Delay: Double = 1.3
        static let responseLine2Reveal: Double = 0.5
        static let responseLine2Delay: Double = 2.1
        static let responseHoldBeforeAdvance: Double = 2.0
        static let responseFadeOut: Double = 0.6
        /// Legacy aliases — prefer response* tokens.
        static let personalizedLineFadeIn: Double = responseContextReveal
        static let personalizedLinePause: Double = responseLine1Delay - responseContextDelay - responseContextReveal
        static let personalizedFadeOut: Double = responseFadeOut
        static var personalizedAutoAdvance: Double {
            responseLine2Delay + responseLine2Reveal + responseHoldBeforeAdvance
        }

        // MARK: Name Entry
        static let nameQuestionReveal: Double = 0.5
        static let nameQuestionDelay: Double = 0.0
        static let nameKeyboardDelay: Double = 0.4
        static let nameUnderlineGrow: Double = 0.4
        static let nameCTACrossfade: Double = 0.2
        static let nameExitAcknowledge: Double = 0.2
        static let nameExitAcknowledgeScale: CGFloat = 1.02
        static let nameCharInitialScale: CGFloat = 0.85
        static let nameCharFadeDuration: Double = 0.15
        static let nameCursorBlinkDuration: Double = 0.5
        static let nameContinueHiddenOffset: CGFloat = 20
        static let nameContinueSpringResponse: Double = 0.4
        static let nameContinueSpringDamping: Double = 0.8
        static let nameSubmitBreathScale: CGFloat = 1.03
        static let nameSubmitBreathUpDuration: Double = 0.1
        static let nameSubmitBreathDownDuration: Double = 0.08
        static let nameSubmitNavigateDelay: Double = 0.18

        static var nameCharSpring: SwiftUI.Animation {
            .spring(response: 0.25, dampingFraction: 0.7)
        }

        static var nameContinueSpring: SwiftUI.Animation {
            .spring(
                response: nameContinueSpringResponse,
                dampingFraction: nameContinueSpringDamping
            )
        }

        // MARK: Goal Select
        static let goalNameReveal: Double = 0.4
        static let goalPillStagger: Double = pillStaggerInterval
        static let goalPillFillDuration: Double = 0.2
        static let goalNameHighlightScale: CGFloat = 1.01
        static let goalPillCascadeOffset: CGFloat = 8
        static let goalCTAOffset: CGFloat = 16
        static let goalNameHighlightDuration: Double = 0.25
        static let goalTitleAppearDuration: Double = onboardingTitleReveal
        static let goalProgressFillDuration: Double = 0.3
        static let goalSpringStiffness: Double = 120
        static let goalSpringDamping: Double = 14

        static var goalSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: goalSpringStiffness,
                damping: goalSpringDamping,
                initialVelocity: 0
            )
        }

        static var goalPillFill: SwiftUI.Animation {
            .easeInOut(duration: goalPillFillDuration)
        }

        // MARK: Stakes — confrontation pacing
        static let stakesChunk1Reveal: Double = 0.7
        static let stakesChunk1Hold: Double = 0.8
        static let stakesChunk2Reveal: Double = 0.6
        static let stakesChunk2Hold: Double = 0.7
        static let stakesChunk3Reveal: Double = 0.5
        static let stakesHoldBeforeCTA: Double = 2.2
        static let stakesTapHintFade: Double = 0.35
        static let stakesTapHintPulseMin: Double = 0.45
        static let stakesTapHintPulseCycle: Double = 1.6
        /// Legacy aliases — prefer stakesChunk* tokens.
        static let stakesChunkFade: Double = stakesChunk1Reveal
        static let stakesChunkGap: Double = stakesChunk1Hold
        static var stakesTapHintDelay: Double { stakesHoldBeforeCTA }

        // MARK: Rules — contract pacing (~3.5s to CTA)
        static let rulesRule1Delay: Double = 0.4
        static let rulesRule2Delay: Double = 1.2
        static let rulesRule3Delay: Double = 2.0
        static let rulesDeclarationDelay: Double = 2.9
        static let rulesCTADelay: Double = 3.5
        static let rulesItemReveal: Double = 0.35
        static let rulesRevealOffset: CGFloat = 6
        static let rulesDeclarationFade: Double = 0.3
        static let rulesAcceptCompress: Double = 0.1
        static let rulesAcceptRelease: Double = 0.15
        static let rulesAcceptScale: CGFloat = 0.98
        /// Legacy alias.
        static let rulesStagger: Double = rulesRule2Delay - rulesRule1Delay
        static let rulesReveal: Double = rulesItemReveal
        static let rulesDeclarationPause: Double = rulesDeclarationDelay - rulesRule3Delay - rulesItemReveal

        // MARK: Commitment loading screen (3.4s total — do not shorten)
        static let commitmentProgressFill: Double = 2.8
        static let commitmentTextChangeTime: Double = 1.96
        static let commitmentAutoAdvance: Double = 3.4
        static let commitmentReadyVisibleHold: Double = 0.6
        static let commitmentHeadlineSettleHold: Double = 0.4
        static let commitmentMinaretSpringResponse: Double = 0.6
        static let commitmentMinaretSpringDamping: Double = 0.7
        static let commitmentMinaretAppearDelay: Double = 0.1
        static let commitmentHeadlineFadeDuration: Double = 0.5
        static let commitmentHeadlinePrimaryDelay: Double = 0.3
        static let commitmentHeadlineSecondaryDelay: Double = 0.55
        static let commitmentLoadingAppearDuration: Double = 0.4
        static let commitmentLoadingAppearDelay: Double = 0.8
        static let commitmentLoadingTextCrossfade: Double = 0.3
        static let commitmentProgressStartDelay: Double = 0.25
        static let commitmentReadyTextFade: Double = 0.25
        static let commitmentMinaretFadeDuration: Double = 0.5
        // V1 descending light
        static let commitmentV1LineRevealDelay: Double = 1.0
        static let commitmentV1LineDuration: Double = 1.5
        static var commitmentV1StarRevealDelay: Double {
            commitmentV1LineRevealDelay + commitmentV1LineDuration * 0.8
        }
        static let commitmentFieldFadeDuration: Double = 1.0
        static var commitmentFieldFadeDelay: Double { commitmentV1StarRevealDelay }
        // V2 planet rim focus
        static let commitmentV2RimGlowDuration: Double = 2.0
        static let commitmentV2RimGlowSpringResponse: Double = 0.8
        static let commitmentV2RimGlowSpringDamping: Double = 0.85
        // V3 beacon rays
        static let commitmentV3RaysDelay: Double = 0.8
        static let commitmentV3RaysDuration: Double = 1.2
        static let commitmentBeaconGlowFadeDuration: Double = 0.6
        static var commitmentBeaconGlowFadeDelay: Double {
            commitmentV3RaysDelay + commitmentV3RaysDuration * 0.4
        }
        static let commitmentBeaconMinaretFadeDuration: Double = 0.5
        static let commitmentBeaconMinaretFadeDelay: Double = 0.3
        static let commitmentCompleteFade: Double = 0.4
        static let commitmentReduceMotionCompleteDelay: Double = 0.60
        /// Legacy aliases — prefer commitmentAutoAdvance / commitmentProgressFill.
        static let loadingBarFill: Double = commitmentProgressFill
        static let commitmentCompleteDelay: Double = commitmentAutoAdvance
        static let commitmentReadyTextDelay: Double = commitmentTextChangeTime
        static let commitmentLineFadeDuration: Double = commitmentV1LineDuration
        static let commitmentLineFadeDelay: Double = commitmentV1LineRevealDelay
        static let commitmentStarFadeDuration: Double = 0.6
        static let commitmentStarFadeDelay: Double = commitmentV1StarRevealDelay
        static let commitmentRaysFadeDuration: Double = commitmentV3RaysDuration
        static let commitmentRaysFadeDelay: Double = commitmentV3RaysDelay

        // MARK: Home arrival — ~2.5s layered assembly
        static let homeAppLabelDelay: Double = 0.0
        static let homeAppLabelFade: Double = 0.3
        static let homeGoalTextDelay: Double = 0.4
        static let homeGoalTextReveal: Double = 0.4
        static let homeDateDelay: Double = 0.7
        static let homeDateReveal: Double = 0.3
        static let homeRingDelay: Double = 0.9
        static let homeRingReveal: Double = 0.5
        static let homeRingInitialScale: CGFloat = 0.85
        static let homeDotsStartDelay: Double = 1.3
        static let homeDotStagger: Double = 0.08
        static let homeStreakDelay: Double = 1.6
        static let homeGridDelay: Double = 1.8
        static let homeStreakCountDuration: Double = 0.60
        static let homeGridColumnStagger: Double = 0.025
        static let homeGridColumnFade: Double = 0.08
        static let homeStreakCountSteps: Int = 24
        static let homeDotInitialScale: CGFloat = 0.6
        static let homeDotSpringStiffness: Double = 120
        static let homeDotSpringDamping: Double = 14
        static let homeRingSpringStiffness: Double = 100
        static let homeRingSpringDamping: Double = 12
        static let homeStaggerStep: Double = 0.05
        static let homeStaggerOffset: CGFloat = 8
        /// Legacy aliases — prefer homeGoalTextDelay / homeGoalTextReveal.
        static let homeLabelFade: Double = homeAppLabelFade
        static let homeGoalDelay: Double = homeGoalTextDelay
        static let homeGoalRise: Double = homeGoalTextReveal
        static let homeGoalRiseOffset: CGFloat = 6
        static let homeDateRise: Double = homeDateReveal
        static let homeDateRiseOffset: CGFloat = 6
        static let homeRingDelayAfterDots: Double = 0
        static let homeStreakDelayAfterRing: Double = homeStreakDelay - homeRingDelay - homeRingReveal

        static var homeDotSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: homeDotSpringStiffness,
                damping: homeDotSpringDamping,
                initialVelocity: 0
            )
        }

        static var homeRingSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: homeRingSpringStiffness,
                damping: homeRingSpringDamping,
                initialVelocity: 0
            )
        }

        static var homeGridDelayAfterStreak: Double {
            homeGridDelay - homeStreakDelay
        }

        // MARK: Milestone overlays
        static let milestoneInteractableDelay: Double = 1.5
        static let milestoneDay100CTADelay: Double = 2.5

        // MARK: Streak Preview
        static let streakColumnStagger: Double = 0.04
        static let streakCellStagger: Double = 0.015
        static let streakGridMaxDuration: Double = 0.8
        static let streakCellAppearDuration: Double = 0.08
        static let streakTodayPulseDuration: Double = 0.2
        static let streakTodayPulseScale: CGFloat = 1.25
        static let streakCopyFadeDuration: Double = 0.2
        static let streakCTAOffset: CGFloat = 16
        static let streakProgressFillDuration: Double = 0.3
        static let streakSpringStiffness: Double = 120
        static let streakSpringDamping: Double = 14

        static var streakSpring: SwiftUI.Animation {
            .interpolatingSpring(
                mass: 1,
                stiffness: streakSpringStiffness,
                damping: streakSpringDamping,
                initialVelocity: 0
            )
        }

        // MARK: Interaction primitives
        static let tapPressScale: CGFloat = 0.98
        static let tapPressDuration: Double = 0.12
        static let sheetEnterDuration: Double = 0.25

        static var onboardingSlideDuration: Double { screenTransition }
        static var ringPulseCycle: Double { pulseExpand }

        // Notification foreground pulse
        static let notificationPulseScale: CGFloat = 1.08
        static let notificationPulseDuration: Double = 0.30
        static let notificationPulseHalfDuration: Double = 0.15
        static let notificationPulseGap: Double = 0.10
    }

    // MARK: - Notifications

    enum Notifications {
        static let title = "Bilal"
        static let pendingLimit = 64
        static let staggerIntervalMinutes = 5
        static let staggerIntervalSeconds = TimeInterval(staggerIntervalMinutes * 60)
        static let requestIDPrefix = "bilal.call"
        static let backgroundTaskIdentifier = "NoNameAi.Bilal.notification-refresh"
        static let backgroundRefreshLeadSeconds: TimeInterval = 4 * 60 * 60
        static let defaultWindowMinutes = 20
        static let fajrWindowMinutes = 15
        static let copyRotation: [String] = [
            "Still waiting.",
            "You said you were serious.",
            "Your streak is watching.",
            "This isn't going away."
        ]
    }

    // MARK: - Streak Grid

    enum StreakGrid {
        static let cellGap: CGFloat = Layout.streakCellGap
        static let cellSize: CGFloat = Layout.streakCellSize
        static let todayCellSize: CGFloat = Layout.streakCellSize
        static let columnCount: Int = Layout.daysPerWeek
        static let gridHeight: CGFloat = (Layout.streakCellSize * CGFloat(Layout.daysPerWeek))
            + (Layout.streakCellGap * CGFloat(Layout.daysPerWeek - 1))
    }

    // MARK: - Copy

    enum Copy {
        static let appName = "Bilal"
        static let splashSubtitle = "PRAYER ACCOUNTABILITY"
        static let splashTapHint = "Tap to begin"

        static let welcomeDeclarationLine1 = "Most prayer apps remind you."
        static let welcomeDeclarationLine2 = "Bilal doesn't stop until you answer."
        static let welcomeAccountabilityLabel = "THE DIFFERENCE IS ACCOUNTABILITY"
        static let welcomeShowMeHow = "Show me how"

        static let differentiatorCTA = "That's what I need."

        static let differentiatorComparison0 = "Other apps send one notification."
        static let differentiatorClaim0 = "Bilal sends one every 5 minutes until you answer."
        static let differentiatorComparison1 = "Other apps let you reset your streak."
        static let differentiatorClaim1 = "Bilal keeps your record. Every missed day. Forever."
        static let differentiatorComparison2 = "Other apps are built for everyone."
        static let differentiatorClaim2 = "Bilal is built for the Muslim who is done making excuses."

        static let stakesAllFive = "Every prayer has a window.\n\nMiss it and it's gone.\n\nNot delayed.\n\nGone forever."
        static let stakesFajrOnly = "Fajr ends when the sun rises.\n\nThere is no making it up."
        static let stakesQuranDaily = "A page a day is 365 pages a year.\n\nZero pages a day is silence."
        static let stakesTapToContinue = "Tap anywhere to continue."

        static let rulesNavTitle = "THE DEAL"
        static let rulesTitle = "Before we continue."
        static let rulesItem0 = "Bilal notifies you at every prayer time."
        static let rulesItem1 = "If you don't check in, it keeps going."
        static let rulesItem2 = "Your record is permanent. No resets."
        static let rulesDeclaration = "This is not a feature. It's the point."
        static let rulesAccept = "I accept this."

        static let rulesItems: [String] = [rulesItem0, rulesItem1, rulesItem2]

        static func stakesText(for goalType: GoalType) -> String {
            switch goalType {
            case .allFive:
                return stakesAllFive
            case .fajrOnly:
                return stakesFajrOnly
            case .quranDaily:
                return stakesQuranDaily
            }
        }

        static let honestQuestionTitle = "How many prayers did you miss last week?"
        static let honestQuestionSubtitle = "Your answer shapes your setup."
        static let honestBeHonest = "Be honest."

        static let onboardingNavHonestQuestion = "HONEST QUESTION"
        static let onboardingNavYourName = "YOUR NAME"
        static let onboardingNavCommitment = "COMMITMENT"
        static let onboardingNavTiming = "TIMING"
        static let onboardingNavYourRecord = "YOUR RECORD"
        static let onboardingNavNotifications = "NOTIFICATIONS"
        static let onboardingNavReady = "READY"
        static let onboardingProgressAccessibilityLabel = "Onboarding progress"

        static func onboardingProgressStep(current: Int, total: Int) -> String {
            "Step \(current) of \(total)"
        }

        static let personalizedNone = "Then you don't need accountability. You need a record."
        static let personalizedFew = "Consistency is the hardest part. That's why you're here."
        static let personalizedMost = "That's why you're here. No judgment. Just the work."
        static let personalizedAll = "Every one missed. That's why Bilal keeps calling."

        static func personalizedBridgeEcho(for level: MissedLevel) -> String {
            switch level {
            case .none:
                return "None last week. You said so."
            case .few:
                return "A few prayers missed last week."
            case .most:
                return "Most of them last week."
            case .all:
                return "All of them last week."
            }
        }

        static func stakesPersonalizedIntro(goal: GoalType, missed: MissedLevel) -> String {
            let goalPhrase: String
            switch goal {
            case .allFive:
                goalPhrase = "You chose all five prayers."
            case .fajrOnly:
                goalPhrase = "You chose Fajr."
            case .quranDaily:
                goalPhrase = "You chose daily Quran."
            }

            let missedPhrase: String
            switch missed {
            case .none:
                missedPhrase = "You said you miss none."
            case .few:
                missedPhrase = "You admitted a few were missed last week."
            case .most:
                missedPhrase = "You admitted most were missed last week."
            case .all:
                missedPhrase = "You admitted all of them were missed last week."
            }

            return "\(goalPhrase) \(missedPhrase)"
        }

        static func stakesDisplayChunks(goal: GoalType, missed: MissedLevel) -> [(text: String, isPrimary: Bool)] {
            var chunks: [(String, Bool)] = [
                (stakesPersonalizedIntro(goal: goal, missed: missed), false)
            ]

            let stakesParts = stakesText(for: goal)
                .components(separatedBy: "\n\n")
                .filter { !$0.isEmpty }

            for (index, part) in stakesParts.enumerated() {
                chunks.append((part, index == 0))
            }

            return chunks
        }

        static let nameEntryTitle = "What's your name?"
        static let nameEntryPlaceholder = "First name"
        static let nameEntryHint = "Only on this device. Never shared."
        static let nameEntryContinue = "Continue"

        static let goalSelectSubtitle = "Pick one. This is your only commitment."
        static let goalSelectCommit = "This is my commitment."
        static let goalAllFive = "Pray all 5 on time"
        static let goalFajrOnly = "Pray Fajr on time"
        static let goalQuranDaily = "Read Quran daily"
        static let quranDisplayName = "Quran"

        static let timeSetupFajrTitle = "When do you usually pray Fajr?"
        static let timeSetupFajrCaption = "We'll calculate the other prayers from your location."
        static let timeSetupQuranTitle = "When should we remind you?"
        static let timeSetupSet = "Set the time."
        static let timeSetupHourLabel = "Hour"
        static let timeSetupMinuteLabel = "Minute"
        static let timeSetupAM = "AM"
        static let timeSetupPM = "PM"

        static func timeSetupAccessibilityValue(hour: Int, minute: Int, period: String) -> String {
            "\(hour):\(String(format: "%02d", minute)) \(period)"
        }

        static let streakPreviewTitle = "This is what you're building."
        static let streakPreviewBody = "Every white dot is a day you showed up."
        static let streakPreviewFooter = "Start tonight."
        static let streakPreviewCTA = "I want this."

        static let notifSetupTitle = "Without notifications, Bilal can't work."
        static let notifSetupBody = "You accepted the rules. Enable them now."
        static let notifSetupAllow = "Allow notifications"
        static let notifSetupSettingsHint = "You can change this later in Settings."

        static let settingsTitle = "SETTINGS"

        static let settingsCommitmentSection = "Your commitment"
        static let settingsChangeCommitment = "Change commitment"
        static let settingsNotificationsSection = "Notifications"
        static let settingsNotificationWindow = "Notification window"
        static let settingsAboutSection = "About"
        static let settingsAboutTagline = "Built for Muslims who are serious."
        static let settingsAboutProduct = "Bilal — Prayer Accountability"
        static let settingsDone = "Done"
        static let settingsNotifications = "Notifications"
        static let settingsAbout = "About"
        static let settingsAppName = "Bilal — Prayer Accountability"
        static let settingsEmptyGoal = "—"
        static let settingsVersion = "v1.0"
        static let settingsStartedPrefix = "Started"

        static func settingsStarted(on date: Date, using formatter: DateFormatter) -> String {
            "\(settingsStartedPrefix) \(formatter.string(from: date))"
        }

        static func settingsNotificationWindowMinutes(_ minutes: Int) -> String {
            "\(minutes) min"
        }

        static let homeNotifDeniedBody = "Notifications are off. Bilal cannot call you to prayer until you turn them on."
        static let homeNotifDeniedAction = "Open Settings"
        static let streakGridLabel = "Past 90 days streak grid"

        static let commitmentSettingUp = "Setting the call..."
        static let commitmentReady = "Ready."
        static let commitmentHeadlinePrimary = "Bilal never missed."
        static let commitmentHeadlineSecondary = "Neither will you."

        static let homeStreakLabel = "DAY STREAK"
        static let homeWindowClosed = "Window closed."
        static let homePastDays = "PAST 90 DAYS"
        static let homeRecordEmptyPrimary = "This is your record."
        static let homeRecordEmptySecondary = "It starts with one."
        static let homeRecordEmptyFooter = "Today is the first one. Let's start."
        static let milestoneHundredPersonal = "THIS IS NOT LUCK. THIS IS YOU."
        static let homeDefaultPrayer = "Prayer"

        static let weeklyReviewStartWeek = "Start this week."
        static let weeklyReviewCellCompleted = "Completed"
        static let weeklyReviewCellMissed = "Missed"

        static let tutorialRingPrimary = "This is the call."
        static let tutorialRingSecondary = "Tap it when you've prayed."
        static let tutorialDotsPrimary = "Each dot is one prayer."
        static let tutorialDotsSecondary = "White means answered."
        static let tutorialGridPrimary = "This is your record."
        static let tutorialGridSecondary = "It doesn't lie."

        static let checkInCheckmark = "✓"

        static func checkInAccessibilityLabel(prayerName: String) -> String {
            "Check in for \(prayerName)"
        }

        static let checkInAccessibilityHint = "Double tap to confirm you prayed."

        static func checkInAccessibilityValue(prayerName: String) -> String {
            "\(prayerName) checked in"
        }

        static func prayerPillAccessibilityLabel(
            prayerName: String,
            state: String
        ) -> String {
            "\(prayerName), \(state)"
        }

        static let prayerPillStateCompleted = "completed"
        static let prayerPillStateActive = "active prayer window"
        static let prayerPillStateMissed = "missed"
        static let prayerPillStateUpcoming = "upcoming"

        static func homeWordmark(name: String) -> String {
            "\(name.uppercased())'S BILAL"
        }

        static func goalSelectTitle(name: String) -> String {
            "\(name), what are you working on?"
        }

        static func isValidPersonalizedName(_ name: String) -> Bool {
            name.trimmingCharacters(in: .whitespaces).count >= 2
        }

        static func notificationPrayerTime(_ prayerName: String) -> String {
            "It's time for \(prayerName)."
        }

        static func windowRemaining(minutes: Int) -> String {
            "\(minutes) min remaining"
        }

        static func prayerInHoursMinutes(prayer: String, hours: Int, minutes: Int) -> String {
            "\(prayer) in \(hours)h \(minutes)m"
        }

        static func prayerInMinutes(prayer: String, minutes: Int) -> String {
            "\(prayer) in \(minutes)m"
        }

        static func personalizedResponse(for level: MissedLevel) -> String {
            switch level {
            case .none:
                return personalizedNone
            case .few:
                return personalizedFew
            case .most:
                return personalizedMost
            case .all:
                return personalizedAll
            }
        }

        static func personalizedResponseLines(for level: MissedLevel) -> [String] {
            [personalizedBridgeEcho(for: level)] + personalizedResponseBodyLines(for: level)
        }

        private static func personalizedResponseBodyLines(for level: MissedLevel) -> [String] {
            splitIntoSentences(personalizedResponse(for: level))
        }

        private static func splitIntoSentences(_ text: String) -> [String] {
            var lines: [String] = []
            var remaining = text

            while let dotRange = remaining.range(of: ". ") {
                let sentence = String(remaining[..<dotRange.upperBound])
                    .trimmingCharacters(in: .whitespaces)
                if !sentence.isEmpty {
                    lines.append(sentence)
                }
                remaining = String(remaining[dotRange.upperBound...])
            }

            let last = remaining.trimmingCharacters(in: .whitespaces)
            if !last.isEmpty {
                lines.append(last)
            }

            return lines.isEmpty ? [text] : lines
        }
    }
}

// MARK: - Color Hex

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        let red = Double((hex >> 16) & 0xFF) / 255.0
        let green = Double((hex >> 8) & 0xFF) / 255.0
        let blue = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: opacity)
    }
}

// MARK: - Font helpers

extension Font {
    /// New York serif — emotional display copy, headlines, milestones, streak numbers.
    static func bilalDisplay(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: Theme.Typography.displayDesign)
    }

    /// SF Pro — functional body copy, descriptions, contract items.
    static func bilalBody(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: Theme.Typography.bodyDesign)
    }

    /// SF Pro — small labels, captions, metadata, navigation.
    static func bilalLabel(_ size: CGFloat = Theme.Typography.captionSize, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: Theme.Typography.bodyDesign)
    }
}

// MARK: - Scaled typography modifiers

private struct BilalScaledFontModifier: ViewModifier {
    let weight: Font.Weight
    let design: Font.Design
    @ScaledMetric private var scaledSize: CGFloat

    init(
        size: CGFloat,
        weight: Font.Weight,
        design: Font.Design = Theme.Typography.bodyDesign,
        relativeTo: Font.TextStyle
    ) {
        self.weight = weight
        self.design = design
        _scaledSize = ScaledMetric(wrappedValue: size, relativeTo: relativeTo)
    }

    func body(content: Content) -> some View {
        content.font(
            design == Theme.Typography.displayDesign
                ? .bilalDisplay(scaledSize, weight: weight)
                : .bilalBody(scaledSize, weight: weight)
        )
    }
}

private struct BilalPrimaryCTAModifier: ViewModifier {
    let isEnabled: Bool

    @ScaledMetric(relativeTo: .body) private var fontSize = Theme.Typography.bodySize
    @ScaledMetric(relativeTo: .body) private var ctaHeight = Theme.Spacing.ctaHeight

    func body(content: Content) -> some View {
        content
            .font(.bilalBody(fontSize, weight: .semibold))
            .tracking(Theme.Typography.bodyTracking)
            .foregroundStyle(isEnabled ? Color.black : Theme.Colors.buttonDisabledForeground)
            .frame(maxWidth: .infinity)
            .frame(minHeight: ctaHeight)
            .background(isEnabled ? Color.white : Theme.Colors.buttonDisabledBackground)
            .clipShape(Capsule())
    }
}

// MARK: - View Modifiers

extension View {
    func bilalScreenBackground() -> some View {
        background(Theme.Colors.background.ignoresSafeArea())
    }

    /// Faint edge vignette for full-screen atmospheric text screens. Darkens the
    /// corners just enough to seat centered text in the black. No interaction impact.
    func bilalEdgeVignette() -> some View {
        overlay(
            GeometryReader { geo in
                RadialGradient(
                    colors: [.clear, .black.opacity(Theme.Layout.vignetteOpacity)],
                    center: .center,
                    startRadius: geo.size.width * Theme.Layout.vignetteInnerRadiusScale,
                    endRadius: geo.size.width * Theme.Layout.vignetteOuterRadiusScale
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        )
    }

    func bilalHeroText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.heroSize,
            weight: Theme.Typography.heroWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .largeTitle
        ))
        .tracking(Theme.Typography.heroTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalTitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.titleSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title
        ))
        .tracking(Theme.Typography.titleTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalCommitmentHeadlinePrimaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.commitmentHeadlineSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .largeTitle
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalCommitmentHeadlineSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.commitmentHeadlineSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .largeTitle
        ))
        .foregroundStyle(Theme.Colors.commitmentSecondaryGray)
    }

    func bilalPersonalizedHeadlinePrimaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.personalizedHeadlineSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalPersonalizedHeadlineSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.personalizedHeadlineSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title
        ))
        .foregroundStyle(Theme.Colors.commitmentSecondaryGray)
    }

    func bilalCommitmentLoadingText(isReady: Bool) -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.commitmentLoadingSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .footnote
        ))
        .foregroundStyle(
            isReady ? Theme.Colors.commitmentLoadingReady : Theme.Colors.textDisabled
        )
    }

    func bilalHeadingText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.headingSize,
            weight: Theme.Typography.headingWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
        .tracking(Theme.Typography.headingTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalHomeGoalText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.homeGoalSize,
            weight: .bold,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    /// Elevated card surface — #0A0A0A fill, 0.5pt #1A1A1A border, 16pt radius.
    func bilalElevatedCard(inset: CGFloat = 16) -> some View {
        padding(inset)
            .background(Theme.Colors.surfaceElevated)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card)
                    .stroke(Theme.Colors.borderElevated, lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card))
    }

    func bilalBodyText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
        .tracking(Theme.Typography.bodyTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalBodySecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
        .tracking(Theme.Typography.bodyTracking)
        .foregroundStyle(Theme.Colors.textSecondary)
    }

    func bilalCaptionText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.captionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textTertiary)
    }

    func bilalSplashSubtitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.welcomeAccountabilityTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textInactive)
    }

    func bilalSplashTapHintText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.prayerDotLabelSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption2
        ))
        .tracking(Theme.Typography.welcomeAccountabilityTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textWheelFar)
    }

    func bilalSplashAppNameText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.splashAppNameSize,
            weight: Theme.Typography.heroWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .largeTitle
        ))
        .tracking(Theme.Typography.heroTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalOverlaySerifTitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.nameInputSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalOverlaySerifSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.overlaySerifSecondarySize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.textMuted)
    }

    func bilalMilestoneBodyText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.overlaySerifBodySize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title3
        ))
        .foregroundStyle(Theme.Colors.textMuted)
    }

    func bilalWeeklyReviewTitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.weeklyReviewTitleSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalWeeklyReviewDayLabelText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.prayerDotLabelSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .caption2
        ))
        .foregroundStyle(Theme.Colors.homeTimeContext)
    }

    func bilalTutorialCalloutPrimaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.tutorialCalloutPrimarySize,
            weight: Theme.Typography.semiboldWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title3
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalTutorialCalloutSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.textMuted)
    }

    func bilalSettingsIcon() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.settingsIconSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.textTertiary)
    }

    func bilalBodySemiboldText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.semiboldWeight,
            relativeTo: .body
        ))
        .tracking(Theme.Typography.bodyTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalNotifFooterText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.notifFooterSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .footnote
        ))
        .tracking(Theme.Typography.notifFooterTracking)
    }

    func bilalOnboardingNavChevron() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.onboardingNavChevronSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.textDisabled)
    }

    func bilalPrayerPillLabelText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.prayerDotLabelSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .caption2
        ))
        .tracking(Theme.Typography.welcomeAccountabilityTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textSecondary)
    }

    func bilalCheckmarkGlyphText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Layout.checkmarkSize,
            weight: Theme.Typography.semiboldWeight,
            relativeTo: .largeTitle
        ))
    }

    func bilalTimePickerWheelText(
        size: CGFloat,
        weight: Font.Weight,
        color: Color,
        opacity: Double = 1
    ) -> some View {
        modifier(BilalScaledFontModifier(
            size: size,
            weight: weight,
            relativeTo: .body
        ))
        .foregroundStyle(color)
        .opacity(opacity)
    }

    func bilalSettingsCheckmarkIcon() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.subSize,
            weight: Theme.Typography.semiboldWeight,
            relativeTo: .subheadline
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalBodySubText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.subSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .subheadline
        ))
        .tracking(Theme.Typography.bodyTracking)
        .foregroundStyle(Theme.Colors.textSecondary)
    }

    func bilalPillLabelText(isSelected: Bool) -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: isSelected ? Theme.Typography.semiboldWeight : Theme.Typography.bodyWeight,
            relativeTo: .body
        ))
    }

    func bilalPillSelectedLabelText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.semiboldWeight,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.buttonPrimaryForeground)
    }

    func bilalTimePickerColonText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.timePickerCenterSize,
            weight: Theme.Typography.semiboldWeight,
            relativeTo: .title
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalSelectionPillChrome(isSelected: Bool) -> some View {
        overlay(
            Capsule()
                .stroke(
                    isSelected ? Theme.Colors.pillSelectedStroke : Theme.Colors.pillBorderUnselected,
                    lineWidth: Theme.Border.widthDefault
                )
        )
    }

    func bilalHomeWordmarkText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.captionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.homeLabel)
    }

    func bilalHomeDateText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.homeDateSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .footnote
        ))
        .foregroundStyle(Theme.Colors.textTertiary)
    }

    func bilalHomeCountdownText(urgency: HomeCountdownUrgency) -> some View {
        modifier(BilalScaledFontModifier(
            size: urgency == .activeWindow
                ? Theme.Typography.homeCountdownActiveSize
                : Theme.Typography.homeTimeContextSize,
            weight: urgency == .activeWindow ? Theme.Typography.semiboldWeight : Theme.Typography.bodyWeight,
            relativeTo: .footnote
        ))
        .foregroundStyle(countdownForeground(for: urgency))
    }

    private func countdownForeground(for urgency: HomeCountdownUrgency) -> Color {
        switch urgency {
        case .distant:
            Theme.Colors.textDisabled
        case .imminent:
            Theme.Colors.textSecondary
        case .activeWindow:
            Theme.Colors.textPrimary.opacity(0.7)
        }
    }

    func bilalHomeStreakNumberText(isCompact: Bool) -> some View {
        modifier(BilalScaledFontModifier(
            size: isCompact
                ? Theme.Typography.homeStreakCompactSize
                : Theme.Typography.streakNumberSize,
            weight: Theme.Typography.heroWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: isCompact ? .title : .largeTitle
        ))
        .tracking(Theme.Typography.streakNumberTracking)
        .foregroundStyle(isCompact ? Theme.Colors.textDisabled : Theme.Colors.textPrimary)
    }

    func bilalHomeSectionLabelText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.captionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.homeLabel)
    }

    func bilalHomeZeroStreakLabelText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.captionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textInactive)
    }

    func bilalStreakEmptySerifText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.streakEmptySerifSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .subheadline
        ))
        .foregroundStyle(Theme.Colors.textInactive)
    }

    func bilalStreakEmptySerifSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.streakEmptySerifSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .subheadline
        ))
        .foregroundStyle(Theme.Colors.streakEmptySecondary)
    }

    func bilalStreakEmptyFooterText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.streakEmptyFooterTracking)
        .foregroundStyle(Theme.Colors.streakGridEmptyLabel)
    }

    func bilalMilestoneHundredPersonalText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.milestoneHundredPersonalSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .caption2
        ))
        .tracking(Theme.Typography.milestoneHundredPersonalTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textDisabled)
    }

    func bilalHomeWindowClosedText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.captionSize,
            weight: Theme.Typography.captionWeight,
            relativeTo: .caption
        ))
        .tracking(Theme.Typography.captionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textInactive)
    }

    func bilalSettingsMetaText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.settingsMetaSize,
            weight: Theme.Typography.bodyWeight,
            relativeTo: .caption
        ))
        .foregroundStyle(Theme.Colors.homeTimeContext)
    }

    func bilalPersonalizedBridgeText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.subSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .subheadline
        ))
        .foregroundStyle(Theme.Colors.textSecondary)
    }

    func bilalPersonalizedResponseText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.personalizedResponseSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title3
        ))
        .tracking(Theme.Typography.personalizedResponseTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalNameEntryTitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.nameEntryTitleSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalNameEntryDisplayText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.nameEntryDisplaySize,
            weight: Theme.Typography.heroWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .largeTitle
        ))
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    func bilalNameEntryCaptionText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.nameEntryCaptionSize,
            weight: Theme.Typography.captionWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .caption2
        ))
        .tracking(Theme.Typography.nameEntryCaptionTracking)
        .textCase(.uppercase)
        .foregroundStyle(Theme.Colors.textInactive)
    }

    func bilalWelcomeDeclarationText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.welcomeDeclarationSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
    }

    func bilalWelcomeAccountabilityText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.welcomeAccountabilitySize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .caption2
        ))
        .tracking(Theme.Typography.welcomeAccountabilityTracking)
        .textCase(.uppercase)
    }

    func bilalDifferentiatorComparisonText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.differentiatorComparisonSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .subheadline
        ))
    }

    func bilalDifferentiatorClaimText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.differentiatorClaimSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title3
        ))
    }

    func bilalStakesPrimaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.stakesPrimarySize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
    }

    func bilalStakesSecondaryText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.stakesSecondarySize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title3
        ))
    }

    func bilalStakesTapHintText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.stakesTapHintSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .caption
        ))
    }

    func bilalRulesTitleText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.welcomeDeclarationSize,
            weight: Theme.Typography.titleWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .title2
        ))
    }

    func bilalRulesItemText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.rulesRuleSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .body
        ))
    }

    func bilalRulesDeclarationText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.rulesDeclarationSize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .footnote
        ))
        .italic()
    }

    /// Short emotional body line — serif at body scale (e.g. streak preview footer).
    func bilalSerifBodyText() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.bodySize,
            weight: Theme.Typography.bodyWeight,
            design: Theme.Typography.displayDesign,
            relativeTo: .body
        ))
        .tracking(Theme.Typography.bodyTracking)
        .foregroundStyle(Theme.Colors.textPrimary)
    }

    /// Prayer name inside the check-in ring — functional UI label, sans.
    func bilalRingPrayerNameText(isMissed: Bool) -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Layout.ringPrayerNameSize,
            weight: isMissed ? .regular : .semibold,
            design: Theme.Typography.bodyDesign,
            relativeTo: .footnote
        ))
        .italic(isMissed)
    }

    func bilalNameEntryContinueLabel() -> some View {
        modifier(BilalScaledFontModifier(
            size: Theme.Typography.nameEntryContinueSize,
            weight: Theme.Typography.semiboldWeight,
            design: Theme.Typography.bodyDesign,
            relativeTo: .body
        ))
        .foregroundStyle(Theme.Colors.buttonPrimaryForeground)
    }

    func bilalPrimaryCTAStyle(isEnabled: Bool = true) -> some View {
        modifier(BilalPrimaryCTAModifier(isEnabled: isEnabled))
    }
}

// MARK: - Primary CTA button style

/// Strips the system button chrome so `bilalPrimaryCTAStyle` renders pure white, not gray.
struct BilalPrimaryCTAButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Theme.Animation.tapPressScale : 1)
            .animation(.easeOut(duration: Theme.Animation.tapPressDuration), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == BilalPrimaryCTAButtonStyle {
    static var bilalPrimaryCTA: BilalPrimaryCTAButtonStyle { BilalPrimaryCTAButtonStyle() }
}

// MARK: - Preview

#Preview("Theme System") {
    VStack(alignment: .leading, spacing: Theme.Spacing.sectionGap) {
        Text("Bilal never missed.")
            .bilalCommitmentHeadlinePrimaryText()

        Text("Neither will you.")
            .bilalCommitmentHeadlineSecondaryText()

        Text(Theme.Copy.splashSubtitle)
            .bilalSplashSubtitleText()

        Text(Theme.Copy.honestQuestionTitle)
            .bilalTitleText()

        Text("2h 14m remaining")
            .bilalHomeCountdownText(urgency: .activeWindow)

        Text("42")
            .bilalHomeStreakNumberText(isCompact: false)

        HStack(spacing: Theme.Layout.streakCellGap) {
            RoundedRectangle(cornerRadius: Theme.Radius.streakCell)
                .fill(Theme.Colors.completed)
                .frame(width: Theme.Layout.streakCellSize, height: Theme.Layout.streakCellSize)

            RoundedRectangle(cornerRadius: Theme.Radius.streakCell)
                .fill(Theme.Colors.missed)
                .frame(width: Theme.Layout.streakCellSize, height: Theme.Layout.streakCellSize)
        }

        Text(Theme.Copy.honestBeHonest)
            .bilalPrimaryCTAStyle()
    }
    .padding(Theme.Spacing.screenPadding)
    .bilalScreenBackground()
}
