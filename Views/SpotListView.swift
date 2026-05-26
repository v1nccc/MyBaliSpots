//
//  SpotListView.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI
import SwiftData

struct SpotListView: View {
    // MARK: - Data
    @Query(sort: \Spot.dateAdded, order: .reverse) var spots: [Spot]
    @Query var categories: [Category]
    @Environment(\.modelContext) private var modelContext

    // MARK: - State
    @State private var searchText = ""
    @State private var selectedCategory: Category? = nil
    @State private var sortOption: SortOption = .dateAdded
    @State private var navigateToAddSpot = false
    @State private var searchManager = SearchManager()  
    
    // MARK: - Grid Layout
    private let columns = [
        GridItem(.flexible(), spacing: Spacing.md),
        GridItem(.flexible(), spacing: Spacing.md)
    ]
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        searchBar
                        categoryChips
                        sectionHeader
                        spotsGrid
                    }
                    .padding(.horizontal, Spacing.lg)
                }
            }
//            .onAppear {
//                searchManager.debugEmbedding()
//            }
            .navigationTitle("My Bali Spots")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        navigateToAddSpot = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(Theme.primaryAccent)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToAddSpot) {
                SpotDetailView(mode: .add)
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Theme.textSecondary)
            
            TextField("Search", text: $searchText)
                .font(.bodyText)
            
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Theme.textSecondary)
                }
            }
        }
        .padding(Spacing.md)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Category Chips
    private var categoryChips: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Categories")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    CategoryChipView(
                        name: "All",
                        colorHex: "#6B7280",
                        isSelected: selectedCategory == nil
                    )
                    .onTapGesture {
                        selectedCategory = nil
                    }
                    
                    ForEach(categories) { category in
                        CategoryChipView(
                            name: category.name,
                            colorHex: category.colorHex,
                            isSelected: selectedCategory?.id == category.id
                        )
                        .onTapGesture {
                            if selectedCategory?.id == category.id {
                                selectedCategory = nil  // deselect
                            } else {
                                selectedCategory = category
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Section Header with Sort
    private var sectionHeader: some View {
        HStack {
            Text("Bali Spots")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            Spacer()
            
            Menu {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button {
                        sortOption = option
                    } label: {
                        HStack {
                            Text(option.label)
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Sort")
                        .font(.chipFont)
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.caption)
                }
                .foregroundColor(Theme.primaryAccent)
            }
        }
    }
    
    // MARK: - Spots Grid
    private var spotsGrid: some View {
        LazyVGrid(columns: columns, spacing: Spacing.lg) {
            ForEach(filteredAndSortedSpots) { spot in
                NavigationLink(destination: SpotDetailView(spot: spot)) {
                    SpotCardView(spot: spot)
                }
                .buttonStyle(.plain)
            }
        }
    }
    // MARK: - Filtering & Sorting Logic
    private var filteredAndSortedSpots: [Spot] {
        var result = spots
        
        // 1. Search
        if !searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            result = searchManager.search(query: searchText, spots: Array(result))
        }
        
        // 2. Filter by category
        if let selected = selectedCategory {
            result = result.filter { spot in
                spot.categories.contains { $0.id == selected.id }
            }
        }
        
        // 3. Sort
        if searchText.trimmingCharacters(in: .whitespaces).isEmpty {
            switch sortOption {
            case .dateAdded:
                result.sort { $0.dateAdded > $1.dateAdded }
            case .alphabetical:
                result.sort { $0.name < $1.name }
            case .rating:
                result.sort { $0.rating > $1.rating }
            case .visitedFirst:
                result.sort { $0.visited && !$1.visited }
            case .favoritesFirst:
                result.sort { $0.isFavorite && !$1.isFavorite }
            }
        }
        
        return result
    }

}
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Spot.self, Activity.self, Category.self, configurations: config)
    
    DataSeeder.seedIfNeeded(context: container.mainContext)
    
    return SpotListView()
        .modelContainer(container)
}
