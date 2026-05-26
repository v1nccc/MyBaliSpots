//
//  CategoryChipView.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI

struct CategoryChipView: View {
    let name: String
    let colorHex: String
    let isSelected: Bool
    
    var body: some View {
        Text(name)
            .font(.chipFont)
            .foregroundColor(isSelected ? .white : Color(hex: colorHex))
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.xs + 2)
            .background(
                isSelected
                    ? Color(hex: colorHex)
                    : Color(hex: colorHex).opacity(0.15)
            )
            .cornerRadius(Spacing.chipCornerRadius)
    }
}

#Preview {
    HStack {
        CategoryChipView(name: "Adventure", colorHex: "#F97316", isSelected: false)
        CategoryChipView(name: "Food", colorHex: "#EF4444", isSelected: true)
    }
    .padding()
}
