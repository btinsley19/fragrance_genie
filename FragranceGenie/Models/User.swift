import Foundation

/// Represents a user profile (additional data beyond Supabase Auth)
/// Note: Supabase Auth handles authentication, this is for additional profile data
struct User: Codable, Identifiable {
    let id: UUID
    let email: String
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case createdAt = "created_at"
    }
}

