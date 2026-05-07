import SwiftUI

struct RushedActionButton: View {
    let action: () -> Void

    private var rowHeight: CGFloat {
        max(screenHeight * 0.1, 52)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: screenHeight * 0.017) {
                Text("🛑")
                    .font(.system(size: screenHeight * 0.031))

                Text("I Feel Rushed")
                    .font(.custom("Georgia", size: screenHeight * 0.026))
                    .foregroundStyle(.black)
            }
            .frame( maxWidth: screenWidth * 0.7)
            .frame(height: rowHeight)
            .background(
                LinearGradient(
                    colors: [Color("gradient_1"), Color("gradient_2")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: screenHeight*0.035))
            .shadow(color: Color("gradient_1").opacity(0.6), radius: screenHeight * 0.035, x: 0)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    RushedActionButtonPreviewWrapper()
}

private struct RushedActionButtonPreviewWrapper: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            RushedActionButton(action: {})
                .padding(.horizontal, screenHeight * 0.052)
        }
    }
}
