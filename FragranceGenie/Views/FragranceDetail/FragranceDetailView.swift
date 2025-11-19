import SwiftUI

struct FragranceDetailView: View {
    let fragrance: Fragrance
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @EnvironmentObject var fragranceService: FragranceService
    @State private var isSaved = false
    @State private var isLoadingSaved = false
    @State private var showError = false
    @State private var errorMessage: String?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero Image
                AsyncImage(url: URL(string: fragrance.imageUrl)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.purple.opacity(0.3), Color.blue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 350, maxHeight: 350)
                .clipped()
                .overlay(
                    // Gradient overlay for better text readability
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.3)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                
                VStack(alignment: .leading, spacing: 20) {
                    // Header Info
                    VStack(alignment: .leading, spacing: 12) {
                        Text(fragrance.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(fragrance.brand)
                            .font(.title2)
                            .foregroundColor(.secondary)
                            .lineLimit(nil)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Rating and Price Tier
                        HStack(spacing: 16) {
                            if let rating = fragrance.ratingValue {
                                HStack(spacing: 4) {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    Text(String(format: "%.1f", rating))
                                        .font(.headline)
                                }
                            }
                            
                            Text(fragrance.priceTierDisplay)
                                .font(.headline)
                                .foregroundColor(.purple)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(8)
                            
                            if let gender = fragrance.gender {
                                Text(gender.capitalized)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.gray.opacity(0.1))
                                    .cornerRadius(8)
                            }
                            
                            Spacer(minLength: 0)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    Divider()
                        .padding(.horizontal, 20)
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        // Save/Unsave Button
                        Button(action: toggleSave) {
                            HStack {
                                if isLoadingSaved {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                                }
                                Text(isSaved ? "Saved" : "Save")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isSaved ? Color.purple : Color.gray)
                            .cornerRadius(12)
                        }
                        .disabled(isLoadingSaved)
                        
                        // Purchase Button
                        if let purchaseUrl = fragrance.purchaseUrl, let url = URL(string: purchaseUrl) {
                            Link(destination: url) {
                                HStack {
                                    Image(systemName: "cart")
                                    Text("Buy Now")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Description
                    if let description = fragrance.description {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("About")
                                .font(.title3)
                                .fontWeight(.bold)
                            
                            Text(description)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Notes Section
                    if !fragrance.topNotes.isEmpty || !fragrance.middleNotes.isEmpty || !fragrance.baseNotes.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Fragrance Notes")
                                .font(.title3)
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            if !fragrance.topNotes.isEmpty {
                                NoteSection(title: "Top Notes", notes: fragrance.topNotes)
                            }
                            
                            if !fragrance.middleNotes.isEmpty {
                                NoteSection(title: "Middle Notes", notes: fragrance.middleNotes)
                            }
                            
                            if !fragrance.baseNotes.isEmpty {
                                NoteSection(title: "Base Notes", notes: fragrance.baseNotes)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Accords Section
                    if !fragrance.accords.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Accords")
                                .font(.title3)
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 8)], spacing: 8) {
                                ForEach(fragrance.accords, id: \.self) { accord in
                                    Text(accord.capitalized)
                                        .font(.subheadline)
                                        .foregroundColor(.purple)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.purple.opacity(0.1))
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer(minLength: 40)
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            checkIfSaved()
            trackView()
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
    }
    
    // MARK: - Helper Methods
    
    private func checkIfSaved() {
        Task {
            isSaved = await savedFragranceService.isSaved(fragrance)
        }
    }
    
    private func toggleSave() {
        Task {
            isLoadingSaved = true
            do {
                if isSaved {
                    try await savedFragranceService.unsaveFragrance(fragrance)
                    isSaved = false
                } else {
                    try await savedFragranceService.saveFragrance(fragrance)
                    isSaved = true
                }
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoadingSaved = false
        }
    }
    
    private func trackView() {
        Task {
            try? await fragranceService.trackAction(fragranceId: fragrance.id, action: .viewed)
        }
    }
}

// MARK: - Note Section

struct NoteSection: View {
    let title: String
    let notes: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 8)], spacing: 8) {
                ForEach(notes, id: \.self) { note in
                    Text(note)
                        .font(.subheadline)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
            }
        }
    }
}


#Preview {
    NavigationView {
        FragranceDetailView(
            fragrance: Fragrance(
                id: UUID(),
                name: "Sample Fragrance",
                brand: "Sample Brand",
                priceTier: 2,
                imageUrl: "https://example.com/image.jpg",
                purchaseUrl: "https://example.com",
                ratingValue: 4.5,
                topNotes: ["Bergamot", "Lemon", "Orange"],
                middleNotes: ["Jasmine", "Rose", "Lily"],
                baseNotes: ["Sandalwood", "Musk", "Vanilla"],
                accord1: "citrus",
                accord2: "floral",
                accord3: "woody",
                accord4: "sweet",
                accord5: "fresh",
                description: "A beautiful and elegant fragrance that combines citrus top notes with floral heart and woody base.",
                gender: "unisex",
                createdAt: nil,
                updatedAt: nil
            )
        )
        .environmentObject(SavedFragranceService())
        .environmentObject(FragranceService())
    }
}

