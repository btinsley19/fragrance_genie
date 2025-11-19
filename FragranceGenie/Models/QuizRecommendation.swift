import Foundation

/// Represents a fragrance recommendation returned from the quiz
/// This is essentially a Fragrance with an optional score
struct QuizRecommendation: Codable, Identifiable {
    let fragrance: Fragrance
    let score: Double? // Optional recommendation score
    
    var id: UUID { fragrance.id }
}

