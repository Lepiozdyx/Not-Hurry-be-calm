import SwiftUI

struct ProfileAboutView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0"
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.09, green: 0.04, blue: 0.16),
                    Color(red: 0.14, green: 0.06, blue: 0.22),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: screenHeight * 0.022) {
                        Text(
                            "Not Hurry is built as a judgment-free space — to notice patterns with curiosity, not criticism."
                        )
                        .font(.custom("Georgia", size: screenHeight * 0.021))
                        .foregroundStyle(Color.white.opacity(0.95))

                        paragraph(
                            "Not Hurry, Be Calm is a self-reflection tool designed to help users observe daily habits and moments of rush."
                        )
                        paragraph(
                            "This application does not provide medical, psychological, or therapeutic advice and is not intended to diagnose, treat, or prevent any condition."
                        )
                        paragraph(
                            "All insights and features are for informational and personal use only."
                        )
                        paragraph(
                            "Use of the app is at your own discretion and responsibility."
                        )
                        paragraph(
                            "All data is stored locally on the device and is not shared with third parties."
                        )

                        Text("Version \(appVersion)")
                            .font(.custom("Georgia", size: screenHeight * 0.019))
                            .foregroundStyle(Color.white.opacity(0.55))
                            .padding(.top, screenHeight * 0.018)
                    }
                    .padding(.horizontal, screenHeight * 0.026)
                    .padding(.top, screenHeight * 0.012)
                    .padding(.bottom, screenHeight * 0.06)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    private var header: some View {
        HStack(spacing: screenHeight * 0.016) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: screenHeight * 0.02, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: screenHeight * 0.048, height: screenHeight * 0.048)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(.plain)

            Text("About")
                .font(.custom("Georgia", size: screenHeight * 0.034))
                .foregroundStyle(.white)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, screenHeight * 0.022)
        .padding(.top, screenHeight * 0.012)
        .padding(.bottom, screenHeight * 0.008)
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(.custom("Georgia", size: screenHeight * 0.021))
            .foregroundStyle(Color.white.opacity(0.92))
            .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    NavigationStack {
        ProfileAboutView()
    }
}
