import Foundation

enum ObserveDailyQuote {
    static let phrases: [String] = [
        "Rushing is a choice. Notice it.",
        "The hurry starts in your mind. Catch it early.",
        "Habit says hurry; you can answer with a pause.",
        "Nothing outside you demands this pace.",
        "Slow isn’t behind. Rushed isn’t ahead.",
        "Notice the pull—then choose what follows.",
        "One clear breath is already a different choice.",
        "Peace isn’t later; it’s in how you meet this moment.",
    ]

    private static let indexKey = "notHurry.observeQuoteIndex"
    private static let anchorKey = "notHurry.observeQuoteAnchorDay"

    static func currentText() -> String {
        guard !phrases.isEmpty else { return "" }
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let defaults = UserDefaults.standard

        guard let anchorRaw = defaults.object(forKey: anchorKey) as? Date else {
            defaults.set(0, forKey: indexKey)
            defaults.set(todayStart, forKey: anchorKey)
            return phrases[0]
        }

        let anchorStart = calendar.startOfDay(for: anchorRaw)
        let dayDelta = calendar.dateComponents([.day], from: anchorStart, to: todayStart).day ?? 0

        var index = defaults.integer(forKey: indexKey)
        if index < 0 || index >= phrases.count {
            index = 0
        }

        guard dayDelta > 0 else {
            return phrases[index]
        }

        let nextIndex = (index + dayDelta) % phrases.count
        defaults.set(nextIndex, forKey: indexKey)
        defaults.set(todayStart, forKey: anchorKey)
        return phrases[nextIndex]
    }
}
