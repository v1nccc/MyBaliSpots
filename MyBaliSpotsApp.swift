//
//  MyBaliSpotsApp.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI
import SwiftData


@main
struct MyBaliSpotsApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Spot.self,
            Activity.self,
            Category.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        
        do {
            return try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Seed dummy data on first launch
                    let context = sharedModelContainer.mainContext
                    DataSeeder.seedIfNeeded(context: context)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
