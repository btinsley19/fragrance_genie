import Foundation

/// Represents a price tier (1 = $, 2 = $$, 3 = $$$)
enum PriceTier: Int, Codable, CaseIterable {
    case budget = 1      // $
    case midRange = 2    // $$
    case luxury = 3      // $$$
    
    var display: String {
        switch self {
        case .budget: return "$"
        case .midRange: return "$$"
        case .luxury: return "$$$"
        }
    }
    
    var description: String {
        switch self {
        case .budget: return "Budget"
        case .midRange: return "Mid-Range"
        case .luxury: return "Luxury"
        }
    }
}

