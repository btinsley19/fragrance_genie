import Foundation
import Supabase

/// Service for handling quiz submissions and recommendations
@MainActor
class QuizService: ObservableObject {
    @Published var currentQuiz: Quiz?
    @Published var recommendations: [Fragrance] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Pending quiz data for guest mode (before authentication)
    @Published var pendingQuiz: PendingQuiz?
    
    struct PendingQuiz: Codable {
        let feelings: [String]
        let scentFamilies: [String]
        let budgets: [Int]?
    }
    
    private let supabase = SupabaseManager.shared.client
    
    /// Submit a quiz and get recommendations
    func submitQuiz(feelings: [String], scentFamilies: [String], budgets: [Int]?) async throws -> [Fragrance] {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "QuizService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            // Create quiz record
            let quiz = Quiz(
                id: UUID(),
                userId: userId,
                feelings: feelings,
                scentFamilies: scentFamilies,
                budget: budgets,
                generatedImageUrl: nil,
                createdAt: Date()
            )
            
            // Insert quiz into database
            try await supabase
                .from("quizzes")
                .insert(quiz)
                .execute()
            
            self.currentQuiz = quiz
            
            // Call Edge Function for recommendations
            // Note: This will be implemented once the Edge Function is created
            // For now, we'll do a simple query-based recommendation
            let recommendations = try await getRecommendations(
                feelings: feelings,
                scentFamilies: scentFamilies,
                budgets: budgets
            )
            
            self.recommendations = recommendations
            return recommendations
            
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Get recommendations without authentication (for guest mode)
    /// Calculates recommendations but doesn't save to database
    func getRecommendationsWithoutAuth(feelings: [String], scentFamilies: [String], budgets: [Int]?) async throws -> [Fragrance] {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        // Store pending quiz data
        pendingQuiz = PendingQuiz(
            feelings: feelings,
            scentFamilies: scentFamilies,
            budgets: budgets
        )
        
        // Get recommendations (same logic as authenticated version)
        let recommendations = try await getRecommendations(
            feelings: feelings,
            scentFamilies: scentFamilies,
            budgets: budgets
        )
        
        self.recommendations = recommendations
        return recommendations
    }
    
    /// Save pending quiz after authentication
    func savePendingQuiz() async throws {
        guard let pending = pendingQuiz else {
            return // No pending quiz to save
        }
        
        // Save the quiz using the authenticated submitQuiz method
        _ = try await submitQuiz(
            feelings: pending.feelings,
            scentFamilies: pending.scentFamilies,
            budgets: pending.budgets
        )
        
        // Clear pending quiz
        pendingQuiz = nil
    }
    
    /// Get recommendations based on quiz answers
    /// Uses RecommendationMapper for scoring until Edge Function is ready
    /// Public method to reload recommendations from quiz data
    func getRecommendations(feelings: [String], scentFamilies: [String], budgets: [Int]?) async throws -> [Fragrance] {
        // Fetch all fragrances
        let allFragrances: [Fragrance] = try await supabase
            .from("fragrances")
            .select()
            .execute()
            .value
        
        // Convert string arrays to enums
        let feelingEnums = feelings.compactMap { QuizConfig.Feeling(rawValue: $0) }
        let familyEnums = scentFamilies.compactMap { QuizConfig.ScentFamily(rawValue: $0) }
        
        // Score each fragrance
        var scoredFragrances: [(fragrance: Fragrance, score: Double)] = allFragrances.map { fragrance in
            let score = RecommendationMapper.scoreFragrance(
                fragrance,
                feelings: feelingEnums,
                scentFamilies: familyEnums,
                budgets: budgets
            )
            return (fragrance, score)
        }
        
        // Sort by score (highest first) and take top 5
        scoredFragrances.sort { $0.score > $1.score }
        let top5 = Array(scoredFragrances.prefix(5))
        
        return top5.map { $0.fragrance }
    }
    
    /// Update quiz with generated image URL
    func updateQuizImageUrl(quizId: UUID, imageUrl: String) async throws {
        try await supabase
            .from("quizzes")
            .update(["generated_image_url": imageUrl])
            .eq("id", value: quizId)
            .execute()
    }
    
    /// Remove generated image URL from quiz (set to null)
    func removeQuizImageUrl(quizId: UUID) async throws {
        try await supabase
            .from("quizzes")
            .update(["generated_image_url": Optional<String>.none])
            .eq("id", value: quizId)
            .execute()
    }
    
    /// Get user's quiz history
    func fetchQuizHistory() async throws -> [Quiz] {
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "QuizService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            let quizzes: [Quiz] = try await supabase
                .from("quizzes")
                .select()
                .eq("user_id", value: userId)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            return quizzes
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Get user's latest quiz
    func fetchLatestQuiz() async throws -> Quiz? {
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "QuizService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            let quizzes: [Quiz] = try await supabase
                .from("quizzes")
                .select()
                .eq("user_id", value: userId)
                .order("created_at", ascending: false)
                .limit(1)
                .execute()
                .value
            
            return quizzes.first
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Call Edge Function for recommendations (when ready)
    // TODO: Fix Edge Function call format
    func getRecommendationsFromEdgeFunction(feelings: [String], scentFamilies: [String], budgets: [Int]?) async throws -> [Fragrance] {
        // Commented out until Edge Function is implemented
        /*
        let requestBody: [String: Any] = [
            "feelings": feelings,
            "scent_families": scentFamilies,
            "budget": budgets ?? []
        ]
        
        do {
            let response = try await supabase.functions.invoke(
                "get-recommendations",
                options: FunctionInvokeOptions(body: requestBody)
            )
            
            // Parse response
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let recommendations: [Fragrance] = try decoder.decode([Fragrance].self, from: response.data)
            
            return recommendations
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
        */
        return []
    }
}

