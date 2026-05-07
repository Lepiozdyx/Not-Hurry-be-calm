import SwiftUI
import UIKit

struct PauseReflectionStepView: View {
    @ObservedObject var viewModel: PauseTrainerViewModel
    let onContinue: () -> Void

    @FocusState private var thoughtFieldFocused: Bool

    @State private var reflectionKeyboardInset: CGFloat = 0

    private var reflectionKeyboardOpen: Bool { reflectionKeyboardInset > 0.5 }

    private var fieldBackground: Color {
        Color(red: 58 / 255, green: 42 / 255, blue: 74 / 255).opacity(0.92)
    }

    private var fieldCornerRadius: CGFloat {
        max(screenHeight * 0.024, 18)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Color.clear
                    .frame(width: geo.size.width, height: geo.size.height)
                    .contentShape(Rectangle())
                    .allowsHitTesting(reflectionKeyboardOpen)
                    .onTapGesture {
                        dismissReflectionKeyboard()
                    }

                VStack(alignment: .center, spacing: screenHeight * 0.018) {
                Text("Do you really need this now?")
                    .font(.custom("Georgia", size: screenHeight * 0.032))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, screenHeight * 0.028)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissReflectionKeyboard()
                    }

                Text("My thought...")
                    .font(.custom("Inter", size: screenHeight * 0.015))
                    .foregroundStyle(Color.white.opacity(0.52))
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissReflectionKeyboard()
                    }

                TextField(
                    "",
                    text: $viewModel.reflectionThought,
                    prompt:
                        Text("Type here...")
                            .font(.custom("Inter", size: screenHeight * 0.019))
                            .foregroundStyle(Color.white.opacity(0.38)),
                    axis: .vertical
                )
                .focused($thoughtFieldFocused)
                .font(.custom("Inter", size: screenHeight * 0.02))
                .foregroundStyle(.white)
                .lineLimit(5 ... 12)
                .frame(maxWidth: .infinity, minHeight: screenHeight * 0.17, alignment: .topLeading)
                .padding(screenHeight * 0.02)
                .background(fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: fieldCornerRadius, style: .continuous)
                        .stroke(Color.black.opacity(0.35), lineWidth: 1)
                )

                Button(action: onContinue) {
                    Text("Continue")
                        .font(.custom("Inter", size: screenHeight * 0.025))
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: max(screenHeight * 0.069, 52))
                        .background(
                            LinearGradient(
                                colors: [Color("gradient_1"), Color("gradient_2")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(
                            color: Color("gradient_1").opacity(0.62),
                            radius: screenHeight * 0.022,
                            x: 0,
                            y: 5
                        )
                }
                .buttonStyle(.plain)
                .padding(.top, screenHeight * 0.024)
                .padding(.bottom, screenHeight * 0.028)
                }
                .frame(width: geo.size.width, alignment: .top)
                .padding(.top, reflectionKeyboardOpen ? geo.safeAreaInsets.top + screenHeight * 0.014 : screenHeight * 0.2)
                .padding(.bottom, reflectionKeyboardOpen ? reflectionKeyboardInset : 0)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            let inset = KeyboardBottomInset.fromNotification(note)
            animateReflectionKeyboard(with: note) {
                reflectionKeyboardInset = inset
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { note in
            let v = KeyboardBottomInset.fromNotification(note)
            guard v > 0 else { return }
            animateReflectionKeyboard(with: note) {
                reflectionKeyboardInset = max(reflectionKeyboardInset, v)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { note in
            animateReflectionKeyboard(with: note) {
                reflectionKeyboardInset = 0
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            if reflectionKeyboardInset != 0 {
                reflectionKeyboardInset = 0
            }
        }
    }

    private func dismissReflectionKeyboard() {
        thoughtFieldFocused = false
        UIApplication.dismissKeyboard()
    }

    private func animateReflectionKeyboard(with notification: Notification, updates: @escaping () -> Void) {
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
}

#Preview {
    ZStack {
        Color(red: 26 / 255, green: 11 / 255, blue: 46 / 255).ignoresSafeArea()
        PauseReflectionStepView(viewModel: PauseTrainerViewModel(), onContinue: {})
            .padding(.horizontal, ScreenMetrics.screenHeight * 0.024)
    }
}
