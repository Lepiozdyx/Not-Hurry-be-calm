import Foundation

enum AppTab: Int, CaseIterable, Identifiable {
    case observe
    case calendar
    case pause
    case insights
    case profile

    var id: Int { rawValue }

    private var menuAssetIndex: Int { rawValue + 1 }

    var title: String {
        switch self {
        case .observe: "Observe"
        case .calendar: "Calendar"
        case .pause: "Pause"
        case .insights: "Insights"
        case .profile: "Profile"
        }
    }

    var activeImageName: String {
        "menuOn_\(menuAssetIndex)"
    }

    var inactiveImageName: String {
        "menuOff_\(menuAssetIndex)"
    }

    var fallbackSystemName: String {
        switch self {
        case .observe: "eye"
        case .calendar: "calendar"
        case .pause: "pause"
        case .insights: "chart.bar"
        case .profile: "person"
        }
    }
}
