import Foundation

/// Represents a user's quiz submission
struct Quiz: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let feelings: [String] // Array of selected feelings
    let scentFamilies: [String] // Array of selected scent families
    let budget: [Int]? // Array of budget tiers: 1 = $, 2 = $$, 3 = $$$ (optional)
    let generatedImageUrl: String? // URL to shareable results image
    let createdAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case feelings
        case scentFamilies = "scent_families"
        case budget
        case generatedImageUrl = "generated_image_url"
        case createdAt = "created_at"
    }
}

// MARK: - Budget Helpers
extension Quiz {
    /// Returns budget as display string ($, $$, $$$)
    var budgetDisplay: String {
        guard let budgets = budget, !budgets.isEmpty else {
            return "Any"
        }
        
        let symbols = budgets.sorted().map { tier in
            switch tier {
            case 1: return "$"
            case 2: return "$$"
            case 3: return "$$$"
            default: return "$"
            }
        }
        
        return symbols.joined(separator: ", ")
    }
}

