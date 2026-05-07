import SwiftUI

enum ScreenMetrics {
    static var screenHeight: CGFloat { UIScreen.main.bounds.height }
    static var screenWidth: CGFloat { UIScreen.main.bounds.width }
}

extension View {
    var screenHeight: CGFloat { ScreenMetrics.screenHeight }

    var screenWidth: CGFloat { ScreenMetrics.screenWidth }
}
