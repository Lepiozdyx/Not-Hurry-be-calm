import Charts
import SwiftUI

struct InsightsTabView: View {
    @EnvironmentObject private var journalStore: JournalEntriesStore

    @State private var period: InsightsPeriod = .week

    var body: some View {
        ScrollView {
            InsightsScrollContent(
                period: $period,
                journalStore: journalStore
            )
        }
        .scrollIndicators(.hidden)
    }
}

private struct InsightsScrollContent: View {
    @Binding var period: InsightsPeriod
    @ObservedObject var journalStore: JournalEntriesStore

    private var rushCount: Int {
        InsightsAnalytics.rushCount(in: period, entries: journalStore.entries)
    }

    private var pauseCount: Int {
        InsightsAnalytics.pauseCount(in: period, entries: journalStore.entries)
    }

    private var streak: Int {
        InsightsAnalytics.activityStreak(entries: journalStore.entries)
    }

    private var barBuckets: [InsightBarBucket] {
        InsightsAnalytics.barBuckets(for: period, entries: journalStore.entries)
    }

    private var barChartRows: [InsightChartBarRow] {
        InsightsAnalytics.chartBarRows(from: barBuckets)
    }

    private var triggerSlices: [InsightTriggerSlice] {
        InsightsAnalytics.triggerSlices(for: period, entries: journalStore.entries)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.022) {
            Text("Insights")
                .font(.custom("Georgia", size: screenHeight * 0.034))
                .foregroundStyle(.white)

            InsightsPeriodPicker(period: $period)

            InsightsMetricGrid(
                rushCount: rushCount,
                pauseCount: pauseCount,
                calmPoints: journalStore.calmPoints,
                streak: streak
            )

            InsightsRushPausePanel(rows: barChartRows)

            InsightsTriggersPanel(slices: triggerSlices)
        }
        .padding(.horizontal, screenHeight * 0.024)
        .padding(.top, screenHeight * 0.018)
        .padding(.bottom, screenHeight * 0.12)
    }
}

private struct InsightsPeriodPicker: View {
    @Binding var period: InsightsPeriod

    var body: some View {
        HStack(spacing: screenHeight * 0.006) {
            ForEach(InsightsPeriod.allCases, id: \.self) { p in
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) { period = p }
                } label: {
                    periodSegmentLabel(isSelected: period == p, title: p.title)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(screenHeight * 0.005)
      
        
    }

    private func periodSegmentLabel(isSelected: Bool, title: String) -> some View {
        Text(title)
            .font(.custom("Inter", size: screenHeight * 0.018))
            .fontWeight(.semibold)
            .foregroundStyle(isSelected ? Color.black : Color.white.opacity(0.88))
            .frame(maxWidth: screenHeight*0.11)
            .padding(.vertical, screenHeight * 0.013)
            .background {
                if isSelected {
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color("gradient_1"), Color("gradient_2")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                } else {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.08))
                }
            }
    }
}

private struct InsightsMetricGrid: View {
    let rushCount: Int
    let pauseCount: Int
    let calmPoints: Int
    let streak: Int

    private var columns: [GridItem] {
        [
            GridItem(.flexible(), spacing: screenHeight * 0.014),
            GridItem(.flexible(), spacing: screenHeight * 0.014),
        ]
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: screenHeight * 0.014) {
            ForEach(InsightMetricKind.allCases, id: \.self) { kind in
                InsightMetricTile(
                    kind: kind,
                    rushCount: rushCount,
                    pauseCount: pauseCount,
                    calmPoints: calmPoints,
                    streak: streak
                )
            }
        }
    }
}

private enum InsightMetricKind: CaseIterable {
    case rush
    case pause
    case calmPoints
    case streak
}

private struct InsightMetricTile: View {
    let kind: InsightMetricKind
    let rushCount: Int
    let pauseCount: Int
    let calmPoints: Int
    let streak: Int

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.012) {
            icon

            Text(valueText)
                .font(.custom("Georgia", size: screenHeight * 0.034))
                .foregroundStyle(valueColor)
                .minimumScaleFactor(0.8)
                .lineLimit(1)

            Text(label)
                .font(.custom("Inter", size: screenHeight * 0.014))
                .foregroundStyle(Color.white.opacity(0.48))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(screenHeight * 0.018)
        .background(
            RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
                .fill(Color.white.opacity(0.055))
        )
        .overlay(
            RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var icon: some View {
        switch kind {
        case .rush:
            Text("🛑")
                .font(.system(size: screenHeight * 0.031))
        case .pause:
            Text("⏸️")
                .font(.system(size: screenHeight * 0.028))
        case .calmPoints:
            Image(systemName: "drop")
                .font(.system(size: screenHeight * 0.032))
                .foregroundStyle(.white.opacity(0.92))
        case .streak:
            Image(systemName: "flame")
                .font(.system(size: screenHeight * 0.032))
                .foregroundStyle(.white.opacity(0.92))
        }
    }

    private var valueText: String {
        switch kind {
        case .rush: "\(rushCount)"
        case .pause: "\(pauseCount)"
        case .calmPoints: "\(calmPoints)"
        case .streak: "\(streak) days"
        }
    }

    private var label: String {
        switch kind {
        case .rush: "Rush Moments"
        case .pause: "Successful Pauses"
        case .calmPoints: "Calm Points"
        case .streak: "Streak"
        }
    }

    private var valueColor: Color {
        switch kind {
        case .rush: InsightsAnalytics.rushColor()
        case .pause: InsightsAnalytics.pauseColor()
        case .calmPoints: Color("gradient_1")
        case .streak: Color("gradient_2")
        }
    }
}

private struct InsightsRushPausePanel: View {
    let rows: [InsightChartBarRow]

    var body: some View {
        InsightPanelCard(title: "Rush vs Pause") {
            RushPauseBarChart(rows: rows)

            HStack(spacing: screenHeight * 0.028) {
                chartLegendDot(color: InsightsAnalytics.rushColor(), title: "Rush")
                chartLegendDot(color: InsightsAnalytics.pauseColor(), title: "Pause")
            }
            .frame(maxWidth: .infinity)
            .padding(.top, screenHeight * 0.006)
        }
    }

    private func chartLegendDot(color: Color, title: String) -> some View {
        HStack(spacing: screenHeight * 0.009) {
            Circle()
                .fill(color)
                .frame(width: screenHeight * 0.012, height: screenHeight * 0.012)

            Text(title)
                .font(.custom("Inter", size: screenHeight * 0.016))
                .foregroundStyle(Color.white.opacity(0.78))
        }
    }
}

private struct RushPauseBarChart: View {
    let rows: [InsightChartBarRow]

    private let barCornerRadius: CGFloat = 5

    var body: some View {
        Chart(rows) { row in
            BarMark(
                x: .value("Period", row.bucketLabel),
                y: .value("Count", row.count),
                width: .ratio(0.44)
            )
            .foregroundStyle(by: .value("Kind", row.series))
            .position(by: .value("Kind", row.series))
            .cornerRadius(barCornerRadius)
        }
        .chartForegroundStyleScale([
            "Rush": InsightsAnalytics.rushColor(),
            "Pause": InsightsAnalytics.pauseColor(),
        ])
        .chartLegend(.hidden)
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color.white.opacity(0.72))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.6))
                    .foregroundStyle(Color.white.opacity(0.12))
                AxisValueLabel {
                    if let n = value.as(Int.self) {
                        Text("\(n)")
                            .foregroundStyle(Color.white.opacity(0.55))
                    }
                }
            }
        }
        .frame(height: screenHeight * 0.26)
    }
}

private struct InsightsTriggersPanel: View {
    let slices: [InsightTriggerSlice]

    var body: some View {
        InsightPanelCard(title: "Triggers") {
            if slices.isEmpty {
                triggersEmptyPlaceholder
            } else {
                TriggersDonutChart(slices: slices)
                triggersLegend(slices: slices)
            }
        }
    }

    private var triggersEmptyPlaceholder: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.white.opacity(0.14), lineWidth: screenHeight * 0.022)
                .frame(width: screenHeight * 0.18, height: screenHeight * 0.18)

            Text("Log rush moments to see triggers")
                .font(.custom("Inter", size: screenHeight * 0.017))
                .foregroundStyle(Color.white.opacity(0.48))
                .multilineTextAlignment(.center)
                .padding(.horizontal, screenHeight * 0.03)
        }
        .frame(maxWidth: .infinity)
        .frame(height: screenHeight * 0.26)
    }

    private func triggersLegend(slices: [InsightTriggerSlice]) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: screenHeight * 0.02),
                GridItem(.flexible(), spacing: screenHeight * 0.02),
            ],
            alignment: .leading,
            spacing: screenHeight * 0.012
        ) {
            ForEach(slices) { slice in
                HStack(spacing: screenHeight * 0.01) {
                    Circle()
                        .fill(slice.color)
                        .frame(width: screenHeight * 0.014, height: screenHeight * 0.014)

                    Text(slice.label)
                        .font(.custom("Inter", size: screenHeight * 0.016))
                        .foregroundStyle(Color.white.opacity(0.78))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)

                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.top, screenHeight * 0.006)
    }
}

private struct TriggersDonutChart: View {
    let slices: [InsightTriggerSlice]

    var body: some View {
        Chart(slices) { slice in
            SectorMark(
                angle: .value("Count", slice.count),
                innerRadius: .ratio(0.56),
                angularInset: 1.4
            )
            .foregroundStyle(slice.color)
            .cornerRadius(4)
        }
        .chartLegend(.hidden)
        .frame(height: screenHeight * 0.26)
    }
}

private struct InsightPanelCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.014) {
            Text(title)
                .font(.custom("Georgia", size: screenHeight * 0.026))
                .foregroundStyle(.white)

            content()
        }
        .padding(screenHeight * 0.02)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: screenHeight * 0.022, style: .continuous)
                .fill(Color.white.opacity(0.055))
        )
        .overlay(
            RoundedRectangle(cornerRadius: screenHeight * 0.022, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}

#Preview {
    ZStack {
        Image("appBG")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

        InsightsTabView()
            .environmentObject(JournalEntriesStore(usePersistentStorage: false))
    }
}
