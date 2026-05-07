import SwiftUI

struct CalendarLegendStrip: View {
    var body: some View {
        HStack(spacing: 0) {
            legendItem(kind: .rush)
            Spacer(minLength: screenHeight * 0.02)
            legendItem(kind: .pause)
            Spacer(minLength: screenHeight * 0.02)
            legendItem(kind: .calm)
        }
        .padding(.horizontal, screenHeight * 0.028)
        .padding(.vertical, screenHeight * 0.016)
        .background(
            Capsule(style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
    }

    private func legendItem(kind: CalendarEntryKind) -> some View {
        HStack(spacing: screenHeight * 0.008) {
            Text(kind.legendEmoji)
                .font(.system(size: screenHeight * 0.022))
            Text(kind.legendTitle)
                .font(.custom("Inter", size: screenHeight * 0.018))
                .foregroundStyle(.white.opacity(0.92))
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        CalendarLegendStrip()
            .padding(.horizontal, 24)
    }
}
