import Foundation

final class OnboardingViewModel: ObservableObject {
    @Published var currentPage = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            imageName: "onboardingImage_1",
            title: "Not Hurry. Be Calm.",
            subtitle: "Notice the rush before it controls you"
        ),
        OnboardingPage(
            id: 1,
            imageName: "onboardingImage_2",
            title: "See the Pattern",
            subtitle: "Recognize moments when you rush"
        ),
        OnboardingPage(
            id: 2,
            imageName: "onboardingImage_3",
            title: "Pause Changes Everything",
            subtitle: "Take control before reacting"
        ),
        OnboardingPage(
            id: 3,
            imageName: "onboardingImage_4",
            title: "Choose Your Response",
            subtitle: "You are not your impulse"
        )
    ]

    var isLastPage: Bool {
        currentPage == pages.count - 1
    }

    var actionButtonTitle: String {
        isLastPage ? "Start Now" : "Next"
    }

    func goNext() {
        guard !isLastPage else { return }
        currentPage += 1
    }
}
