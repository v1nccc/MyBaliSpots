//
//  FlowLayout.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: .unspecified
            )
        }
    }
    
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }
        
        let totalHeight = currentY + lineHeight
        return (positions, CGSize(width: maxWidth, height: totalHeight))
    }
}

#Preview {
    FlowLayout(spacing: 8) {
        CategoryChipView(name: "Sports", colorHex: "#3B82F6", isSelected: true)
        CategoryChipView(name: "Outdoor", colorHex: "#22C55E", isSelected: false)
        CategoryChipView(name: "Adventure", colorHex: "#F97316", isSelected: true)
        CategoryChipView(name: "Food", colorHex: "#EF4444", isSelected: false)
        CategoryChipView(name: "Cultural", colorHex: "#A855F7", isSelected: false)
        CategoryChipView(name: "Watersports", colorHex: "#14B8A6", isSelected: true)
    }
    .padding()
}
