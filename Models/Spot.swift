//
//  Spot.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation
import SwiftData

@Model
final class Spot {
    var id: UUID
    var name: String
    var area: String
    var spotDescription: String
    var photoFilename: String?
    var visited: Bool
    var visitedDate: Date?
    var rating: Int
    var isFavorite: Bool
    var bestTimeToVisit: BestTimeToVisit
    var priceMin: Int
    var priceMax: Int
    var tips: String
    var personalNotes: String
    var dateAdded: Date
    
    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \Activity.spot)
    var activities: [Activity]
    
    @Relationship(inverse: \Category.spots)
    var categories: [Category]
    
    init(
        name: String,
        area: String,
        spotDescription: String,
        photoFilename: String? = nil,
        visited: Bool = false,
        visitedDate: Date? = nil,
        rating: Int = 0,
        isFavorite: Bool = false,
        bestTimeToVisit: BestTimeToVisit = .anytime,
        priceMin: Int = 0,
        priceMax: Int = 0,
        tips: String = "",
        personalNotes: String = "",
        activities: [Activity] = [],
        categories: [Category] = []
    ) {
        self.id = UUID()
        self.name = name
        self.area = area
        self.spotDescription = spotDescription
        self.photoFilename = photoFilename
        self.visited = visited
        self.visitedDate = visitedDate
        self.rating = rating
        self.isFavorite = isFavorite
        self.bestTimeToVisit = bestTimeToVisit
        self.priceMin = priceMin
        self.priceMax = priceMax
        self.tips = tips
        self.personalNotes = personalNotes
        self.dateAdded = Date()
        self.activities = activities
        self.categories = categories
    }
}

// MARK: - Price Formatting
extension Spot {
    var formattedPriceRange: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        
        let minStr = formatter.string(from: NSNumber(value: priceMin)) ?? "\(priceMin)"
        let maxStr = formatter.string(from: NSNumber(value: priceMax)) ?? "\(priceMax)"
        
        if priceMin == 0 && priceMax == 0 {
            return "Free"
        } else if priceMax == 0 {
            return "Rp\(minStr)"
        }
        return "Rp\(minStr) - Rp\(maxStr)"
    }
}
