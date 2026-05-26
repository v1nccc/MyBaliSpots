//
//  SortOption.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation

enum SortOption: String, CaseIterable {
    case dateAdded = "dateAdded"
    case alphabetical = "alphabetical"
    case rating = "rating"
    case visitedFirst = "visitedFirst"
    case favoritesFirst = "favoritesFirst"
    
    var label: String {
        switch self {
        case .dateAdded: return "Date Added"
        case .alphabetical: return "A → Z"
        case .rating: return "Rating"
        case .visitedFirst: return "Visited First"
        case .favoritesFirst: return "Favorites First"
        }
    }
}
