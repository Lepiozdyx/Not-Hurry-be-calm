import SwiftUI

struct OnboardingActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Inter", size: screenHeight * 0.022))
                .fontWeight(.semibold)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity)
                .frame(height: screenHeight * 0.065)
                .background(
                    LinearGradient(
                        colors: [Color("gradient_1"), Color("gradient_2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: Color("gradient_1").opacity(0.45), radius: screenHeight * 0.018, x: 0, y: 0)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        OnboardingActionButton(title: "Next", action: {})
            .padding()
    }
}
