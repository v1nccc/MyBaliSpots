//
//  Activity.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation
import SwiftData

@Model
final class Activity {
    var id: UUID
    var name: String
    var isDone: Bool
    
    var spot: Spot?
    
    init(name: String, isDone: Bool = false) {
        self.id = UUID()
        self.name = name
        self.isDone = isDone
    }
}
