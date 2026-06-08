import SwiftUI

// MARK: - NameEntryView

/// Silent keyboard capture — the typed name IS the interface.
struct NameEntryView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @FocusState private var isFocused: Bool
    @State private var userName = ""
    @State private var revealedCharCount = 0
    @State private var cursorOpacity: Double = 1
    @State private var nameDisplayScale: CGFloat = 1.0
    @State private var isSubmitting = false
    @State private var titleVisible = false

    var onSetName: (String) -> Void
    var onContinue: () -> Void
    var onBack: () -> Void

    var body: some View {
        ZStack {
            Theme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                headerSection

                Spacer()

                centerSection

                Spacer()

                continueButton
            }

            hiddenTextField
        }
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
        .onAppear {
            if reduceMotion {
                titleVisible = true
            } else {
                withAnimation(.easeOut(duration: Theme.Animation.nameQuestionReveal)) {
                    titleVisible = true
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.nameKeyboardDelay) {
                isFocused = true
            }
            startCursorBlink()
        }
        .onChange(of: userName) { _, newValue in
            syncRevealedCharacters(to: newValue.count)
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(spacing: 0) {
            OnboardingFormHeader(
                title: Theme.Copy.onboardingNavYourName,
                step: .nameEntry,
                onBack: onBack
            )

            Text(Theme.Copy.nameEntryTitle)
                .bilalNameEntryTitleText()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
                .padding(.top, Theme.Spacing.goalSectionTop)
                .opacity(titleVisible ? 1 : 0)
        }
    }

    private var centerSection: some View {
        VStack(spacing: Theme.Spacing.nameEntryCaptionGap) {
            nameDisplayRow
                .scaleEffect(nameDisplayScale)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(userName.isEmpty ? Theme.Copy.nameEntryTitle : userName)
                .accessibilityHint(Theme.Copy.nameEntryHint)

            if userName.count >= 1 {
                Text(Theme.Copy.nameEntryHint.uppercased())
                    .bilalNameEntryCaptionText()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: Theme.Animation.fadeTransition), value: userName.count >= 1)
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
    }

    private var nameDisplayRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(userName.enumerated()), id: \.offset) { index, character in
                Text(String(character))
                    .bilalNameEntryDisplayText()
                    .opacity(index < revealedCharCount ? 1 : 0)
                    .scaleEffect(index < revealedCharCount ? 1 : Theme.Animation.nameCharInitialScale)
                    .animation(
                        reduceMotion ? nil : Theme.Animation.nameCharSpring,
                        value: revealedCharCount
                    )
            }

            Text("|")
                .bilalNameEntryDisplayText()
                .opacity(cursorOpacity)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var continueButton: some View {
        Button(action: submit) {
            Text(Theme.Copy.nameEntryContinue)
                .bilalNameEntryContinueLabel()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Spacing.nameEntryContinueHeight)
                .background(Theme.Colors.buttonPrimaryBackground)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Theme.Spacing.screenPaddingHorizontal)
        .padding(.bottom, Theme.Spacing.onboardingCTABottom)
        .opacity(isContinueVisible ? 1 : 0)
        .offset(y: isContinueVisible ? 0 : Theme.Animation.nameContinueHiddenOffset)
        .allowsHitTesting(isContinueVisible && !isSubmitting)
        .animation(reduceMotion ? nil : Theme.Animation.nameContinueSpring, value: isContinueVisible)
    }

    private var hiddenTextField: some View {
        TextField("", text: $userName)
            .focused($isFocused)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .opacity(0)
            .frame(width: 0, height: 0)
            .accessibilityLabel(Theme.Copy.nameEntryTitle)
            .accessibilityHint(Theme.Copy.nameEntryHint)
            .onChange(of: userName) { _, newValue in
                if newValue.count > 24 {
                    userName = String(newValue.prefix(24))
                }
            }
    }

    // MARK: - State

    private var isContinueVisible: Bool {
        userName.trimmingCharacters(in: .whitespaces).count >= 2
    }

    // MARK: - Actions

    private func syncRevealedCharacters(to count: Int) {
        if count > revealedCharCount {
            withAnimation(reduceMotion ? nil : Theme.Animation.nameCharSpring) {
                revealedCharCount = count
            }
        } else {
            revealedCharCount = count
        }
    }

    private func startCursorBlink() {
        guard !reduceMotion else {
            cursorOpacity = 1
            return
        }

        withAnimation(
            .easeInOut(duration: Theme.Animation.nameCursorBlinkDuration)
                .repeatForever(autoreverses: true)
        ) {
            cursorOpacity = 0
        }
    }

    private func submit() {
        guard isContinueVisible, !isSubmitting else { return }

        let trimmedName = userName.trimmingCharacters(in: .whitespaces)
        isSubmitting = true
        isFocused = false

        if reduceMotion {
            onSetName(trimmedName)
            onContinue()
            return
        }

        withAnimation(.easeOut(duration: Theme.Animation.nameSubmitBreathUpDuration)) {
            nameDisplayScale = Theme.Animation.nameSubmitBreathScale
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.nameSubmitBreathUpDuration) {
            withAnimation(.easeOut(duration: Theme.Animation.nameSubmitBreathDownDuration)) {
                nameDisplayScale = 1.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + Theme.Animation.nameSubmitNavigateDelay) {
            onSetName(trimmedName)
            onContinue()
        }
    }
}

// MARK: - Preview

#Preview("Name Entry") {
    NameEntryView(
        onSetName: { _ in },
        onContinue: {},
        onBack: {}
    )
}
