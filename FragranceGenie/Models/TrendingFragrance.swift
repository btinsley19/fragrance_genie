import Foundation

/// Response from the get_trending_fragrances database function
struct TrendingFragrance: Codable, Identifiable {
    let fragranceId: UUID
    let fragranceName: String
    let fragranceBrand: String
    let actionCount: Int64
    let fragranceImageUrl: String
    
    var id: UUID { fragranceId }
    
    enum CodingKeys: String, CodingKey {
        case fragranceId = "fragrance_id"
        case fragranceName = "fragrance_name"
        case fragranceBrand = "fragrance_brand"
        case actionCount = "action_count"
        case fragranceImageUrl = "fragrance_image_url"
    }
}

