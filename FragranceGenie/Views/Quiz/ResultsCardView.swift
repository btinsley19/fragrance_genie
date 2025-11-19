import SwiftUI

/// Spotify Wrapped-style results card view for sharing
struct ResultsCardView: View {
    let recommendations: [Fragrance]
    let feelings: [String]
    let scentFamilies: [String]
    let userName: String?
    
    // Card dimensions (optimized for sharing - taller to fit all content)
    private let cardWidth: CGFloat = 1080
    private let cardHeight: CGFloat = 1620 // Increased to fit all 5 recommendations
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.4, green: 0.2, blue: 0.8), // Purple
                    Color(red: 0.2, green: 0.4, blue: 0.9)  // Blue
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(spacing: 0) {
                // Header section
                VStack(spacing: 12) {
                    // App logo/title
                    Text("FRAGRANCE GENIE")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(4)
                    
                    if let userName = userName {
                        Text("\(userName)'s")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    
                    Text("PERFECT SCENTS")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .padding(.top, 80)
                .padding(.bottom, 40)
                
                // Feelings and scent families
                VStack(spacing: 20) {
                    if !feelings.isEmpty {
                        VStack(spacing: 12) {
                            Text("YOU WANT TO FEEL")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                                .tracking(2)
                            
                            // Use flexible wrapping layout instead of ScrollView for image generation
                            HStack(spacing: 10) {
                                ForEach(feelings.prefix(4), id: \.self) { feeling in
                                    Text(QuizConfig.Feeling(rawValue: feeling)?.displayName ?? feeling.capitalized)
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(Color.white.opacity(0.2))
                                        .cornerRadius(16)
                                }
                            }
                            .padding(.horizontal, 40)
                            
                            // Show additional feelings if more than 4
                            if feelings.count > 4 {
                                HStack(spacing: 10) {
                                    ForEach(Array(feelings.dropFirst(4)), id: \.self) { feeling in
                                        Text(QuizConfig.Feeling(rawValue: feeling)?.displayName ?? feeling.capitalized)
                                            .font(.system(size: 24, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 10)
                                            .background(Color.white.opacity(0.2))
                                            .cornerRadius(16)
                                    }
                                }
                                .padding(.horizontal, 40)
                            }
                        }
                    }
                    
                    if !scentFamilies.isEmpty {
                        VStack(spacing: 12) {
                            Text("YOUR SCENT FAMILIES")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                                .tracking(2)
                            
                            // Use flexible wrapping layout instead of ScrollView for image generation
                            HStack(spacing: 10) {
                                ForEach(scentFamilies.prefix(4), id: \.self) { family in
                                    Text(QuizConfig.ScentFamily(rawValue: family)?.displayName ?? family.capitalized)
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(Color.white.opacity(0.2))
                                        .cornerRadius(16)
                                }
                            }
                            .padding(.horizontal, 40)
                            
                            // Show additional scent families if more than 4
                            if scentFamilies.count > 4 {
                                HStack(spacing: 10) {
                                    ForEach(Array(scentFamilies.dropFirst(4)), id: \.self) { family in
                                        Text(QuizConfig.ScentFamily(rawValue: family)?.displayName ?? family.capitalized)
                                            .font(.system(size: 24, weight: .medium))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 20)
                                            .padding(.vertical, 10)
                                            .background(Color.white.opacity(0.2))
                                            .cornerRadius(16)
                                    }
                                }
                                .padding(.horizontal, 40)
                            }
                        }
                    }
                }
                .padding(.bottom, 40)
                
                // Top 5 Recommendations
                VStack(spacing: 16) {
                    Text("YOUR TOP 5")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(2)
                        .padding(.bottom, 16)
                    
                    VStack(spacing: 12) {
                        ForEach(Array(recommendations.enumerated()), id: \.element.id) { index, fragrance in
                            RecommendationRowCard(
                                fragrance: fragrance,
                                rank: index + 1
                            )
                        }
                    }
                    .padding(.horizontal, 60)
                }
                .padding(.bottom, 60)
                
                // Footer
                VStack(spacing: 8) {
                    Text("Discover your perfect scent")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("fragrancegenie.app")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.bottom, 60)
            }
        }
        .frame(width: cardWidth, height: cardHeight)
    }
}

// MARK: - Recommendation Row Card

struct RecommendationRowCard: View {
    let fragrance: Fragrance
    let rank: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 50, height: 50)
                
                Text("\(rank)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color(red: 0.4, green: 0.2, blue: 0.8))
            }
            
            // Fragrance image - use AsyncImage for better loading
            AsyncImage(url: URL(string: fragrance.imageUrl)) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .overlay(
                            ProgressView()
                                .tint(.white)
                        )
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.white.opacity(0.5))
                        )
                @unknown default:
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                }
            }
            .frame(width: 100, height: 100)
            .cornerRadius(14)
            .clipped()
            
            // Fragrance info
            VStack(alignment: .leading, spacing: 6) {
                Text(fragrance.name)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(fragrance.brand)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(1)
                
                HStack(spacing: 10) {
                    Text(fragrance.priceTierDisplay)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(8)
                    
                    if let rating = fragrance.ratingValue {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 16))
                            Text(String(format: "%.1f", rating))
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }
}

#Preview {
    ResultsCardView(
        recommendations: [
            Fragrance(
                id: UUID(),
                name: "Sample Fragrance 1",
                brand: "Sample Brand",
                priceTier: 2,
                imageUrl: "https://example.com/image.jpg",
                purchaseUrl: nil,
                ratingValue: 4.5,
                topNotes: [],
                middleNotes: [],
                baseNotes: [],
                accord1: "citrus",
                accord2: "floral",
                accord3: nil,
                accord4: nil,
                accord5: nil,
                description: nil,
                gender: "unisex",
                createdAt: nil,
                updatedAt: nil
            )
        ],
        feelings: ["bold", "sensual"],
        scentFamilies: ["woody", "floral"],
        userName: "Alex"
    )
}

