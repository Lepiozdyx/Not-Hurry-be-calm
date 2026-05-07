import Foundation

/// Уровень осознанности: по 100 calm points за ступень (0…99 → Observer … 300+ → Silent Master).
enum AwarenessTier: Int, CaseIterable {
    case observer = 0
    case practitioner = 1
    case guardian = 2
    case silentMaster = 3

    var title: String {
        switch self {
        case .observer: "Observer"
        case .practitioner: "Practitioner"
        case .guardian: "Guardian"
        case .silentMaster: "Silent Master"
        }
    }

    /// Короткая подпись под точкой прогресса.
    var milestoneLabel: String {
        switch self {
        case .observer: "Observer"
        case .practitioner: "Practitioner"
        case .guardian: "Guardian"
        case .silentMaster: "Silent Master"
        }
    }

    var displayLevel: Int { rawValue + 1 }

    static func tier(forCalmPoints points: Int) -> AwarenessTier {
        AwarenessTier(rawValue: min(max(points, 0) / 100, 3)) ?? .observer
    }

    /// Доля заполнения полосы до следующего звания (1.0 на максимальном уровне).
    static func progressToNextTier(calPoints points: Int) -> Double {
        let tier = tier(forCalmPoints: points)
        if tier == .silentMaster { return 1 }
        let within = points % 100
        return Double(within) / 100
    }

    static func nextTierTitle(calPoints points: Int) -> String? {
        let tier = tier(forCalmPoints: points)
        guard tier != .silentMaster, let next = AwarenessTier(rawValue: tier.rawValue + 1) else { return nil }
        return next.title
    }

    /// Подсветка дорожки: достигнут ранг с индексом `index` (0 = Observer при любых очках ≥ 0).
    static func isMilestoneReached(calPoints points: Int, index: Int) -> Bool {
        points >= thresholdPoints(forMilestoneIndex: index)
    }

    private static func thresholdPoints(forMilestoneIndex index: Int) -> Int {
        switch index {
        case 0: return 0
        case 1: return 100
        case 2: return 200
        case 3: return 300
        default: return Int.max
        }
    }
}
