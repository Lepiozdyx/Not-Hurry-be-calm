import Foundation

final class MainMenuViewModel: ObservableObject {
    @Published var selectedTab: AppTab = .observe
}
