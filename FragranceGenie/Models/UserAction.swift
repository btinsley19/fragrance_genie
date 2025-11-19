import Foundation

/// Represents a user action (viewed, saved, quiz_completed)
struct UserAction: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let fragranceId: UUID
    let action: ActionType
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fragranceId = "fragrance_id"
        case action
        case createdAt = "created_at"
    }
}

// MARK: - Action Type Enum
enum ActionType: String, Codable {
    case viewed = "viewed"
    case saved = "saved"
    case quizCompleted = "quiz_completed"
}

