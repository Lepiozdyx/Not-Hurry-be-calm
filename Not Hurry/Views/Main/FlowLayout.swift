import SwiftUI

struct FlowLayout: Layout {
    var spacing: CGFloat
    var lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 0
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += rowHeight + lineSpacing
                rowHeight = 0
            }

            rowHeight = max(rowHeight, size.height)
            currentX += size.width + spacing
        }

        return CGSize(width: maxWidth, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var originX = bounds.minX
        var originY = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if originX + size.width > bounds.maxX, originX > bounds.minX {
                originX = bounds.minX
                originY += rowHeight + lineSpacing
                rowHeight = 0
            }

            view.place(
                at: CGPoint(x: originX, y: originY),
                proposal: ProposedViewSize(width: size.width, height: size.height)
            )

            originX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    FlowLayout(spacing: 10, lineSpacing: 10) {
        ForEach(["One", "Two", "Three long", "Four"], id: \.self) { title in
            Text(title)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.gray.opacity(0.3))
                .clipShape(Capsule())
        }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding()
}
