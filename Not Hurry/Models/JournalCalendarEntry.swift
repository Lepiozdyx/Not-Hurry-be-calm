import Foundation

struct JournalCalendarEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let dayStart: Date
    let kind: CalendarEntryKind
    let whatHappened: String
    let trigger: String
    let outcomeGain: String
    let outcomeLoss: String

    static func composeOutcome(gain: String, loss: String) -> String {
        let g = gain.trimmingCharacters(in: .whitespacesAndNewlines)
        let l = loss.trimmingCharacters(in: .whitespacesAndNewlines)
        if g.isEmpty && l.isEmpty {
            return "—"
        }
        if g.isEmpty {
            return l
        }
        if l.isEmpty {
            return g
        }
        return "\(g); \(l)"
    }

    var outcomeSummary: String {
        Self.composeOutcome(gain: outcomeGain, loss: outcomeLoss)
    }
}
