//
//  SpotCardView.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI
import SwiftData

struct SpotCardView: View {
    let spot: Spot
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Photo Section
            ZStack(alignment: .topTrailing) {
                if let image = PhotoManager.loadImage(filename: spot.photoFilename) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 130)
                        .clipped()
                } else {
                    Image(systemName: "photo")
                    .frame(height: 130)
                    

                }
                
                if spot.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Theme.secondaryAccent)
                        .clipShape(Circle())
                        .padding(8)
                }
            }
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: Spacing.cardCornerRadius,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: Spacing.cardCornerRadius
                )
            )
            
            // MARK: - Info Section
            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Name
                Text(spot.name)
                    .font(.spotCardTitle)
                    .foregroundColor(Theme.textPrimary)
                    .lineLimit(1)
                
                // Categories
                Text(spot.categories.map { $0.name }.joined(separator: ", "))
                    .font(.spotCardSubtitle)
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(1)
                
                // Price range
                Text(spot.formattedPriceRange)
                    .font(.priceText)
                    .foregroundColor(Theme.primaryAccent)
                
                // Area + Visited badge
                HStack {
                    Text(spot.area.components(separatedBy: ",").first ?? spot.area)
                        .font(.spotCardSubtitle)
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if spot.visited {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Theme.primaryAccent)
                            .font(.body)
                    }
                }
            }
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.sm)
        }
        .background(Theme.cardBackground)
        .cornerRadius(Spacing.cardCornerRadius)
        .shadow(color: Theme.cardShadow, radius: 4, x: 0, y: 2)
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Spot.self, Activity.self, Category.self, configurations: config)
    
    let category = Category(name: "Adventure", colorHex: "#F97316")
    let spot = Spot(
        name: "Tanjung Benoa",
        area: "South Kuta, Badung",
        spotDescription: "Water sports paradise",
        visited: true,
        rating: 4,
        isFavorite: true,
        priceMin: 150_000,
        priceMax: 250_000,
        categories: [category]
    )
    
    container.mainContext.insert(spot)
    
    return SpotCardView(spot: spot)
        .frame(width: 180)
        .padding()
        .modelContainer(container)
}
