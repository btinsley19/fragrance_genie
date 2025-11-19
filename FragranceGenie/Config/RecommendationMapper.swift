import Foundation

/// Maps quiz answers to fragrance scoring weights
struct RecommendationMapper {
    
    /// Calculate accord weights from quiz answers
    static func calculateAccordWeights(
        feelings: [QuizConfig.Feeling],
        scentFamilies: [QuizConfig.ScentFamily]
    ) -> [String: Double] {
        var accordWeights: [String: Double] = [:]
        
        // Add weights from feelings
        for feeling in feelings {
            let weights = feeling.accordWeights
            for (accord, weight) in weights {
                accordWeights[accord, default: 0.0] += weight
            }
        }
        
        // Add weights from scent families
        for family in scentFamilies {
            let accords = family.accords
            let weightPerAccord = 1.0 / Double(accords.count)
            for accord in accords {
                accordWeights[accord, default: 0.0] += weightPerAccord * 0.5 // Scent families weighted less
            }
        }
        
        // Normalize weights
        let total = accordWeights.values.reduce(0, +)
        if total > 0 {
            for (accord, weight) in accordWeights {
                accordWeights[accord] = weight / total
            }
        }
        
        return accordWeights
    }
    
    /// Get note keywords from scent families for matching
    static func getNoteKeywords(scentFamilies: [QuizConfig.ScentFamily]) -> [String] {
        var keywords: Set<String> = []
        for family in scentFamilies {
            keywords.formUnion(family.noteKeywords)
        }
        return Array(keywords)
    }
    
    /// Score a fragrance based on quiz answers
    static func scoreFragrance(
        _ fragrance: Fragrance,
        feelings: [QuizConfig.Feeling],
        scentFamilies: [QuizConfig.ScentFamily],
        budgets: [Int]?
    ) -> Double {
        var score: Double = 0.0
        
        // Calculate accord weights
        let accordWeights = calculateAccordWeights(feelings: feelings, scentFamilies: scentFamilies)
        
        // Score based on accord overlap
        let fragranceAccords = fragrance.accords
        for accord in fragranceAccords {
            if let weight = accordWeights[accord.lowercased()] {
                score += weight * 0.4 // 40% weight for accord matching
            }
        }
        
        // Score based on note overlap
        let noteKeywords = getNoteKeywords(scentFamilies: scentFamilies)
        let fragranceNotes = fragrance.allNotes.map { $0.lowercased() }
        var noteMatches = 0
        for keyword in noteKeywords {
            for note in fragranceNotes {
                if note.contains(keyword) || keyword.contains(note) {
                    noteMatches += 1
                    break
                }
            }
        }
        if !noteKeywords.isEmpty {
            score += (Double(noteMatches) / Double(noteKeywords.count)) * 0.3 // 30% weight for note matching
        }
        
        // Score based on budget match
        if let budgets = budgets, !budgets.isEmpty {
            if budgets.contains(fragrance.priceTier) {
                score += 0.2 // 20% weight for exact budget match
            } else {
                // Check if any selected budget is adjacent (within 1 tier)
                let isAdjacent = budgets.contains { abs($0 - fragrance.priceTier) == 1 }
                if isAdjacent {
                    score += 0.1 // 10% weight for adjacent budget tier
                }
            }
        }
        // If no budget selected, don't penalize (budget score = 0)
        
        // Optional: boost for higher ratings
        if let rating = fragrance.ratingValue {
            score += (rating / 5.0) * 0.1 // 10% weight for rating (normalized to 5.0)
        }
        
        return score
    }
}

