import SwiftUI
import UIKit

private enum RushOutcomeField: Hashable {
    case gain
    case loss
}

struct RushedFlowSheetView: View {
    @EnvironmentObject private var journalStore: JournalEntriesStore

    let reasons: [String]
    let onClose: () -> Void
    let onComplete: () -> Void

    private let triggerOptions = ["Deadline", "Fear", "Habit", "Pressure", "Anxiety"]

    @State private var phase = RushedSheetPhase.whatHappened
    @State private var selectedReason: String?
    @State private var selectedTrigger: String?
    @State private var gainText = ""
    @State private var lossText = ""

    @FocusState private var outcomeFocus: RushOutcomeField?

    /// Подъём окна Outcome при появлении клавиатуры: смещение карточки вверх (pt). Настраивается здесь.
    private var outcomeSheetLiftHeightPoints: CGFloat { screenHeight * 0.1 }

    @State private var outcomeKeyboardBottomInset: CGFloat = 0

    private var outcomeSheetLifted: Bool { outcomeKeyboardBottomInset > 0.5 }

    private var sheetTitle: String {
        switch phase {
        case .whatHappened: "What happened?"
        case .trigger: "Trigger"
        case .outcome: "Outcome"
        }
    }

    private var horizontalPadding: CGFloat {
        screenHeight * 0.03
    }

    private var outcomePrompt: Text {
        Text("Type here...")
            .font(.custom("Georgia", size: screenHeight * 0.018))
            .foregroundStyle(Color.white.opacity(0.42))
    }

    private var fieldBackground: Color {
        Color(red: 58 / 255, green: 42 / 255, blue: 74 / 255)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.clear
                    .frame(width: geo.size.width, height: geo.size.height)
                    .allowsHitTesting(false)

                if phase == .outcome {
                    outcomeLayer(size: geo.size, safeTop: geo.safeAreaInsets.top)
                } else {
                    compactLayer(width: geo.size.width, height: geo.size.height)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            let inset = KeyboardBottomInset.fromNotification(note)
            animateOutcomeKeyboard(with: note) {
                outcomeKeyboardBottomInset = inset
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
            let v = KeyboardBottomInset.fromNotification(note)
            guard v > 0 else { return }
            animateOutcomeKeyboard(with: note) {
                outcomeKeyboardBottomInset = max(outcomeKeyboardBottomInset, v)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { note in
            animateOutcomeKeyboard(with: note) {
                outcomeKeyboardBottomInset = 0
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            if outcomeKeyboardBottomInset != 0 {
                outcomeKeyboardBottomInset = 0
            }
        }
        .onChange(of: phase) { _, newPhase in
            if newPhase != .outcome {
                outcomeFocus = nil
                outcomeKeyboardBottomInset = 0
                UIApplication.dismissKeyboard()
            }
        }
    }

    private func compactLayer(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
                .allowsHitTesting(false)

            compactCard
                .frame(width: width)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: width, height: height, alignment: .bottom)
    }

    private var compactCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
                .padding(.horizontal, horizontalPadding)
                .padding(.top, screenHeight * 0.03)

            phaseMiddleCompact

            footerBlock(expandedOutcome: false)
                .padding(.horizontal, horizontalPadding)
                .padding(.top, screenHeight * 0.012)
                .padding(.bottom, screenHeight * 0.045)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(sheetBackground)
    }

    @ViewBuilder
    private var phaseMiddleCompact: some View {
        if phase == .whatHappened {
            chipGrid(options: reasons, selection: $selectedReason)
                .padding(.horizontal, horizontalPadding)
                .padding(.top, screenHeight * 0.024)
        } else if phase == .trigger {
            chipGrid(options: triggerOptions, selection: $selectedTrigger)
                .padding(.horizontal, horizontalPadding)
                .padding(.top, screenHeight * 0.024)
        }
    }

    @ViewBuilder
    private func outcomeFormBody(expandedOutcome: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            headerRow
                .padding(.horizontal, horizontalPadding)
                .padding(.top, expandedOutcome ? screenHeight * 0.018 : screenHeight * 0.03)

            VStack(alignment: .leading, spacing: screenHeight * 0.014) {
                outcomeSection

                footerBlock(expandedOutcome: expandedOutcome)
                    .padding(.top, screenHeight * 0.012)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.top, expandedOutcome ? screenHeight * 0.012 : screenHeight * 0.024)
            .padding(.bottom, expandedOutcome ? screenHeight * 0.006 : screenHeight * 0.012)
        }
        .padding(.bottom, expandedOutcome ? screenHeight * 0.014 : screenHeight * 0.045)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(minHeight: expandedOutcome ? screenHeight * 0.42 : 0)
        .background(sheetBackground)
        .clipShape(RoundedRectangle(cornerRadius: screenHeight * 0.04, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: screenHeight * 0.04, style: .continuous))
        .onTapGesture {
            guard expandedOutcome else { return }
            dismissOutcomeKeyboard()
        }
    }

    private func outcomeLayer(size: CGSize, safeTop: CGFloat) -> some View {
        let width = size.width
        let h = size.height
        let sh = screenHeight
        let compactPanelMaxHeight = min(h * 0.62, sh * 0.68)
        let liftedPanelMaxHeight = min(h * 0.78, h - safeTop - sh * 0.06)

        return ZStack(alignment: .bottom) {
            Color.clear
                .frame(width: width, height: h)
                .contentShape(Rectangle())
                .allowsHitTesting(outcomeSheetLifted)
                .onTapGesture {
                    dismissOutcomeKeyboard()
                }

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                    .allowsHitTesting(false)

                ScrollView {
                    outcomeFormBody(expandedOutcome: outcomeSheetLifted)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: outcomeSheetLifted ? liftedPanelMaxHeight : compactPanelMaxHeight,
                    alignment: .top
                )
            }
            .frame(width: width, height: h, alignment: .bottom)
            .offset(y: outcomeSheetLifted ? -outcomeSheetLiftHeightPoints : 0)
        }
        .frame(width: width, height: h)
    }

    private func animateOutcomeKeyboard(with notification: Notification, updates: @escaping () -> Void) {
        let duration = (notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        let curveRaw = (notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.intValue ?? UIView.AnimationCurve.easeInOut.rawValue
        let curve = UIView.AnimationCurve(rawValue: curveRaw) ?? .easeInOut
        let animation: Animation = switch curve {
        case .easeInOut: .easeInOut(duration: duration)
        case .easeIn: .easeIn(duration: duration)
        case .easeOut: .easeOut(duration: duration)
        case .linear: .linear(duration: duration)
        @unknown default: .easeOut(duration: duration)
        }
        withAnimation(animation, updates)
    }

    private func dismissOutcomeKeyboard() {
        outcomeFocus = nil
        UIApplication.dismissKeyboard()
    }

    private var headerRow: some View {
        HStack(alignment: .center) {
            Text(sheetTitle)
                .font(.custom("Georgia", size: screenHeight * 0.032))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
                .onTapGesture {
                    guard phase == .outcome else { return }
                    dismissOutcomeKeyboard()
                }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: screenHeight * 0.02, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: screenHeight * 0.05, height: screenHeight * 0.05)
                    .background(Color.white.opacity(0.12))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private func chipGrid(options: [String], selection: Binding<String?>) -> some View {
        FlowLayout(spacing: screenHeight * 0.012, lineSpacing: screenHeight * 0.012) {
            ForEach(options, id: \.self) { option in
                Button {
                    selection.wrappedValue = option
                } label: {
                    Text(option)
                        .font(.custom("Inter", size: screenHeight * 0.02))
                        .foregroundStyle(selection.wrappedValue == option ? .black : .white.opacity(0.9))
                        .padding(.horizontal, screenHeight * 0.025)
                        .padding(.vertical, screenHeight * 0.013)
                        .background {
                            if selection.wrappedValue == option {
                                LinearGradient(
                                    colors: [Color("gradient_1"), Color("gradient_2")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            } else {
                                Color.white.opacity(0.12)
                            }
                        }
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(selection.wrappedValue == option ? 0 : 0.12), lineWidth: 1)
                        )
                        .shadow(
                            color: selection.wrappedValue == option ? Color("gradient_1").opacity(0.5) : .clear,
                            radius: selection.wrappedValue == option ? screenHeight * 0.015 : 0,
                            x: 0,
                            y: 0
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var outcomeSection: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.014) {
            outcomeField(title: "What did you gain?", text: $gainText, field: .gain)
            outcomeField(title: "What did you lose?", text: $lossText, field: .loss)
        }
    }

    private func outcomeField(title: String, text: Binding<String>, field: RushOutcomeField) -> some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.01) {
            Text(title)
                .font(.custom("Inter", size: screenHeight * 0.02))
                .foregroundStyle(.white)
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissOutcomeKeyboard()
                }

            TextField("", text: text, prompt: outcomePrompt, axis: .vertical)
                .focused($outcomeFocus, equals: field)
                .font(.custom("Georgia", size: screenHeight * 0.02))
                .foregroundStyle(.white)
                .lineLimit(3 ... 8)
                .padding(screenHeight * 0.018)
                .background(fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: screenHeight * 0.018, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: screenHeight * 0.018, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
        }
    }

    private func footerBlock(expandedOutcome: Bool) -> some View {
        Group {
            switch phase {
            case .whatHappened:
                gradientFooterButton(title: "Next", isActive: selectedReason != nil) {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        phase = .trigger
                    }
                }
            case .trigger:
                gradientFooterButton(title: "Next", isActive: selectedTrigger != nil) {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        phase = .outcome
                    }
                }
            case .outcome:
                gradientFooterButton(title: "Save Entry", isActive: true) {
                    let day = Calendar.current.startOfDay(for: Date())
                    journalStore.addEntry(
                        kind: .rush,
                        dayStart: day,
                        whatHappened: selectedReason ?? "",
                        trigger: selectedTrigger ?? "",
                        outcomeGain: gainText,
                        outcomeLoss: lossText
                    )
                    onComplete()
                }
            }
        }
        .padding(.vertical, expandedOutcome ? screenHeight * 0.014 : screenHeight * 0.035)
    }

    private func gradientFooterButton(title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Inter", size: screenHeight * 0.025))
                .foregroundStyle(isActive ? .black : .black.opacity(0.65))
                .frame(maxWidth: .infinity)
                .frame(height: screenHeight * 0.07)
                .background(
                    LinearGradient(
                        colors: [Color("gradient_1"), Color("gradient_2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: Color("gradient_1").opacity(0.45), radius: screenHeight * 0.02, x: 0, y: 0)
                .opacity(isActive ? 1 : 0.55)
        }
        .buttonStyle(.plain)
        .disabled(!isActive)
    }

    private var sheetBackground: some View {
        RoundedRectangle(cornerRadius: screenHeight * 0.04, style: .continuous)
            .fill(Color(red: 40 / 255, green: 12 / 255, blue: 67 / 255))
            .overlay(
                RoundedRectangle(cornerRadius: screenHeight * 0.04, style: .continuous)
                    .stroke(Color("gradient_1").opacity(0.3), lineWidth: 1)
            )
    }
}

#Preview {
    ZStack {
        Image("appBG")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

        Color.black.opacity(0.5).ignoresSafeArea()

        RushedFlowSheetView(
            reasons: ["Running late", "Ate too fast", "Reacted emotionally", "Scrolling", "Custom"],
            onClose: {},
            onComplete: {}
        )
        .environmentObject(JournalEntriesStore())
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
