import SwiftUI

struct SavedListView: View {
    @EnvironmentObject var savedFragranceService: SavedFragranceService
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.purple.opacity(0.1), Color.blue.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                } else if savedFragranceService.savedFragrances.isEmpty {
                    emptyStateView
                } else {
                    savedFragrancesList
                }
            }
            .navigationTitle("Saved")
            .refreshable {
                await loadSavedFragrances()
            }
            .onAppear {
                loadSavedFragrances()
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
    }
    
    // MARK: - Empty State View
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "bookmark")
                .font(.system(size: 60))
                .foregroundColor(.purple.opacity(0.6))
            
            Text("No Saved Fragrances")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Start exploring and save your favorite fragrances to see them here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Saved Fragrances List
    
    private var savedFragrancesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(savedFragranceService.savedFragrances) { fragrance in
                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                        SavedFragranceCard(fragrance: fragrance)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    // MARK: - Helper Methods
    
    private func loadSavedFragrances() {
        Task {
            isLoading = true
            do {
                try await savedFragranceService.fetchSavedFragrances()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isLoading = false
        }
    }
}

// MARK: - Saved Fragrance Card

struct SavedFragranceCard: View {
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
                        .foregroundColor(.purple)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.purple.opacity(0.1))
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
    SavedListView()
        .environmentObject(SavedFragranceService())
}

