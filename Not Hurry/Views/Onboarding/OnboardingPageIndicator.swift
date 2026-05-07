import SwiftUI

struct OnboardingPageIndicator: View {
    let currentPage: Int
    let totalPages: Int

    var body: some View {
        HStack(spacing: screenHeight * 0.008) {
            ForEach(0..<totalPages, id: \.self) { index in
                Capsule()
                    .fill(indicatorFill(isActive: index == currentPage))
                    .frame(
                        width: index == currentPage ? screenHeight * 0.024 : screenHeight * 0.01,
                        height: screenHeight * 0.01
                    )
                    .shadow(
                        color: index == currentPage ? Color("gradient_1").opacity(0.7) : .clear,
                        radius: index == currentPage ? screenHeight * 0.012 : 0,
                        x: 0,
                        y: 0
                    )
            }
        }
        .animation(.easeInOut(duration: 0.25), value: currentPage)
    }

    private func indicatorFill(isActive: Bool) -> AnyShapeStyle {
        if isActive {
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color("gradient_1"), Color("gradient_2")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }

        return AnyShapeStyle(Color.white.opacity(0.28))
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        OnboardingPageIndicator(currentPage: 1, totalPages: 4)
    }
}
