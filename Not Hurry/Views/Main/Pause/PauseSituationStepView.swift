import SwiftUI
import UIKit

struct PauseSituationStepView: View {
    @ObservedObject var viewModel: PauseTrainerViewModel

    private enum SituationFocus: Hashable {
        case text
    }

    @FocusState private var situationFocus: SituationFocus?

    private var canStartPause: Bool {
        !viewModel.situationText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var fieldBackground: Color {
        Color(red: 58 / 255, green: 42 / 255, blue: 74 / 255)
    }

    private var situationPrompt: Text {
        Text("What's happening...")
            .font(.custom("Georgia", size: screenHeight * 0.018))
            .foregroundStyle(Color.white.opacity(0.42))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.022) {
            TextField("", text: $viewModel.situationText, prompt: situationPrompt, axis: .vertical)
                .focused($situationFocus, equals: .text)
                .font(.custom("Georgia", size: screenHeight * 0.02))
                .foregroundStyle(.white)
                .lineLimit(3...7)
                .padding(screenHeight * 0.018)
                .background(fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: screenHeight * 0.018, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: screenHeight * 0.018, style: .continuous)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissSituationKeyboard()
                    }

                pauseStartButton
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func dismissSituationKeyboard() {
        situationFocus = nil
        UIApplication.dismissKeyboard()
    }

    private var pauseButtonCornerRadius: CGFloat {
        screenHeight * 0.035
    }

    private var pauseStartButton: some View {
        Button {
            viewModel.startExercise()
        } label: {
            HStack(spacing: screenHeight * 0.014) {
                Text("⏸️")
                    .font(.system(size: screenHeight * 0.028))

                Text("PAUSE 10 sec")
                    .font(.custom("Georgia", size: screenHeight * 0.026))
                    .foregroundStyle(Color.black)
            }
            .frame(height: max(screenHeight * 0.1, 52))
            .frame(maxWidth: screenWidth * 0.7, alignment: .center)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [Color("gradient_1"), Color("gradient_2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    if !canStartPause {
                        RoundedRectangle(cornerRadius: pauseButtonCornerRadius, style: .continuous)
                            .fill(Color.black.opacity(0.52))
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: pauseButtonCornerRadius, style: .continuous))
            .shadow(
                color: pauseButtonGlowColor,
                radius: screenHeight * 0.021,
                x: 0,
                y: screenHeight * 0.007
            )
        }
        .buttonStyle(.plain)
        .disabled(!canStartPause)
    }

    /// Active: яркое свечение; выключено — тот же «тип» свечения, но темнее и слабее (как затемнённая кнопка).
    private var pauseButtonGlowColor: Color {
        if canStartPause {
            Color("gradient_1").opacity(0.65)
        } else {
            Color(red: 0.52, green: 0.26, blue: 0.06).opacity(0.58)
        }
    }
}

#Preview {
    ZStack {
        Color(red: 26 / 255, green: 11 / 255, blue: 46 / 255).ignoresSafeArea()
        PauseSituationStepView(viewModel: PauseTrainerViewModel())
            .padding(.horizontal, ScreenMetrics.screenHeight * 0.024)
    }
}
