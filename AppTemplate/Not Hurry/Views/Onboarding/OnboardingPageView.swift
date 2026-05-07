import SwiftUI

struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: screenHeight * 0.04) {
            Spacer(minLength: 0)

            Image(page.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: screenHeight * 0.32)

            VStack(spacing: screenHeight * 0.015) {
                Text(page.title)
                    .font(.custom("Georgia", size: screenHeight * 0.048))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                Text(page.subtitle)
                    .font(.custom("Inter", size: screenHeight * 0.022))
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, screenHeight * 0.035)

            Spacer(minLength: 0)
        }
        .padding(.top, screenHeight * 0.06)
    }
}

#Preview {
    ZStack {
        Image("appBG")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

        OnboardingPageView(
            page: OnboardingPage(
                id: 0,
                imageName: "onboardingImage_1",
                title: "Not Hurry. Be Calm.",
                subtitle: "Notice the rush before it controls you"
            )
        )
    }
}
