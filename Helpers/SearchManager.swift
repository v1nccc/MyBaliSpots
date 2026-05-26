//
//  SearchManager.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation

class SearchManager {
    
    func search(query: String, spots: [Spot]) -> [Spot] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if trimmed.isEmpty { return spots }
        
        let queryWords = trimmed.split(separator: " ").map { String($0) }
        
        var scored: [(spot: Spot, score: Double)] = []
        
        for spot in spots {
            let score = scoreSpot(spot: spot, query: trimmed, queryWords: queryWords)
            if score > 0 {
                scored.append((spot, score))
            }
        }
        
        scored.sort { $0.score > $1.score }
        return scored.map { $0.spot }
    }
    
    private func scoreSpot(spot: Spot, query: String, queryWords: [String]) -> Double {
        var score: Double = 0
        
        // Build all searchable fields
        let fields: [(text: String, weight: Double)] = [
            (spot.name.lowercased(), 10.0),
            (spot.area.lowercased(), 6.0),
            (spot.spotDescription.lowercased(), 3.0),
            (spot.tips.lowercased(), 2.0),
            (spot.personalNotes.lowercased(), 2.0),
            (spot.bestTimeToVisit.rawValue.lowercased(), 4.0),
        ]
        
        let categoryFields: [(text: String, weight: Double)] = spot.categories.map {
            ($0.name.lowercased(), 8.0)
        }
        
        let activityFields: [(text: String, weight: Double)] = spot.activities.map {
            ($0.name.lowercased(), 5.0)
        }
        
        let allFields = fields + categoryFields + activityFields
        
        // Exact phrase match (highest priority)
        for field in allFields {
            if field.text.contains(query) {
                score += field.weight * 5.0
            }
        }
        
        // Word-level matching
        for word in queryWords {
            for field in allFields {
                let fieldWords = field.text.split(separator: " ").map { String($0) }
                
                for fieldWord in fieldWords {
                    if fieldWord == word {
                        score += field.weight
                    } else if fieldWord.hasPrefix(word) || word.hasPrefix(fieldWord) {
                        score += field.weight * 0.7
                    } else if fieldWord.contains(word) || word.contains(fieldWord) {
                        score += field.weight * 0.5
                    }
                }
            }
        }
        
        // Price-aware
        if queryWords.contains("free") || queryWords.contains("cheap") || queryWords.contains("budget") {
            if spot.priceMin == 0 && spot.priceMax == 0 { score += 15.0 }
            else if spot.priceMax < 100_000 { score += 8.0 }
        }
        
        // Status-aware
        if queryWords.contains("visited") || queryWords.contains("done") || queryWords.contains("been") {
            if spot.visited { score += 15.0 }
        }
        if queryWords.contains("unvisited") || queryWords.contains("todo") || queryWords.contains("planned") {
            if !spot.visited { score += 15.0 }
        }
        if queryWords.contains("favorite") || queryWords.contains("favourite") {
            if spot.isFavorite { score += 12.0 }
        }
        
        return score
    }
}
