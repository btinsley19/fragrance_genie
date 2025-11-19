import Foundation

/// Represents a fragrance in the database
struct Fragrance: Codable, Identifiable, Equatable {
    let id: UUID
    let name: String
    let brand: String
    let priceTier: Int // 1 = $, 2 = $$, 3 = $$$
    let imageUrl: String
    let purchaseUrl: String?
    let ratingValue: Double?
    let topNotes: [String]
    let middleNotes: [String]
    let baseNotes: [String]
    let accord1: String?
    let accord2: String?
    let accord3: String?
    let accord4: String?
    let accord5: String?
    let description: String?
    let gender: String? // e.g., "unisex", "male", "female"
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case brand
        case priceTier = "price_tier"
        case imageUrl = "image_url"
        case purchaseUrl = "purchase_url"
        case ratingValue = "rating_value"
        case topNotes = "top_notes"
        case middleNotes = "middle_notes"
        case baseNotes = "base_notes"
        case accord1
        case accord2
        case accord3
        case accord4
        case accord5
        case description
        case gender
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Price Tier Helpers
extension Fragrance {
    /// Returns price tier as display string ($, $$, $$$)
    var priceTierDisplay: String {
        switch priceTier {
        case 1: return "$"
        case 2: return "$$"
        case 3: return "$$$"
        default: return "$"
        }
    }
    
    /// Returns all accords as an array (excluding nil values)
    var accords: [String] {
        [accord1, accord2, accord3, accord4, accord5]
            .compactMap { $0 }
    }
    
    /// Returns all notes combined
    var allNotes: [String] {
        topNotes + middleNotes + baseNotes
    }
}

