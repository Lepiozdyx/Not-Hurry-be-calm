import SwiftUI
import UIKit

struct MainMenuView: View {
    @StateObject private var viewModel = MainMenuViewModel()
    @StateObject private var journalStore = JournalEntriesStore()
    @State private var isRushedFlowPresented = false
    @State private var rushedFlowSessionID = UUID()

    private let rushedWhatHappenedReasons = [
        "Running late",
        "Ate too fast",
        "Reacted emotionally",
        "Scrolling",
        "Custom"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Image("appBG")
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    currentTabContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    MainTabBarView(selectedTab: $viewModel.selectedTab)
                }

                if isRushedFlowPresented {
                    Color.black.opacity(0.58)
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .onTapGesture {
                            UIApplication.dismissKeyboard()
                        }

                    RushedFlowSheetView(
                        reasons: rushedWhatHappenedReasons,
                        onClose: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isRushedFlowPresented = false
                            }
                        },
                        onComplete: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isRushedFlowPresented = false
                            }
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .id(rushedFlowSessionID)
                }
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: viewModel.selectedTab) { _, _ in
                if isRushedFlowPresented {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isRushedFlowPresented = false
                    }
                }
            }
            .environmentObject(journalStore)
        }
    }

    @ViewBuilder
    private var currentTabContent: some View {
        switch viewModel.selectedTab {
        case .observe:
            ObserveTabView(
                isRushedFlowPresented: $isRushedFlowPresented,
                rushedFlowSessionID: $rushedFlowSessionID
            )
        case .calendar:
            CalendarTabView()
        case .pause:
            PauseTabView()
        case .insights:
            InsightsTabView()
        case .profile:
            ProfileTabView()
        }
    }
}

#Preview {
    MainMenuView()
}
