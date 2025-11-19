import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var fragranceService: FragranceService
    @State private var showQuiz = false
    @State private var isLoadingQuiz = false
    @State private var trendingFragrances: [Fragrance] = []
    @State private var isLoadingTrending = false
    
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
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Welcome header
                        VStack(spacing: 8) {
                            Text("Welcome to Fragrance Genie")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            if let user = authService.currentUser {
                                Text("Hello, \(user.email.components(separatedBy: "@").first ?? "there")")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Main content based on quiz state
                        if isLoadingQuiz {
                            ProgressView()
                                .padding(.top, 40)
                        } else if quizService.recommendations.isEmpty {
                            // No quiz taken yet - show CTA
                            noQuizView
                        } else {
                            // Show recommendations
                            recommendationsView
                        }
                        
                        // Trending section (placeholder for now)
                        trendingSection
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            showQuiz = true
                        }) {
                            Label("Take Quiz", systemImage: "sparkles")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: {
                            Task {
                                try? await authService.signOut()
                            }
                        }) {
                            Label("Sign Out", systemImage: "arrow.right.square")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .onAppear {
                loadLatestQuiz()
                loadTrendingFragrances()
            }
            .sheet(isPresented: $showQuiz) {
                QuizView()
            }
            .onChange(of: showQuiz) { oldValue, newValue in
                if !newValue {
                    // Quiz was dismissed, reload recommendations
                    loadLatestQuiz()
                }
            }
        }
    }
    
    // MARK: - No Quiz View
    
    private var noQuizView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 60))
                .foregroundColor(.purple)
            
            Text("Discover Your Perfect Scent")
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("Take our quick quiz to get personalized fragrance recommendations tailored just for you")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showQuiz = true
            }) {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Start Quiz")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
        .padding(.vertical, 60)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.5))
        .cornerRadius(20)
    }
    
    // MARK: - Recommendations View
    
    private var recommendationsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Your Recommendations")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: {
                    showQuiz = true
                }) {
                    Text("Retake Quiz")
                        .font(.subheadline)
                        .foregroundColor(.purple)
                }
            }
            
            Text("Based on your latest quiz")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                ForEach(Array(quizService.recommendations.enumerated()), id: \.element.id) { index, fragrance in
                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                        FragranceHomeCard(
                            fragrance: fragrance,
                            rank: index + 1
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(20)
    }
    
    // MARK: - Trending Section
    
    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Trending Scents")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Most popular fragrances right now")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            if isLoadingTrending {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .padding()
            } else if trendingFragrances.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("No trending data yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Start viewing and saving fragrances to see what's trending")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(trendingFragrances) { fragrance in
                            NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                TrendingFragranceCard(fragrance: fragrance)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.5))
        .cornerRadius(20)
    }
    
    // MARK: - Helper Methods
    
    private func loadLatestQuiz() {
        Task {
            isLoadingQuiz = true
            do {
                if let latestQuiz = try await quizService.fetchLatestQuiz() {
                    // Reload recommendations based on latest quiz
                    // For now, we'll need to re-run the recommendation logic
                    // This is a temporary solution - ideally we'd store recommendations
                    let recommendations = try await quizService.getRecommendations(
                        feelings: latestQuiz.feelings,
                        scentFamilies: latestQuiz.scentFamilies,
                        budgets: latestQuiz.budget
                    )
                    quizService.recommendations = recommendations
                } else {
                    quizService.recommendations = []
                }
            } catch {
                // If error, just clear recommendations
                quizService.recommendations = []
            }
            isLoadingQuiz = false
        }
    }
    
    private func loadTrendingFragrances() {
        Task {
            isLoadingTrending = true
            do {
                let trending = try await fragranceService.fetchTrendingFragrances(daysBack: 30, limit: 10)
                await MainActor.run {
                    trendingFragrances = trending
                    isLoadingTrending = false
                }
            } catch {
                await MainActor.run {
                    trendingFragrances = []
                    isLoadingTrending = false
                }
                // Silently fail - trending is not critical
                print("Failed to load trending fragrances: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Trending Fragrance Card

struct TrendingFragranceCard: View {
    let fragrance: Fragrance
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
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
            .frame(width: 140, height: 140)
            .cornerRadius(12)
            .clipped()
            
            // Fragrance info
            VStack(alignment: .leading, spacing: 4) {
                Text(fragrance.name)
                    .font(.headline)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Text(fragrance.brand)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    // Price tier
                    Text(fragrance.priceTierDisplay)
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.purple)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.purple.opacity(0.1))
                        .cornerRadius(4)
                    
                    // Rating
                    if let rating = fragrance.ratingValue {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 8))
                            Text(String(format: "%.1f", rating))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .frame(width: 140)
        .padding(8)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Fragrance Home Card

struct FragranceHomeCard: View {
    let fragrance: Fragrance
    let rank: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(Color.purple)
                    .frame(width: 36, height: 36)
                
                Text("\(rank)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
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
            .frame(width: 70, height: 70)
            .cornerRadius(12)
            .clipped()
            
            // Fragrance info
            VStack(alignment: .leading, spacing: 6) {
                Text(fragrance.name)
                    .font(.headline)
                    .lineLimit(1)
                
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
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
        .environmentObject(FragranceService())
}

