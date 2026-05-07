import SwiftUI

enum CalendarEntryKind: String, Codable, CaseIterable, Identifiable {
    case rush
    case pause
    case calm

    var id: String { rawValue }

    var legendEmoji: String {
        switch self {
        case .rush: "🔴"
        case .pause: "🔵"
        case .calm: "🟢"
        }
    }

    var legendTitle: String {
        switch self {
        case .rush: "Rush"
        case .pause: "Pause"
        case .calm: "Calm"
        }
    }

    var indicatorColor: Color {
        switch self {
        case .rush:
            Color(red: 0.92, green: 0.26, blue: 0.35)
        case .pause:
            Color(red: 0.35, green: 0.58, blue: 0.96)
        case .calm:
            Color(red: 0.38, green: 0.82, blue: 0.48)
        }
    }

    var dotSortIndex: Int {
        switch self {
        case .rush: 0
        case .pause: 1
        case .calm: 2
        }
    }
}
