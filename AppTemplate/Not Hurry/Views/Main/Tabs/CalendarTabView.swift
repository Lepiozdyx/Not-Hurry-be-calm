import SwiftUI

struct CalendarTabView: View {
    @EnvironmentObject private var journalStore: JournalEntriesStore

    @State private var displayedMonthStart: Date = CalendarTabView.firstDayOfMonth(for: Date())
    @State private var selectedDate: Date? = Calendar.current.startOfDay(for: Date())

    private var calendar: Calendar { Calendar.current }

    private var gridSpacing: CGFloat {
        screenHeight * 0.01
    }

    var body: some View {
        ScrollView {
            VStack(spacing: screenHeight * 0.022) {
                monthNavigationHeader
                weekdayHeaderRow
                calendarGrid
                CalendarLegendStrip()

                if let selected = selectedDate {
                    CalendarDayDetailCard(date: selected, entries: journalStore.entries(on: selected))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .frame(maxWidth: .infinity, alignment: .top)
            .padding(.horizontal, screenHeight * 0.024)
            .padding(.top, screenHeight * 0.05)
            .padding(.bottom, screenHeight * 0.032)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut(duration: 0.24), value: selectedDate)
    }

    private var monthNavigationHeader: some View {
        HStack {
            monthNavButton(systemName: "chevron.left", action: goToPreviousMonth)

            Spacer()

            Text(monthYearTitle(displayedMonthStart))
                .font(.custom("Georgia", size: screenHeight * 0.032))
                .foregroundStyle(.white)

            Spacer()

            monthNavButton(systemName: "chevron.right", action: goToNextMonth)
        }
    }

    private func monthNavButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: screenHeight * 0.022, weight: .semibold))
                .foregroundStyle(.white.opacity(0.92))
                .frame(width: screenHeight * 0.048, height: screenHeight * 0.048)
                .background(Color.white.opacity(0.12))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }

    private var weekdayHeaderRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(orderedWeekdaySymbols().enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.custom("Inter", size: screenHeight * 0.014))
                    .foregroundStyle(.white.opacity(0.45))
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var calendarGrid: some View {
        let items = monthGridItems(for: displayedMonthStart)
        let cellPlaceholderHeight = screenHeight * 0.054

        return LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: gridSpacing), count: 7),
            spacing: gridSpacing
        ) {
            ForEach(items) { item in
                if let date = item.date {
                    let day = calendar.component(.day, from: date)
                    CalendarDayCell(
                        dayNumber: day,
                        cellDate: date,
                        isToday: calendar.isDateInToday(date),
                        isSelected: selectedDate.map { calendar.isDate(date, inSameDayAs: $0) } ?? false,
                        dotKinds: journalStore.kindsForDots(on: date),
                        onTap: {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                selectedDate = calendar.startOfDay(for: date)
                            }
                        }
                    )
                } else {
                    Color.clear
                        .frame(maxWidth: .infinity)
                        .frame(height: cellPlaceholderHeight)
                }
            }
        }
    }

    private func goToPreviousMonth() {
        displayedMonthStart = calendar.date(byAdding: .month, value: -1, to: displayedMonthStart) ?? displayedMonthStart
        selectedDate = nil
    }

    private func goToNextMonth() {
        displayedMonthStart = calendar.date(byAdding: .month, value: 1, to: displayedMonthStart) ?? displayedMonthStart
        selectedDate = nil
    }

    private func monthYearTitle(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale.autoupdatingCurrent
        f.setLocalizedDateFormatFromTemplate("MMMM yyyy")
        return f.string(from: date)
    }

    private func orderedWeekdaySymbols() -> [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        guard symbols.count == 7 else { return symbols }
        let firstIndex = calendar.firstWeekday - 1
        return (0..<7).map { offset in
            symbols[(offset + firstIndex) % 7]
        }
    }

    private func monthGridItems(for monthStart: Date) -> [MonthGridItem] {
        guard let interval = calendar.dateInterval(of: .month, for: monthStart),
              let dayRange = calendar.range(of: .day, in: .month, for: monthStart)
        else { return [] }

        let firstWeekday = calendar.component(.weekday, from: interval.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        let daysCount = dayRange.count

        var items: [MonthGridItem] = []
        var seq = 0

        for _ in 0..<leading {
            items.append(MonthGridItem(id: seq, date: nil))
            seq += 1
        }

        for day in 1...daysCount {
            if let d = calendar.date(byAdding: .day, value: day - 1, to: interval.start) {
                items.append(MonthGridItem(id: seq, date: d))
                seq += 1
            }
        }

        while items.count % 7 != 0 {
            items.append(MonthGridItem(id: seq, date: nil))
            seq += 1
        }

        return items
    }

    private static func firstDayOfMonth(for date: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: date)
        return cal.date(from: comps) ?? date
    }
}

private struct MonthGridItem: Identifiable {
    let id: Int
    let date: Date?
}

#Preview {
    CalendarTabPreviewHost()
}

private struct CalendarTabPreviewHost: View {
    @StateObject private var store = JournalEntriesStore(usePersistentStorage: false)

    var body: some View {
        ZStack {
            Image("appBG")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()

            CalendarTabView()
                .environmentObject(store)
                .onAppear {
                    guard store.entries.isEmpty else { return }
                    seedSampleApril2026()
                }
        }
    }

    private func seedSampleApril2026() {
        let cal = Calendar.current
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
            cal.startOfDay(for: cal.date(from: DateComponents(year: y, month: m, day: d)) ?? Date())
        }
        store.addEntry(kind: .rush, dayStart: day(2026, 4, 5), whatHappened: "Running late", trigger: "Deadline", outcomeGain: "", outcomeLoss: "Felt anxious")
        store.addEntry(kind: .rush, dayStart: day(2026, 4, 15), whatHappened: "Scrolling", trigger: "Habit", outcomeGain: "", outcomeLoss: "")
        store.addEntry(kind: .rush, dayStart: day(2026, 4, 28), whatHappened: "Reacted emotionally", trigger: "Pressure", outcomeGain: "", outcomeLoss: "")
        store.addEntry(kind: .pause, dayStart: day(2026, 4, 8), whatHappened: "", trigger: "", outcomeGain: "", outcomeLoss: "")
        store.addEntry(kind: .pause, dayStart: day(2026, 4, 20), whatHappened: "", trigger: "", outcomeGain: "", outcomeLoss: "")
        store.addEntry(kind: .calm, dayStart: day(2026, 4, 12), whatHappened: "", trigger: "", outcomeGain: "", outcomeLoss: "")
        store.addEntry(kind: .calm, dayStart: day(2026, 4, 25), whatHappened: "", trigger: "", outcomeGain: "", outcomeLoss: "")
    }
}
