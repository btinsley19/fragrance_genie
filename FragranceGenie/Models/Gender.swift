import Foundation

/// Represents fragrance gender classification
enum Gender: String, Codable, CaseIterable {
    case unisex = "unisex"
    case male = "men"
    case female = "women"
    
    var display: String {
        switch self {
        case .unisex: return "Unisex"
        case .male: return "Men"
        case .female: return "Women"
        }
    }
}

