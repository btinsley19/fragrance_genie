import Foundation

/// Configuration for quiz structure and mappings
struct QuizConfig {
    
    // MARK: - Feelings
    
    /// Available feelings users can select
    enum Feeling: String, CaseIterable, Codable {
        case bold = "bold"
        case sensual = "sensual"
        case mysterious = "mysterious"
        case clean = "clean"
        case fresh = "fresh"
        case warm = "warm"
        case elegant = "elegant"
        case playful = "playful"
        case sophisticated = "sophisticated"
        case energetic = "energetic"
        case calming = "calming"
        case romantic = "romantic"
        
        var displayName: String {
            switch self {
            case .bold: return "Bold"
            case .sensual: return "Sensual"
            case .mysterious: return "Mysterious"
            case .clean: return "Clean"
            case .fresh: return "Fresh"
            case .warm: return "Warm"
            case .elegant: return "Elegant"
            case .playful: return "Playful"
            case .sophisticated: return "Sophisticated"
            case .energetic: return "Energetic"
            case .calming: return "Calming"
            case .romantic: return "Romantic"
            }
        }
        
        /// Maps feelings to weighted accords
        var accordWeights: [String: Double] {
            switch self {
            case .bold:
                return ["woody": 0.3, "warm spicy": 0.25, "amber": 0.2, "leather": 0.15, "oud": 0.1]
            case .sensual:
                return ["musky": 0.3, "warm spicy": 0.25, "amber": 0.2, "vanilla": 0.15, "floral": 0.1]
            case .mysterious:
                return ["oud": 0.3, "leather": 0.25, "amber": 0.2, "woody": 0.15, "warm spicy": 0.1]
            case .clean:
                return ["fresh": 0.3, "citrus": 0.25, "aquatic": 0.2, "ozonic": 0.15, "green": 0.1]
            case .fresh:
                return ["citrus": 0.3, "fresh": 0.25, "aquatic": 0.2, "green": 0.15, "ozonic": 0.1]
            case .warm:
                return ["warm spicy": 0.3, "amber": 0.25, "vanilla": 0.2, "woody": 0.15, "sweet": 0.1]
            case .elegant:
                return ["white floral": 0.3, "floral": 0.25, "powdery": 0.2, "rose": 0.15, "aromatic": 0.1]
            case .playful:
                return ["fruity": 0.3, "sweet": 0.25, "citrus": 0.2, "fresh": 0.15, "tropical": 0.1]
            case .sophisticated:
                return ["woody": 0.25, "aromatic": 0.25, "amber": 0.2, "leather": 0.15, "warm spicy": 0.15]
            case .energetic:
                return ["citrus": 0.3, "fresh spicy": 0.25, "fruity": 0.2, "green": 0.15, "fresh": 0.1]
            case .calming:
                return ["fresh": 0.3, "green": 0.25, "aquatic": 0.2, "ozonic": 0.15, "citrus": 0.1]
            case .romantic:
                return ["floral": 0.3, "rose": 0.25, "white floral": 0.2, "sweet": 0.15, "powdery": 0.1]
            }
        }
    }
    
    // MARK: - Scent Families
    
    /// Available scent families users can select
    enum ScentFamily: String, CaseIterable, Codable {
        case citrus = "citrus"
        case woody = "woody"
        case floral = "floral"
        case sweet = "sweet"
        case fresh = "fresh"
        case spicy = "spicy"
        case oriental = "oriental"
        case aquatic = "aquatic"
        case gourmand = "gourmand"
        case aromatic = "aromatic"
        
        var displayName: String {
            switch self {
            case .citrus: return "Citrus"
            case .woody: return "Woody"
            case .floral: return "Floral"
            case .sweet: return "Sweet"
            case .fresh: return "Fresh"
            case .spicy: return "Spicy"
            case .oriental: return "Oriental"
            case .aquatic: return "Aquatic"
            case .gourmand: return "Gourmand"
            case .aromatic: return "Aromatic"
            }
        }
        
        /// Maps scent families to accords
        var accords: [String] {
            switch self {
            case .citrus:
                return ["citrus", "fresh", "fresh spicy"]
            case .woody:
                return ["woody", "amber", "warm spicy"]
            case .floral:
                return ["floral", "white floral", "rose"]
            case .sweet:
                return ["sweet", "vanilla", "powdery"]
            case .fresh:
                return ["fresh", "citrus", "green", "aquatic"]
            case .spicy:
                return ["warm spicy", "fresh spicy", "cinnamon"]
            case .oriental:
                return ["amber", "warm spicy", "oud", "vanilla"]
            case .aquatic:
                return ["aquatic", "ozonic", "marine", "fresh"]
            case .gourmand:
                return ["sweet", "vanilla", "coffee", "powdery"]
            case .aromatic:
                return ["aromatic", "fresh spicy", "herbal", "green"]
            }
        }
        
        /// Maps scent families to common notes (for keyword matching)
        var noteKeywords: [String] {
            switch self {
            case .citrus:
                return ["bergamot", "lemon", "orange", "grapefruit", "yuzu", "lime", "citrus"]
            case .woody:
                return ["sandalwood", "cedar", "vetiver", "oakmoss", "patchouli", "woody"]
            case .floral:
                return ["rose", "jasmine", "lily", "neroli", "orange blossom", "violet", "floral"]
            case .sweet:
                return ["vanilla", "tonka bean", "honey", "caramel", "sugar", "sweet"]
            case .fresh:
                return ["mint", "green", "aquatic", "ozonic", "fresh"]
            case .spicy:
                return ["cinnamon", "cardamom", "pepper", "saffron", "spice", "spicy"]
            case .oriental:
                return ["amber", "oud", "incense", "resin", "oriental"]
            case .aquatic:
                return ["water", "marine", "ozonic", "aquatic", "sea"]
            case .gourmand:
                return ["coffee", "chocolate", "vanilla", "caramel", "gourmand"]
            case .aromatic:
                return ["lavender", "sage", "herbal", "aromatic", "green"]
            }
        }
    }
    
    // MARK: - Budget Tiers
    
    enum Budget: Int, CaseIterable, Codable {
        case budget = 1      // $
        case midRange = 2    // $$
        case luxury = 3     // $$$
        
        var displayName: String {
            switch self {
            case .budget: return "Budget ($)"
            case .midRange: return "Mid-Range ($$)"
            case .luxury: return "Luxury ($$$)"
            }
        }
        
        var symbol: String {
            switch self {
            case .budget: return "$"
            case .midRange: return "$$"
            case .luxury: return "$$$"
            }
        }
    }
}

