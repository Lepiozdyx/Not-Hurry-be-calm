import SwiftUI

struct OnboardingFlowView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    let onFinish: () -> Void

    var body: some View {
        ZStack {
            Image("appBG")
                .resizable()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()

                    Button("Skip") {
                        onFinish()
                    }
                    .font(.custom("Inter", size: screenHeight * 0.02))
                    .foregroundStyle(.white.opacity(0.85))
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, screenHeight * 0.03)
                .padding(.top, screenHeight * 0.03)

                TabView(selection: $viewModel.currentPage) {
                    ForEach(viewModel.pages) { page in
                        OnboardingPageView(page: page)
                            .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                VStack(spacing: screenHeight * 0.022) {
                    OnboardingPageIndicator(
                        currentPage: viewModel.currentPage,
                        totalPages: viewModel.pages.count
                    )

                    OnboardingActionButton(title: viewModel.actionButtonTitle) {
                        if viewModel.isLastPage {
                            onFinish()
                        } else {
                            viewModel.goNext()
                        }
                    }
                    .padding(.horizontal, screenHeight * 0.045)
                }
                .padding(.bottom, screenHeight * 0.05)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NavigationStack {
        OnboardingFlowView(onFinish: {})
    }
}
