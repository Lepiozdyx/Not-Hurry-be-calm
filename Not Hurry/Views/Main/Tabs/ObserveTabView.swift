import SwiftUI

struct ObserveTabView: View {
    @Binding var isRushedFlowPresented: Bool
    @Binding var rushedFlowSessionID: UUID

    @State private var dailyQuote = ObserveDailyQuote.currentText()

    var body: some View {
        VStack(spacing: 0) {
            Text("\"\(dailyQuote)\"")
                .font(.custom("Inter", size: screenHeight * 0.02))
                .italic()
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, screenHeight * 0.033)
                .offset(y: screenHeight * 0.2)

            Spacer(minLength: 0)

            RushedActionButton {
                rushedFlowSessionID = UUID()
                withAnimation(.easeInOut(duration: 0.22)) {
                    isRushedFlowPresented = true
                }
            }
            .padding(.horizontal, screenHeight * 0.052)

            Spacer(minLength: 0)
        }
        .onAppear {
            dailyQuote = ObserveDailyQuote.currentText()
        }
    }
}

#Preview {
    ObserveTabViewPreviewHost()
}

private struct ObserveTabViewPreviewHost: View {
    @State private var shown = false
    @State private var sid = UUID()

    var body: some View {
        ZStack {
            Image("appBG")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            ObserveTabView(isRushedFlowPresented: $shown, rushedFlowSessionID: $sid)
        }
    }
}
