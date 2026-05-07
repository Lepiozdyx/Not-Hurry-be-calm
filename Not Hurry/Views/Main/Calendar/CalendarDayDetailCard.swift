import SwiftUI

struct CalendarDayDetailCard: View {
    let date: Date
    let entries: [JournalCalendarEntry]

    private var titleText: String {
        let f = DateFormatter()
        f.locale = Locale.autoupdatingCurrent
        f.setLocalizedDateFormatFromTemplate("MMMM d")
        return f.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.022) {
            Text(titleText)
                .font(.custom("Georgia", size: screenHeight * 0.034))
                .foregroundStyle(.white)

            if entries.isEmpty {
                Text("No entries")
                    .font(.custom("Inter", size: screenHeight * 0.018))
                    .foregroundStyle(.white.opacity(0.55))
            } else {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    if index > 0 {
                        Divider().background(Color.white.opacity(0.15))
                    }
                    entryBlock(entry)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, screenHeight * 0.028)
        .padding(.vertical, screenHeight * 0.026)
        .background(
            RoundedRectangle(cornerRadius: screenHeight * 0.028, style: .continuous)
                .fill(Color(red: 40 / 255, green: 12 / 255, blue: 67 / 255))
                .overlay(
                    RoundedRectangle(cornerRadius: screenHeight * 0.028, style: .continuous)
                        .stroke(Color("gradient_1").opacity(0.25), lineWidth: 1)
                )
        )
    }

    private func entryBlock(_ entry: JournalCalendarEntry) -> some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.014) {
            detailLine(label: "What:", value: entry.whatHappened)
            triggerLine(trigger: entry.trigger)
            detailLine(label: "Outcome:", value: entry.outcomeSummary)
        }
    }

    private func detailLine(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: screenHeight * 0.008) {
            Text(label)
                .font(.custom("Inter", size: screenHeight * 0.018))
                .foregroundStyle(.white.opacity(0.55))
            Text(value)
                .font(.custom("Inter", size: screenHeight * 0.018))
                .foregroundStyle(.white.opacity(0.92))
        }
    }

    private func triggerLine(trigger: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: screenHeight * 0.008) {
            Text("Trigger:")
                .font(.custom("Inter", size: screenHeight * 0.018))
                .foregroundStyle(.white.opacity(0.55))
            Text(trigger)
                .font(.custom("Inter", size: screenHeight * 0.018))
                .foregroundStyle(Color("gradient_1"))
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        CalendarDayDetailCard(
            date: Date(),
            entries: [
                JournalCalendarEntry(
                    id: UUID(),
                    dayStart: Date(),
                    kind: .rush,
                    whatHappened: "Running late",
                    trigger: "Deadline",
                    outcomeGain: "",
                    outcomeLoss: "Felt anxious"
                )
            ]
        )
        .padding(.horizontal, 20)
    }
}
