import Foundation

/// Represents a saved/bookmarked fragrance for a user
struct UserSavedFragrance: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let fragranceId: UUID
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fragranceId = "fragrance_id"
        case createdAt = "created_at"
    }
}

