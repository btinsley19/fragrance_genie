import SwiftUI

struct SearchView: View {
    @EnvironmentObject var fragranceService: FragranceService
    @State private var searchText = ""
    @State private var searchResults: [Fragrance] = []
    @State private var isSearching = false
    @State private var showError = false
    @State private var errorMessage: String?
    @State private var showFilters = false
    
    // Filter states
    @State private var selectedPriceTiers: Set<Int> = []
    @State private var selectedGenders: Set<String> = []
    @State private var selectedAccords: Set<String> = []
    @State private var selectedScentFamilies: Set<String> = []
    
    // Available options
    private let allPriceTiers = [1, 2, 3]
    private let allGenders = ["unisex", "men", "women"]
    // Accords from database analysis (sorted by frequency)
    private let allAccords = [
        "woody", "citrus", "fresh spicy", "white floral", "aromatic", "fruity",
        "sweet", "warm spicy", "floral", "musky", "powdery", "fresh", "leather",
        "green", "oud", "rose", "amber", "ozonic", "aquatic", "vanilla", "earthy",
        "tropical", "cinnamon", "soapy", "violet", "metallic", "mineral", "coffee",
        "marine", "aldehydic", "nutty", "rubber", "paper", "lavender", "vinyl",
        "animalic", "yellow floral", "mossy", "cannabis", "soft spicy", "balsamic", "smoky"
    ]
    
    var hasActiveFilters: Bool {
        !selectedPriceTiers.isEmpty ||
        !selectedGenders.isEmpty ||
        !selectedAccords.isEmpty ||
        !selectedScentFamilies.isEmpty
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.appMaroon(opacity: 0.05), Color.gray.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search bar and filter button
                    VStack(spacing: 12) {
                        searchBar
                        
                        // Active filters indicator
                        if hasActiveFilters {
                            activeFiltersView
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    
                    // Results
                    if isSearching {
                        ProgressView()
                            .padding(.top, 40)
                    } else if searchText.isEmpty && !hasActiveFilters {
                        emptySearchState
                    } else if searchResults.isEmpty {
                        noResultsState
                    } else {
                        searchResultsList
                    }
                }
            }
            .navigationTitle("Search")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showFilters = true
                    }) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "slider.horizontal.3")
                            
                            if hasActiveFilters {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 4, y: -4)
                            }
                        }
                    }
                }
            }
            .sheet(isPresented: $showFilters) {
                FilterSheet(
                    selectedPriceTiers: $selectedPriceTiers,
                    selectedGenders: $selectedGenders,
                    selectedAccords: $selectedAccords,
                    selectedScentFamilies: $selectedScentFamilies,
                    allPriceTiers: allPriceTiers,
                    allGenders: allGenders,
                    allAccords: allAccords,
                    onApply: {
                        showFilters = false
                        performSearch()
                    },
                    onClear: {
                        selectedPriceTiers.removeAll()
                        selectedGenders.removeAll()
                        selectedAccords.removeAll()
                        selectedScentFamilies.removeAll()
                        performSearch()
                    }
                )
            }
            .alert("Error", isPresented: $showError) {
                Button("OK") {
                    showError = false
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .onChange(of: searchText) { oldValue, newValue in
                if newValue.isEmpty && !hasActiveFilters {
                    searchResults = []
                } else {
                    performSearch()
                }
            }
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search fragrances...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .onSubmit {
                    performSearch()
                }
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                    if !hasActiveFilters {
                        searchResults = []
                    } else {
                        performSearch()
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    // MARK: - Active Filters View
    
    private var activeFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(selectedPriceTiers), id: \.self) { tier in
                    FilterChip(
                        text: PriceTier(rawValue: tier)?.display ?? "$",
                        onRemove: {
                            selectedPriceTiers.remove(tier)
                            performSearch()
                        }
                    )
                }
                
                ForEach(Array(selectedGenders), id: \.self) { gender in
                    FilterChip(
                        text: Gender(rawValue: gender)?.display ?? gender.capitalized,
                        onRemove: {
                            selectedGenders.remove(gender)
                            performSearch()
                        }
                    )
                }
                
                ForEach(Array(selectedAccords.prefix(3)), id: \.self) { accord in
                    FilterChip(
                        text: accord.capitalized,
                        onRemove: {
                            selectedAccords.remove(accord)
                            performSearch()
                        }
                    )
                }
                
                ForEach(Array(selectedScentFamilies), id: \.self) { family in
                    FilterChip(
                        text: QuizConfig.ScentFamily(rawValue: family)?.displayName ?? family.capitalized,
                        onRemove: {
                            selectedScentFamilies.remove(family)
                            performSearch()
                        }
                    )
                }
                
                if selectedAccords.count > 3 {
                    Text("+\(selectedAccords.count - 3) more")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Empty Search State
    
    private var emptySearchState: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.appMaroon.opacity(0.6))
            
            Text("Search Fragrances")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Search by name, brand, accord, or scent family")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                showFilters = true
            }) {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                    Text("Filter Results")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.appMaroon)
                .cornerRadius(12)
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - No Results State
    
    private var noResultsState: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.appMaroon.opacity(0.6))
            
            Text("No Results Found")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Try adjusting your search or filters")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if hasActiveFilters {
                Button(action: {
                    selectedPriceTiers.removeAll()
                    selectedGenders.removeAll()
                    selectedAccords.removeAll()
                    selectedScentFamilies.removeAll()
                    performSearch()
                }) {
                    Text("Clear All Filters")
                        .font(.headline)
                        .foregroundColor(.appMaroon)
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Search Results List
    
    private var searchResultsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(searchResults) { fragrance in
                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                        SearchResultCard(fragrance: fragrance)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    // MARK: - Helper Methods
    
    private func performSearch() {
        Task {
            isSearching = true
            do {
                let query = searchText.isEmpty ? nil : searchText
                let priceTiers = selectedPriceTiers.isEmpty ? nil : Array(selectedPriceTiers)
                let genders = selectedGenders.isEmpty ? nil : Array(selectedGenders)
                let accords = selectedAccords.isEmpty ? nil : Array(selectedAccords)
                let scentFamilies = selectedScentFamilies.isEmpty ? nil : Array(selectedScentFamilies)
                
                let results = try await fragranceService.searchAndFilterFragrances(
                    query: query,
                    priceTiers: priceTiers,
                    genders: genders,
                    accords: accords,
                    scentFamilies: scentFamilies
                )
                
                await MainActor.run {
                    searchResults = results
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showError = true
                    isSearching = false
                }
            }
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let text: String
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
            
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 12))
            }
        }
        .foregroundColor(.appMaroon)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.appMaroon.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Filter Sheet

struct FilterSheet: View {
    @Binding var selectedPriceTiers: Set<Int>
    @Binding var selectedGenders: Set<String>
    @Binding var selectedAccords: Set<String>
    @Binding var selectedScentFamilies: Set<String>
    
    let allPriceTiers: [Int]
    let allGenders: [String]
    let allAccords: [String]
    
    let onApply: () -> Void
    let onClear: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            Form {
                // Price Tier Section
                Section("Price Tier") {
                    ForEach(allPriceTiers, id: \.self) { tier in
                        Toggle(isOn: Binding(
                            get: { selectedPriceTiers.contains(tier) },
                            set: { isOn in
                                if isOn {
                                    selectedPriceTiers.insert(tier)
                                } else {
                                    selectedPriceTiers.remove(tier)
                                }
                            }
                        )) {
                            Text(PriceTier(rawValue: tier)?.display ?? "$")
                        }
                    }
                }
                
                // Gender Section
                Section("Gender") {
                    ForEach(allGenders, id: \.self) { gender in
                        Toggle(isOn: Binding(
                            get: { selectedGenders.contains(gender) },
                            set: { isOn in
                                if isOn {
                                    selectedGenders.insert(gender)
                                } else {
                                    selectedGenders.remove(gender)
                                }
                            }
                        )) {
                            Text(Gender(rawValue: gender)?.display ?? gender.capitalized)
                        }
                    }
                }
                
                // Scent Family Section
                Section("Scent Family") {
                    ForEach(QuizConfig.ScentFamily.allCases, id: \.self) { family in
                        Toggle(isOn: Binding(
                            get: { selectedScentFamilies.contains(family.rawValue) },
                            set: { isOn in
                                if isOn {
                                    selectedScentFamilies.insert(family.rawValue)
                                } else {
                                    selectedScentFamilies.remove(family.rawValue)
                                }
                            }
                        )) {
                            Text(family.displayName)
                        }
                    }
                }
                
                // Accord Section (scrollable)
                Section {
                    ForEach(allAccords, id: \.self) { accord in
                        Toggle(isOn: Binding(
                            get: { selectedAccords.contains(accord) },
                            set: { isOn in
                                if isOn {
                                    selectedAccords.insert(accord)
                                } else {
                                    selectedAccords.remove(accord)
                                }
                            }
                        )) {
                            Text(accord.capitalized)
                        }
                    }
                } header: {
                    Text("Accords")
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear All") {
                        onClear()
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        onApply()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Search Result Card

struct SearchResultCard: View {
    let fragrance: Fragrance
    
    var body: some View {
        HStack(spacing: 16) {
            // Fragrance image
            AsyncImage(url: URL(string: fragrance.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 100, height: 100)
            .cornerRadius(12)
            .clipped()
            
            // Fragrance info
            VStack(alignment: .leading, spacing: 8) {
                Text(fragrance.name)
                    .font(.headline)
                    .lineLimit(2)
                    .foregroundColor(.primary)
                
                Text(fragrance.brand)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    // Price tier
                    Text(fragrance.priceTierDisplay)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.appMaroon)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.appMaroon.opacity(0.1))
                        .cornerRadius(5)
                    
                    // Rating
                    if let rating = fragrance.ratingValue {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption2)
                            Text(String(format: "%.1f", rating))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    SearchView()
        .environmentObject(FragranceService())
}
