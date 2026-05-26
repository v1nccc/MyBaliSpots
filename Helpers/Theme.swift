//
//  Theme.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//


import SwiftUI

// MARK: - Color Theme
struct Theme {
    // Primary accent — deep ocean blue
    static let primaryAccent = Color(hex: "#1A6B8A")
    
    // Secondary accent — soft coral
    static let secondaryAccent = Color(hex: "#E8856A")
    
    // Backgrounds
    static let background = Color(hex: "#FBF8F4")       // warm off-white
    static let cardBackground = Color.white
    
    // Text
    static let textPrimary = Color(hex: "#1C1C1E")       // near black
    static let textSecondary = Color(hex: "#6B7280")      // muted gray
    
    // Category chip colors
    static let chipSports = Color(hex: "#3B82F6")         // blue
    static let chipOutdoor = Color(hex: "#22C55E")         // green
    static let chipAdventure = Color(hex: "#F97316")       // orange
    static let chipFood = Color(hex: "#EF4444")            // coral/red
    static let chipCultural = Color(hex: "#A855F7")        // purple
    static let chipWatersports = Color(hex: "#14B8A6")     // teal
    
    // Misc
    static let cardShadow = Color.black.opacity(0.08)
    static let divider = Color.gray.opacity(0.2)
}

// MARK: - Color Extension (Hex Support)
extension Color {
    init(hex: String) {
        // Strip the "#" if present
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        
        // Parse the hex string into a UInt64
        var rgbValue: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgbValue)
        
        // Extract red, green, blue components (each 0-255, converted to 0-1)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double((rgbValue & 0x0000FF)) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Font Helpers
// Reusable text styles so your views stay clean
extension Font {
    static let spotTitle = Font.system(size: 28, weight: .bold)
    static let spotCardTitle = Font.system(size: 14, weight: .semibold)
    static let spotCardSubtitle = Font.system(size: 11, weight: .regular)
    static let chipFont = Font.system(size: 12, weight: .medium)
    static let sectionHeader = Font.system(size: 18, weight: .bold)
    static let bodyText = Font.system(size: 15, weight: .regular)
    static let priceText = Font.system(size: 12, weight: .medium)
}

// MARK: - Spacing Constants
struct Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let cardCornerRadius: CGFloat = 14
    static let chipCornerRadius: CGFloat = 16
}
