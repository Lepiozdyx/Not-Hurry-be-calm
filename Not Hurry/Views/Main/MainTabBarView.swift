import SwiftUI

struct MainTabBarView: View {
    @Binding var selectedTab: AppTab
    @Namespace private var tabAnimation

    var body: some View {
        VStack(spacing: screenHeight * 0.01) {
            Rectangle()
                .fill(Color("gradient_1").opacity(0.45))
                .frame(height: 1)
                .frame(maxWidth: .infinity)

            tabBarRow
                .frame(maxWidth: .infinity)
                .background(Color.black.opacity(0.2))
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, screenHeight * 0.011)
    }

    private var tabBarRow: some View {
        HStack(alignment: .top, spacing: max(screenHeight * 0.005, 3)) {
            ForEach(AppTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, screenHeight * 0.014)
    }

    private func tabButton(for tab: AppTab) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                selectedTab = tab
            }
        } label: {
            MainTabBarItemView(
                tab: tab,
                isSelected: selectedTab == tab,
                animationNamespace: tabAnimation
            )
        }
        .buttonStyle(.plain)
        .frame(minWidth: 0, maxWidth: .infinity)
    }
}

#Preview {
    ZStack {
        VStack {
            Spacer()
            MainTabBarView(selectedTab: .constant(.observe))
        }
    }
}
