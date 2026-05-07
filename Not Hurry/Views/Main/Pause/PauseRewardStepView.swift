import SwiftUI

struct PauseRewardStepView: View {
    let onDone: () -> Void

    @State private var rippleExpand = false
    @State private var iceGlow = false

    private let autoDismissSeconds: UInt64 = 3

    var body: some View {
        ZStack {
            rewardRipples

            VStack(spacing: 0) {
                Spacer(minLength: screenHeight * 0.04)

                VStack(spacing: screenHeight * 0.022) {
                    Text("🧊")
                        .font(.system(size: screenHeight * 0.12))
                        .scaleEffect(iceGlow ? 1.06 : 1.0)
                        .shadow(color: Color("gradient_1").opacity(0.45), radius: 22, x: 0, y: 0)
                        .shadow(color: Color.white.opacity(0.25), radius: 8, x: 0, y: 2)
                        .animation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true), value: iceGlow)

                    Text("+1 Calm Point")
                        .font(.custom("Georgia", size: screenHeight * 0.038))
                        .foregroundStyle(Color("gradient_1"))

                    Text("You created space between impulse and action")
                        .font(.custom("Inter", size: screenHeight * 0.02))
                        .foregroundStyle(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, screenHeight * 0.06)
                        .padding(.top, screenHeight * 0.008)
                }
                .frame(maxWidth: .infinity)

                Spacer(minLength: screenHeight * 0.04)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            rippleExpand = true
            iceGlow = true
        }
        .task {
            try? await Task.sleep(for: .seconds(autoDismissSeconds))
            onDone()
        }
    }

    private var rewardRipples: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(Color("gradient_1").opacity(0.22), lineWidth: 2)
                    .scaleEffect(rippleExpand ? 2.85 + CGFloat(index) * 0.28 : 0.9)
                    .opacity(rippleExpand ? 0 : 0.48)
                    .animation(
                        .easeOut(duration: 2.25)
                            .repeatForever(autoreverses: false)
                            .delay(Double(index) * 0.48),
                        value: rippleExpand
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    ZStack {
        Color(red: 26 / 255, green: 11 / 255, blue: 46 / 255).ignoresSafeArea()
        PauseRewardStepView(onDone: {})
    }
}
