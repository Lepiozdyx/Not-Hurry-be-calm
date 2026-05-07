import SwiftUI

struct ContentView: View {
    @AppStorage("notHurry.hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainMenuView()
            } else {
                NavigationStack {
                    OnboardingFlowView {
                        hasCompletedOnboarding = true
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
