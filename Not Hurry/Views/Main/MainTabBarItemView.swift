import SwiftUI

struct MainTabBarItemView: View {
    let tab: AppTab
    let isSelected: Bool
    let animationNamespace: Namespace.ID

    private var iconSlot: CGFloat {
        max(screenHeight * 0.0475, 36)
    }

    private var iconImageSide: CGFloat {
        max(screenHeight * 0.03, 22)
    }

    private var titleFontSize: CGFloat {
        max(screenHeight * 0.013, 10)
    }

    private var cornerRadius: CGFloat {
        iconSlot * 0.4
    }

    private var assetName: String {
        isSelected ? tab.activeImageName : tab.inactiveImageName
    }

    var body: some View {
        itemColumn
    }

    private var itemColumn: some View {
        VStack(spacing: screenHeight * 0.007) {
            iconStack

            Text(tab.title)
                .font(.custom("Inter", size: titleFontSize))
                .foregroundStyle(isSelected ? Color("gradient_1") : .white.opacity(0.72))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, max(screenHeight * 0.002, 2))
    }

    private var iconStack: some View {
        ZStack {
            selectionBackground

            tabIconContent
                .frame(width: iconImageSide, height: iconImageSide)
        }
        .frame(width: iconSlot, height: iconSlot)
    }

    @ViewBuilder
    private var selectionBackground: some View {
        if isSelected {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color("gradient_1"), Color("gradient_2")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .matchedGeometryEffect(id: "active_tab_background", in: animationNamespace)
                .shadow(color: Color("gradient_1").opacity(0.55), radius: screenHeight * 0.012, x: 0, y: 0)
        }
    }

    private var tabIconContent: some View {
        Image(assetName)
            .renderingMode(Image.TemplateRenderingMode.original)
            .resizable()
            .scaledToFit()
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        HStack {
            MainTabBarPreviewContainer()
        }
        .padding()
    }
}

private struct MainTabBarPreviewContainer: View {
    @Namespace private var namespace

    var body: some View {
        HStack {
            MainTabBarItemView(tab: .observe, isSelected: true, animationNamespace: namespace)
            MainTabBarItemView(tab: .calendar, isSelected: false, animationNamespace: namespace)
        }
    }
}
