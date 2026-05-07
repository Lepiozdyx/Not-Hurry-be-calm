import SwiftUI

struct CalendarDayCell: View {
    let dayNumber: Int
    let cellDate: Date
    let isToday: Bool
    let isSelected: Bool
    let dotKinds: [CalendarEntryKind]
    let onTap: () -> Void

    private var cellSide: CGFloat {
        screenHeight * 0.054
    }

    private var corner: CGFloat {
        screenHeight * 0.02
    }

    private var dotSize: CGFloat {
        max(screenHeight * 0.01, 5)
    }

    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(Color.white.opacity(0.08))

                if isSelected {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(Color("gradient_2").opacity(0.38))
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .stroke(Color("gradient_2"), lineWidth: 2)
                } else if isToday {
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.5)
                }

                VStack(spacing: screenHeight * 0.004) {
                    Text("\(dayNumber)")
                        .font(.custom("Inter", size: screenHeight * 0.019))
                        .foregroundStyle(.white.opacity(0.92))

                    HStack(spacing: dotSize * 0.45) {
                        ForEach(dotKinds) { kind in
                            Circle()
                                .fill(kind.indicatorColor)
                                .frame(width: dotSize, height: dotSize)
                        }
                    }
                    .frame(height: dotSize + 2)
                    .padding(.top, -dotSize + 3)
                }
                .padding(.top, screenHeight * 0.008)
                .padding(.bottom, screenHeight * 0.006)
            }
            .frame(width: cellSide, height: cellSide)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color(red: 20 / 255, green: 10 / 255, blue: 35 / 255).ignoresSafeArea()
        HStack(spacing: 8) {
            CalendarDayCell(
                dayNumber: 5,
                cellDate: Date(),
                isToday: false,
                isSelected: true,
                dotKinds: [.rush],
                onTap: {}
            )
            CalendarDayCell(
                dayNumber: 8,
                cellDate: Date(),
                isToday: true,
                isSelected: false,
                dotKinds: [.pause],
                onTap: {}
            )
        }
    }
}
