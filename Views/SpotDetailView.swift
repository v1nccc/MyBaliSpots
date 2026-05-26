//
//  SpotDetailView.swift
//  MyBaliSpots
//
//  Created by Vincent on 10/03/26.
//

import SwiftUI
import SwiftData
import PhotosUI


enum DetailMode {
    case view
    case edit
    case add
}

struct SpotDetailView: View {
    var spot: Spot?
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var mode: DetailMode
    @State private var name: String = ""
    @State private var area: String = ""
    @State private var spotDescription: String = ""
    @State private var visited: Bool = false
    @State private var visitedDate: Date = Date()
    @State private var rating: Int = 0
    @State private var isFavorite: Bool = false
    @State private var bestTimeToVisit: BestTimeToVisit = .anytime
    @State private var priceMin: String = ""
    @State private var priceMax: String = ""
    @State private var tips: String = ""
    @State private var personalNotes: String = ""
    @State private var selectedCategories: [Category] = []
    @State private var activityNames: [String] = []
    @State private var activityDoneStates: [Bool] = []
    @State private var selectedImage: UIImage? = nil
    @State private var photosPickerItem: PhotosPickerItem? = nil
    
    @Query var allCategories: [Category]
    
    // MARK: - Initializer
    init(spot: Spot? = nil, mode: DetailMode = .view) {
        self.spot = spot
        self._mode = State(initialValue: mode)
    }
    
    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if mode == .view {
                        viewModeContent
                    } else {
                        editModeContent
                    }
                }
            }
        }
        .navigationTitle(mode == .add ? "New Spot" : (spot?.name ?? ""))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(mode == .edit || mode == .add)
        .toolbar {
            if mode == .view {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: Spacing.md) {
                        // Delete button
                        Button {
                            deleteSpot()
                        } label: {
                            Image(systemName: "trash.circle.fill")
                                .font(.title2)
                                .foregroundColor(Theme.secondaryAccent)
                        }
                        
                        // Edit button
                        Button {
                            loadSpotIntoFields()
                            mode = .edit
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title2)
                                .foregroundColor(Theme.primaryAccent)
                        }
                    }
                }
            }
            
            if mode == .edit || mode == .add {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        if mode == .add {
                            dismiss()
                        } else {
                            mode = .view
                        }
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveSpot()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            if mode == .add {
                activityNames = [""]
                activityDoneStates = [false]
            }
        }
    }
    
    // MARK: - Load Spot Data Into Editable Fields
    private func loadSpotIntoFields() {
        guard let spot = spot else { return }
        name = spot.name
        area = spot.area
        spotDescription = spot.spotDescription
        visited = spot.visited
        visitedDate = spot.visitedDate ?? Date()
        rating = spot.rating
        isFavorite = spot.isFavorite
        bestTimeToVisit = spot.bestTimeToVisit
        priceMin = spot.priceMin > 0 ? "\(spot.priceMin)" : ""
        priceMax = spot.priceMax > 0 ? "\(spot.priceMax)" : ""
        tips = spot.tips
        personalNotes = spot.personalNotes
        selectedCategories = spot.categories
        activityNames = spot.activities.map { $0.name }
        activityDoneStates = spot.activities.map { $0.isDone }
        selectedImage = PhotoManager.loadImage(filename: spot.photoFilename)
    }
    
    // MARK: - Save (placeholder — completed in Step 8)
    // MARK: - Save Spot
    private func saveSpot() {
        // Validate — at minimum need a name
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        // Handle photo
        var photoFilename: String? = spot?.photoFilename
        if let selectedImage = selectedImage {
            // Delete old photo if replacing
            if mode == .edit {
                PhotoManager.deleteImage(filename: spot?.photoFilename)
            }
            photoFilename = PhotoManager.saveImage(selectedImage)
        }
        
        if mode == .add {
            // CREATE new spot
            let newSpot = Spot(
                name: name.trimmingCharacters(in: .whitespaces),
                area: area.trimmingCharacters(in: .whitespaces),
                spotDescription: spotDescription.trimmingCharacters(in: .whitespaces),
                photoFilename: photoFilename,
                visited: visited,
                visitedDate: visited ? visitedDate : nil,
                rating: rating,
                isFavorite: isFavorite,
                bestTimeToVisit: bestTimeToVisit,
                priceMin: Int(priceMin) ?? 0,
                priceMax: Int(priceMax) ?? 0,
                tips: tips.trimmingCharacters(in: .whitespaces),
                personalNotes: personalNotes.trimmingCharacters(in: .whitespaces),
                categories: selectedCategories
            )
            
            // Add activities
            for (index, actName) in activityNames.enumerated() {
                let trimmed = actName.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty {
                    let activity = Activity(
                        name: trimmed,
                        isDone: activityDoneStates[index]
                    )
                    newSpot.activities.append(activity)
                }
            }
            
            modelContext.insert(newSpot)
            
        } else if mode == .edit, let spot = spot {
            // UPDATE existing spot
            spot.name = name.trimmingCharacters(in: .whitespaces)
            spot.area = area.trimmingCharacters(in: .whitespaces)
            spot.spotDescription = spotDescription.trimmingCharacters(in: .whitespaces)
            spot.photoFilename = photoFilename
            spot.visited = visited
            spot.visitedDate = visited ? visitedDate : nil
            spot.rating = rating
            spot.isFavorite = isFavorite
            spot.bestTimeToVisit = bestTimeToVisit
            spot.priceMin = Int(priceMin) ?? 0
            spot.priceMax = Int(priceMax) ?? 0
            spot.tips = tips.trimmingCharacters(in: .whitespaces)
            spot.personalNotes = personalNotes.trimmingCharacters(in: .whitespaces)
            spot.categories = selectedCategories
            
            // Rebuild activities — delete old, create new
            for activity in spot.activities {
                modelContext.delete(activity)
            }
            spot.activities = []
            
            for (index, actName) in activityNames.enumerated() {
                let trimmed = actName.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty {
                    let activity = Activity(
                        name: trimmed,
                        isDone: activityDoneStates[index]
                    )
                    spot.activities.append(activity)
                }
            }
        }
        
        // Save to SwiftData
        do {
            try modelContext.save()
        } catch {
            print("❌ Failed to save: \(error)")
        }
        
        // Navigate back
        if mode == .add {
            dismiss()
        } else {
            mode = .view
        }
    }
    
    // MARK: - Delete Spot
    private func deleteSpot() {
        guard let spot = spot else { return }
        // Delete photo file from Documents
        PhotoManager.deleteImage(filename: spot.photoFilename)
        // Delete from SwiftData (cascade deletes activities)
        modelContext.delete(spot)
        dismiss()
    }
    // MARK: - VIEW MODE CONTENT
    private var viewModeContent: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            photoSection
            
            VStack(alignment: .leading, spacing: Spacing.lg) {
                areaSection
                
                if let spot = spot, !spot.spotDescription.isEmpty {
                    descriptionSection
                }
                
                visitedSection
                
                if let spot = spot, spot.rating > 0 {
                    ratingSection
                }
                
                bestTimeSection
                
                if let spot = spot, !spot.categories.isEmpty {
                    categoriesSection
                }
                
                priceSection
                
                if let spot = spot, !spot.activities.isEmpty {
                    activitiesSection
                }
                
                if let spot = spot, !spot.tips.isEmpty {
                    tipsSection
                }
                
                if let spot = spot, !spot.personalNotes.isEmpty {
                    personalNotesSection
                }
                
                Spacer(minLength: Spacing.xl)
            }
            .padding(.horizontal, Spacing.lg)
        }
    }
    
    // MARK: - Photo Section
    private var photoSection: some View {
        Group {
            if let image = PhotoManager.loadImage(filename: spot?.photoFilename) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                    .clipped()
            } else {
                LinearGradient(
                    colors: [
                        Theme.primaryAccent.opacity(0.4),
                        Theme.secondaryAccent.opacity(0.4)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 260)
                .overlay(
                    VStack(spacing: Spacing.sm) {
                        Image(systemName: "photo")
                            .font(.system(size: 40))
                        Text("No Photo")
                            .font(.chipFont)
                    }
                    .foregroundColor(.white.opacity(0.7))
                )
            }
        }
    }
    
    // MARK: - Area
    private var areaSection: some View {
        HStack {
            Image(systemName: "mappin.circle.fill")
                .foregroundColor(Theme.secondaryAccent)
            Text(spot?.area ?? "")
                .font(.bodyText)
                .foregroundColor(Theme.textSecondary)
            
            Spacer()
            
            Button {
                spot?.isFavorite.toggle()
            } label: {
                Image(systemName: spot?.isFavorite == true ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundColor(spot?.isFavorite == true ? Theme.secondaryAccent : Theme.textSecondary)
            }
        }
    }
    
    // MARK: - Description
    private var descriptionSection: some View {
        Text(spot?.spotDescription ?? "")
            .font(.bodyText)
            .foregroundColor(Theme.textPrimary)
            .lineSpacing(4)
    }
    
    // MARK: - Visited
    private var visitedSection: some View {
        HStack {
            Text("Visited?")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            Toggle("", isOn: Binding(
                get: { spot?.visited ?? false },
                set: { newValue in
                    spot?.visited = newValue
                    if newValue {
                        spot?.visitedDate = Date()
                    } else {
                        spot?.visitedDate = nil
                    }
                }
            ))
            .tint(Theme.primaryAccent)
        }
    }
    
    // MARK: - Rating
    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Rating")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= (spot?.rating ?? 0) ? "star.fill" : "star")
                        .foregroundColor(star <= (spot?.rating ?? 0) ? .orange : Theme.divider)
                        .font(.title3)
                }
            }
        }
    }
    
    // MARK: - Best Time to Visit
    private var bestTimeSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Best Time to Visit")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Spacing.sm) {
                Image(systemName: iconForTime(spot?.bestTimeToVisit ?? .anytime))
                    .foregroundColor(Theme.primaryAccent)
                Text(spot?.bestTimeToVisit.rawValue ?? "Anytime")
                    .font(.bodyText)
                    .foregroundColor(Theme.textPrimary)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(Theme.primaryAccent.opacity(0.1))
            .cornerRadius(Spacing.chipCornerRadius)
        }
    }
    
    // MARK: - Categories
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Categories")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            FlowLayout(spacing: Spacing.sm) {
                ForEach(spot?.categories ?? []) { category in
                    CategoryChipView(
                        name: category.name,
                        colorHex: category.colorHex,
                        isSelected: true
                    )
                }
            }
        }
    }
    
    // MARK: - Price Range
    private var priceSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Price Range")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            Text(spot?.formattedPriceRange ?? "Free")
                .font(.bodyText)
                .foregroundColor(Theme.primaryAccent)
                .fontWeight(.medium)
        }
    }
    
    // MARK: - Activities
    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Things to Do")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: Spacing.xs) {
                ForEach(spot?.activities ?? []) { activity in
                    HStack(spacing: Spacing.md) {
                        Button {
                            activity.isDone.toggle()
                        } label: {
                            Image(systemName: activity.isDone ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(activity.isDone ? Theme.primaryAccent : Theme.textSecondary)
                                .font(.title3)
                        }
                        
                        Text(activity.name)
                            .font(.bodyText)
                            .foregroundColor(Theme.textPrimary)
                            .strikethrough(activity.isDone, color: Theme.textSecondary)
                        
                        Spacer()
                    }
                    .padding(.vertical, Spacing.xs)
                }
            }
        }
    }
    
    // MARK: - Tips
    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Tips")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(alignment: .top, spacing: Spacing.md) {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Theme.secondaryAccent)
                Text(spot?.tips ?? "")
                    .font(.bodyText)
                    .foregroundColor(Theme.textPrimary)
                    .lineSpacing(4)
            }
            .padding(Spacing.md)
            .background(Theme.secondaryAccent.opacity(0.08))
            .cornerRadius(Spacing.cardCornerRadius)
        }
    }
    
    // MARK: - Personal Notes
    private var personalNotesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Personal Notes")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(alignment: .top, spacing: Spacing.md) {
                Image(systemName: "note.text")
                    .foregroundColor(Theme.primaryAccent)
                Text(spot?.personalNotes ?? "")
                    .font(.bodyText)
                    .foregroundColor(Theme.textPrimary)
                    .lineSpacing(4)
            }
            .padding(Spacing.md)
            .background(Theme.primaryAccent.opacity(0.08))
            .cornerRadius(Spacing.cardCornerRadius)
        }
    }
    // MARK: - ==========================================
    // MARK: - EDIT / ADD MODE CONTENT
    // MARK: - ==========================================
        
    private var editModeContent: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            // Photo Picker
            editPhotoSection
            
            VStack(alignment: .leading, spacing: Spacing.lg) {
                // Name
                editNameSection
                
                // Area
                editAreaSection
                
                // Description
                editDescriptionSection
                
                // Visited
                editVisitedSection
                
                // Rating
                editRatingSection
                
                // Best Time to Visit
                editBestTimeSection
                
                // Categories
                editCategoriesSection
                
                // Price Range
                editPriceSection
                
                // Activities
                editActivitiesSection
                
                // Tips
                editTipsSection
                
                // Personal Notes
                editPersonalNotesSection
                
                Spacer(minLength: Spacing.xl)
            }
            .padding(.horizontal, Spacing.lg)
        }
    }

    // MARK: - Edit: Photo
    private var editPhotoSection: some View {
        PhotosPicker(selection: $photosPickerItem, matching: .images) {
            ZStack {
                if let selectedImage = selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipped()
                } else {
                    LinearGradient(
                        colors: [
                            Theme.primaryAccent.opacity(0.3),
                            Theme.secondaryAccent.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(height: 220)
                }
                
                // Overlay with camera icon
                VStack(spacing: Spacing.sm) {
                    Image(systemName: "camera.circle.fill")
                        .font(.system(size: 44))
                    Text(selectedImage == nil ? "Add Photo" : "Change Photo")
                        .font(.chipFont)
                }
                .foregroundColor(.white)
            }
        }
        .onChange(of: photosPickerItem) { _, newValue in
            Task {
                if let newValue = newValue,
                   let data = try? await newValue.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    selectedImage = image
                }
            }
        }
    }

    // MARK: - Edit: Name
    private var editNameSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Name")
                .font(.chipFont)
                .foregroundColor(Theme.textSecondary)
            
            TextField("e.g. Tanjung Benoa", text: $name)
                .font(.bodyText)
                .padding(Spacing.md)
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }

    // MARK: - Edit: Area
    private var editAreaSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Area")
                .font(.chipFont)
                .foregroundColor(Theme.textSecondary)
            
            TextField("e.g. South Kuta, Badung", text: $area)
                .font(.bodyText)
                .padding(Spacing.md)
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }

    // MARK: - Edit: Description
    private var editDescriptionSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Description")
                .font(.chipFont)
                .foregroundColor(Theme.textSecondary)
            
            TextEditor(text: $spotDescription)
                .font(.bodyText)
                .frame(minHeight: 100)
                .padding(Spacing.sm)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }

    // MARK: - Edit: Visited
    private var editVisitedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Toggle(isOn: $visited) {
                Text("Visited")
                    .font(.sectionHeader)
                    .foregroundColor(Theme.textPrimary)
            }
            .tint(Theme.primaryAccent)
            
            if visited {
                DatePicker(
                    "Visit Date",
                    selection: $visitedDate,
                    displayedComponents: .date
                )
                .font(.bodyText)
            }
        }
    }

    // MARK: - Edit: Rating
    private var editRatingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Rating")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Spacing.sm) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        if rating == star {
                            rating = 0  // tap same star to clear
                        } else {
                            rating = star
                        }
                    } label: {
                        Image(systemName: star <= rating ? "star.fill" : "star")
                            .foregroundColor(star <= rating ? .orange : Theme.divider)
                            .font(.title2)
                    }
                }
                
                if rating > 0 {
                    Button {
                        rating = 0
                    } label: {
                        Text("Clear")
                            .font(.chipFont)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Edit: Best Time to Visit
    private var editBestTimeSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Best Time to Visit")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    ForEach(BestTimeToVisit.allCases, id: \.self) { time in
                        Button {
                            bestTimeToVisit = time
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: iconForTime(time))
                                    .font(.caption)
                                Text(time.rawValue)
                                    .font(.chipFont)
                            }
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                            .background(
                                bestTimeToVisit == time
                                    ? Theme.primaryAccent
                                    : Theme.primaryAccent.opacity(0.1)
                            )
                            .foregroundColor(
                                bestTimeToVisit == time ? .white : Theme.primaryAccent
                            )
                            .cornerRadius(Spacing.chipCornerRadius)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Edit: Categories
    private var editCategoriesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Categories")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            FlowLayout(spacing: Spacing.sm) {
                ForEach(allCategories) { category in
                    let isSelected = selectedCategories.contains { $0.id == category.id }
                    
                    CategoryChipView(
                        name: category.name,
                        colorHex: category.colorHex,
                        isSelected: isSelected
                    )
                    .onTapGesture {
                        if isSelected {
                            selectedCategories.removeAll { $0.id == category.id }
                        } else {
                            selectedCategories.append(category)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Edit: Price Range
    private var editPriceSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Price Range (Rp)")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Min")
                        .font(.chipFont)
                        .foregroundColor(Theme.textSecondary)
                    TextField("0", text: $priceMin)
                        .font(.bodyText)
                        .keyboardType(.numberPad)
                        .padding(Spacing.md)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
                
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("Max")
                        .font(.chipFont)
                        .foregroundColor(Theme.textSecondary)
                    TextField("0", text: $priceMax)
                        .font(.bodyText)
                        .keyboardType(.numberPad)
                        .padding(Spacing.md)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                }
            }
        }
    }

    // MARK: - Edit: Activities
    private var editActivitiesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text("Activities")
                    .font(.sectionHeader)
                    .foregroundColor(Theme.textPrimary)
                
                Spacer()
                
                Button {
                    activityNames.append("")
                    activityDoneStates.append(false)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(Theme.primaryAccent)
                        .font(.title3)
                }
            }
            
            ForEach(activityNames.indices, id: \.self) { index in
                HStack(spacing: Spacing.sm) {
                    Button {
                        activityDoneStates[index].toggle()
                    } label: {
                        Image(systemName: activityDoneStates[index] ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(activityDoneStates[index] ? Theme.primaryAccent : Theme.textSecondary)
                            .font(.title3)
                    }
                    
                    TextField("Activity name", text: $activityNames[index])
                        .font(.bodyText)
                        .padding(Spacing.sm)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    
                    Button {
                        activityNames.remove(at: index)
                        activityDoneStates.remove(at: index)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(Theme.secondaryAccent)
                            .font(.caption)
                    }
                }
            }
        }
    }

    // MARK: - Edit: Tips
    private var editTipsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Tips")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            TextEditor(text: $tips)
                .font(.bodyText)
                .frame(minHeight: 80)
                .padding(Spacing.sm)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }

    // MARK: - Edit: Personal Notes
    private var editPersonalNotesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("Personal Notes")
                .font(.sectionHeader)
                .foregroundColor(Theme.textPrimary)
            
            TextEditor(text: $personalNotes)
                .font(.bodyText)
                .frame(minHeight: 80)
                .padding(Spacing.sm)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGray6))
                .cornerRadius(10)
        }
    }
    
    // MARK: - Helper: Icon for Time
    private func iconForTime(_ time: BestTimeToVisit) -> String {
        switch time {
        case .earlyMorning: return "sunrise"
        case .morning: return "sun.and.horizon"
        case .afternoon: return "sun.max"
        case .sunset: return "sunset"
        case .night: return "moon.stars"
        case .anytime: return "clock"
        }
    }
}

#Preview("View Mode") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Spot.self, Activity.self, Category.self, configurations: config)
    
    let sports = Category(name: "Sports", colorHex: "#3B82F6")
    let adventure = Category(name: "Adventure", colorHex: "#F97316")
    let outdoor = Category(name: "Outdoor", colorHex: "#22C55E")
    
    let spot = Spot(
        name: "Tanjung Benoa",
        area: "South Kuta, Badung",
        spotDescription: "Tanjung Benoa Water Sports offers a huge variety of watersports, from jet ski, parasailing, snorkeling, scuba diving, seawalker, fly board and your choice of water based activities is limitless.",
        visited: true,
        visitedDate: Date(),
        rating: 4,
        isFavorite: true,
        bestTimeToVisit: .morning,
        priceMin: 150_000,
        priceMax: 250_000,
        tips: "Bargain hard! The listed prices are usually double what you'll actually pay.",
        personalNotes: "I've tried the jetski, but it was with the instructor, would like to try it alone next time.",
        categories: [sports, adventure, outdoor]
    )
    
    let activities = [
        Activity(name: "Jetski", isDone: true),
        Activity(name: "Banana Boat", isDone: true),
        Activity(name: "Snorkeling", isDone: false),
    ]
    for activity in activities {
        spot.activities.append(activity)
    }
    
    container.mainContext.insert(spot)
    
    return NavigationStack {
        SpotDetailView(spot: spot)
    }
    .modelContainer(container)
}

#Preview("Add Mode") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Spot.self, Activity.self, Category.self, configurations: config)
    
    // Insert default categories so they show in edit mode
    let categories = [
        Category(name: "Sports", colorHex: "#3B82F6"),
        Category(name: "Outdoor", colorHex: "#22C55E"),
        Category(name: "Adventure", colorHex: "#F97316"),
        Category(name: "Food", colorHex: "#EF4444"),
        Category(name: "Cultural", colorHex: "#A855F7"),
    ]
    for cat in categories {
        container.mainContext.insert(cat)
    }
    
    return NavigationStack {
        SpotDetailView(mode: .add)
    }
    .modelContainer(container)
}
