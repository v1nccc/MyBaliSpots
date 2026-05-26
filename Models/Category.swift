//
//  Category.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID
    var name: String
    var colorHex: String
    
    var spots: [Spot]?
    
    init(name: String, colorHex: String) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
