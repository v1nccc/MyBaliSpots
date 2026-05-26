//
//  DataSeeder.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import Foundation
import SwiftData

struct DataSeeder {
    
    static func seedIfNeeded(context: ModelContext) {
        // Only seed once — check UserDefaults
        let hasSeeded = UserDefaults.standard.bool(forKey: "hasSeededData")
        if hasSeeded { return }
        
        // MARK: - Create Categories
        let sports = Category(name: "Sports", colorHex: "#3B82F6")
        let outdoor = Category(name: "Outdoor", colorHex: "#22C55E")
        let adventure = Category(name: "Adventure", colorHex: "#F97316")
        let food = Category(name: "Food", colorHex: "#EF4444")
        let cultural = Category(name: "Cultural", colorHex: "#A855F7")
        let watersports = Category(name: "Watersports", colorHex: "#14B8A6")
        
        // Insert categories into SwiftData
        let allCategories = [sports, outdoor, adventure, food, cultural, watersports]
        for category in allCategories {
            context.insert(category)
        }
        
        // MARK: - Create Spots
        
        // 1. Tanjung Benoa
        let spot1 = Spot(
            name: "Tanjung Benoa",
            area: "South Kuta, Badung",
            spotDescription: "Tanjung Benoa Water Sports offers a huge variety of watersports, from jet ski, parasailing, snorkeling, scuba diving, seawalker, fly board and your choice of water based activities is limitless.",
            photoFilename: nil,
            visited: true,
            visitedDate: Calendar.current.date(byAdding: .month, value: -2, to: Date()),
            rating: 4,
            isFavorite: true,
            bestTimeToVisit: .morning,
            priceMin: 150_000,
            priceMax: 250_000,
            tips: "Bargain hard! The listed prices are usually double what you'll actually pay. Go early morning for calmer waters.",
            personalNotes: "I've tried the jetski, but it was with the instructor, would like to try it alone next time.",
            activities: [],
            categories: [sports, adventure, outdoor]
        )
        let activities1 = [
            Activity(name: "Jetski", isDone: true),
            Activity(name: "Banana Boat", isDone: true),
            Activity(name: "Snorkeling", isDone: false),
            Activity(name: "Parasailing", isDone: false),
            Activity(name: "Fly Board", isDone: false)
        ]
        for activity in activities1 {
            spot1.activities.append(activity)
        }
        context.insert(spot1)
        
        // 2. Tegallalang Rice Terrace
        let spot2 = Spot(
            name: "Tegallalang Rice Terrace",
            area: "Ubud, Gianyar",
            spotDescription: "Stunning terraced rice paddies carved into the hillside. One of Bali's most iconic landscapes, perfect for photos and peaceful walks among the paddies.",
            visited: true,
            visitedDate: Calendar.current.date(byAdding: .month, value: -1, to: Date()),
            rating: 5,
            isFavorite: false,
            bestTimeToVisit: .earlyMorning,
            priceMin: 25_000,
            priceMax: 50_000,
            tips: "Visit before 9am to avoid crowds and get the best light for photos. Wear comfortable shoes — the paths can be slippery.",
            personalNotes: "The morning mist over the terraces was absolutely magical. Best photos I've ever taken.",
            activities: [],
            categories: [outdoor, cultural]
        )
        let activities2 = [
            Activity(name: "Rice Terrace Walk", isDone: true),
            Activity(name: "Photography", isDone: true),
            Activity(name: "Jungle Swing", isDone: false),
            Activity(name: "Coffee Tasting", isDone: true)
        ]
        for activity in activities2 {
            spot2.activities.append(activity)
        }
        context.insert(spot2)
        
        // 3. Seminyak Beach
        let spot3 = Spot(
            name: "Seminyak Beach",
            area: "Seminyak, Badung",
            spotDescription: "A trendy beach known for its upscale resorts, beach clubs, and legendary sunsets. Great for surfing, lounging, and people-watching.",
            visited: false,
            rating: 0,
            isFavorite: true,
            bestTimeToVisit: .sunset,
            priceMin: 0,
            priceMax: 500_000,
            tips: "Potato Head Beach Club is the spot for sunset. Book a daybed in advance on weekends.",
            personalNotes: "Everyone says the sunsets here are the best in Bali. Need to check it out!",
            activities: [],
            categories: [outdoor, food]
        )
        let activities3 = [
            Activity(name: "Surfing", isDone: false),
            Activity(name: "Sunset Watching", isDone: false),
            Activity(name: "Beach Club Visit", isDone: false)
        ]
        for activity in activities3 {
            spot3.activities.append(activity)
        }
        context.insert(spot3)
        
        // 4. Sacred Monkey Forest
        let spot4 = Spot(
            name: "Sacred Monkey Forest",
            area: "Ubud, Gianyar",
            spotDescription: "A nature reserve and Hindu temple complex home to over 1,200 long-tailed macaques. Ancient banyan trees, moss-covered statues, and spiritual atmosphere.",
            visited: true,
            visitedDate: Calendar.current.date(byAdding: .day, value: -20, to: Date()),
            rating: 3,
            isFavorite: false,
            bestTimeToVisit: .morning,
            priceMin: 80_000,
            priceMax: 80_000,
            tips: "Don't bring loose items — the monkeys WILL grab sunglasses, hats, and water bottles. Seriously.",
            personalNotes: "A monkey stole my water bottle. Funny in hindsight but I was panicking. The temples inside are beautiful though.",
            activities: [],
            categories: [cultural, outdoor]
        )
        let activities4 = [
            Activity(name: "Temple Visit", isDone: true),
            Activity(name: "Monkey Watching", isDone: true),
            Activity(name: "Nature Walk", isDone: true),
            Activity(name: "Photography", isDone: false)
        ]
        for activity in activities4 {
            spot4.activities.append(activity)
        }
        context.insert(spot4)
        
        // 5. Uluwatu Temple
        let spot5 = Spot(
            name: "Uluwatu Temple",
            area: "Pecatu, Badung",
            spotDescription: "A majestic sea temple perched on a 70-meter cliff overlooking the Indian Ocean. Famous for its Kecak fire dance performance at sunset.",
            visited: false,
            rating: 0,
            isFavorite: true,
            bestTimeToVisit: .sunset,
            priceMin: 50_000,
            priceMax: 100_000,
            tips: "Arrive by 5pm to get good seats for the Kecak dance at 6pm. Wear a sarong (they provide them at the entrance).",
            personalNotes: "This is top of my list. The cliff views look insane from photos I've seen.",
            activities: [],
            categories: [cultural]
        )
        let activities5 = [
            Activity(name: "Kecak Fire Dance", isDone: false),
            Activity(name: "Cliff Walk", isDone: false),
            Activity(name: "Temple Exploration", isDone: false)
        ]
        for activity in activities5 {
            spot5.activities.append(activity)
        }
        context.insert(spot5)
        
        // 6. Nusa Dua Water Blow
        let spot6 = Spot(
            name: "Nusa Dua Water Blow",
            area: "Nusa Dua, Badung",
            spotDescription: "A natural rock formation where ocean waves crash through limestone cliffs, creating spectacular water explosions up to 30 meters high.",
            visited: false,
            rating: 0,
            isFavorite: false,
            bestTimeToVisit: .morning,
            priceMin: 0,
            priceMax: 0,
            tips: "Best during high tide — check tide times before going. The walkway is well-maintained and wheelchair accessible.",
            personalNotes: "",
            activities: [],
            categories: [outdoor, adventure]
        )
        let activities6 = [
            Activity(name: "Water Blow Viewing", isDone: false),
            Activity(name: "Coastal Walk", isDone: false),
            Activity(name: "Photography", isDone: false)
        ]
        for activity in activities6 {
            spot6.activities.append(activity)
        }
        context.insert(spot6)
        
        // 7. Jimbaran Seafood
        let spot7 = Spot(
            name: "Jimbaran Seafood",
            area: "Jimbaran, Badung",
            spotDescription: "Famous beachfront seafood dining where you pick your fresh fish, lobster, or prawns and have them grilled right on the beach while watching the sunset.",
            visited: true,
            visitedDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
            rating: 5,
            isFavorite: true,
            bestTimeToVisit: .sunset,
            priceMin: 200_000,
            priceMax: 500_000,
            tips: "Go to the southern end of the beach — less touristy, better prices. Ask for the catch of the day.",
            personalNotes: "Best seafood dinner of my life. The grilled prawns with Bali sambal were unreal. Sunset was perfect.",
            activities: [],
            categories: [food]
        )
        let activities7 = [
            Activity(name: "Fresh Grilled Fish", isDone: true),
            Activity(name: "Lobster Dinner", isDone: false),
            Activity(name: "Sunset Dining", isDone: true),
            Activity(name: "Try Sambal Selection", isDone: true)
        ]
        for activity in activities7 {
            spot7.activities.append(activity)
        }
        context.insert(spot7)
        
        // 8. Mount Batur Sunrise Trek
        let spot8 = Spot(
            name: "Mount Batur Sunrise Trek",
            area: "Kintamani, Bangli",
            spotDescription: "An active volcano trek starting at 3am to reach the summit for a breathtaking sunrise over Lake Batur and Mount Agung. One of Bali's most epic experiences.",
            visited: false,
            rating: 0,
            isFavorite: true,
            bestTimeToVisit: .earlyMorning,
            priceMin: 400_000,
            priceMax: 600_000,
            tips: "Book a guide — it's required and worth it. Bring a headlamp, warm layers, and snacks. The trek takes about 2 hours up.",
            personalNotes: "Planning this for next month. Need to get in better shape first!",
            activities: [],
            categories: [adventure, outdoor]
        )
        let activities8 = [
            Activity(name: "Sunrise Viewing", isDone: false),
            Activity(name: "Summit Trek", isDone: false),
            Activity(name: "Volcanic Hot Springs", isDone: false),
            Activity(name: "Breakfast at Summit", isDone: false)
        ]
        for activity in activities8 {
            spot8.activities.append(activity)
        }
        context.insert(spot8)
        
        // MARK: - Save & Mark as Seeded
        do {
            try context.save()
            UserDefaults.standard.set(true, forKey: "hasSeededData")
            print("✅ Data seeded successfully!")
        } catch {
            print("❌ Failed to seed data: \(error)")
        }
    }
}
