import SwiftUI
import UIKit

struct PauseBreathingExerciseView: View {
    @ObservedObject var viewModel: PauseTrainerViewModel

    @AppStorage("notHurry.breathingHapticsEnabled") private var breathingHapticsEnabled = true

    private var ringDiameter: CGFloat {
        screenHeight * 0.34
    }

    var body: some View {
        VStack(spacing: screenHeight * 0.028) {
            Spacer(minLength: screenHeight * 0.04)

            ZStack {
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [Color("gradient_1"), Color("gradient_2")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: screenHeight * 0.004
                    )
                    .frame(width: ringDiameter, height: ringDiameter)
                    .scaleEffect(viewModel.circleScale)
                    .shadow(color: Color("gradient_1").opacity(0.72), radius: screenHeight * 0.014, x: 0, y: 0)
                    .shadow(color: Color("gradient_1").opacity(0.52), radius: screenHeight * 0.028, x: 0, y: 0)
                    .shadow(color: Color("gradient_1").opacity(0.34), radius: screenHeight * 0.045, x: 0, y: 0)
                    .shadow(color: Color("gradient_1").opacity(0.18), radius: screenHeight * 0.065, x: 0, y: 0)

                Text(viewModel.breathPhase.circleLabel)
                    .font(.custom("Georgia", size: screenHeight * 0.03))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: Color.black.opacity(0.4), radius: 8, x: 0, y: 3)
                    .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 1)
                    .animation(.easeInOut(duration: 0.55), value: viewModel.breathPhase)
                    .contentTransition(.opacity)
            }
            .frame(height: ringDiameter * 1.15)

            Text("Breathe with the circle")
                .font(.custom("Inter", size: screenHeight * 0.02))
                .foregroundStyle(.white.opacity(0.85))

            Text("Inhale • Hold • Exhale")
                .font(.custom("Inter", size: screenHeight * 0.015))
                .foregroundStyle(.white.opacity(0.45))

            Spacer(minLength: screenHeight * 0.06)
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .onChange(of: viewModel.breathingHapticPulseID) { _, _ in
            guard breathingHapticsEnabled else { return }
            guard let moment = viewModel.breathingHapticMoment else { return }
            playBreathingHaptic(moment)
        }
    }

    private func playBreathingHaptic(_ moment: PauseBreathingHapticMoment) {
        switch moment {
        case .inhaleStart:
            let g = UIImpactFeedbackGenerator(style: .light)
            g.prepare()
            g.impactOccurred(intensity: 1)
        case .holdStart:
            let g = UIImpactFeedbackGenerator(style: .rigid)
            g.prepare()
            g.impactOccurred(intensity: 1)
        case .exhaleStart:
            let g = UIImpactFeedbackGenerator(style: .medium)
            g.prepare()
            g.impactOccurred(intensity: 1)
        case .cycleEnd:
            let g = UINotificationFeedbackGenerator()
            g.prepare()
            g.notificationOccurred(.success)
        }
    }
}

#Preview {
    ZStack {
        Color(red: 26 / 255, green: 11 / 255, blue: 46 / 255).ignoresSafeArea()
        let vm = PauseTrainerViewModel()
        PauseBreathingExerciseView(viewModel: vm)
    }
}
