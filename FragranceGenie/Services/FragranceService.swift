import Foundation
import Supabase

/// Service for fetching and managing fragrances
@MainActor
class FragranceService: ObservableObject {
    @Published var fragrances: [Fragrance] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabase = SupabaseManager.shared.client
    
    /// Fetch all fragrances
    func fetchAllFragrances() async throws {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .order("name")
                .execute()
                .value
            
            self.fragrances = fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Fetch a single fragrance by ID
    func fetchFragrance(id: UUID) async throws -> Fragrance {
        do {
            let fragrance: Fragrance = try await supabase
                .from("fragrances")
                .select()
                .eq("id", value: id)
                .single()
                .execute()
                .value
            
            return fragrance
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Search fragrances by name or brand
    func searchFragrances(query: String) async throws -> [Fragrance] {
        do {
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .or("name.ilike.%\(query)%,brand.ilike.%\(query)%")
                .execute()
                .value
            
            return fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Comprehensive search and filter fragrances
    /// - Parameters:
    ///   - query: Search text (searches in name, brand, notes, accords)
    ///   - priceTiers: Optional array of price tiers to filter (1, 2, 3)
    ///   - genders: Optional array of genders to filter
    ///   - accords: Optional array of accords to filter
    ///   - scentFamilies: Optional array of scent families to filter (maps to accords)
    /// - Returns: Filtered and searched fragrances
    func searchAndFilterFragrances(
        query: String? = nil,
        priceTiers: [Int]? = nil,
        genders: [String]? = nil,
        accords: [String]? = nil,
        scentFamilies: [String]? = nil
    ) async throws -> [Fragrance] {
        do {
            // Start with all fragrances
            var queryBuilder = supabase
                .from("fragrances")
                .select()
            
            // Apply price tier filter if provided
            if let priceTiers = priceTiers, !priceTiers.isEmpty {
                queryBuilder = queryBuilder.in("price_tier", values: priceTiers)
            }
            
            // Apply gender filter if provided
            if let genders = genders, !genders.isEmpty {
                queryBuilder = queryBuilder.in("gender", values: genders)
            }
            
            // Fetch fragrances
            var fragrances: [Fragrance] = try await queryBuilder
                .execute()
                .value
            
            // Client-side filtering for accords, scent families, and search query
            // (This is acceptable for ~50 fragrances, for larger datasets would need backend solution)
            
            // Filter by accords
            if let accords = accords, !accords.isEmpty {
                fragrances = fragrances.filter { fragrance in
                    let fragranceAccords = fragrance.accords
                    return accords.contains { accord in
                        fragranceAccords.contains { $0.lowercased() == accord.lowercased() }
                    }
                }
            }
            
            // Filter by scent families (maps to accords)
            if let scentFamilies = scentFamilies, !scentFamilies.isEmpty {
                let scentFamilyAccords = scentFamilies.flatMap { familyName -> [String] in
                    if let family = QuizConfig.ScentFamily(rawValue: familyName) {
                        return family.accords
                    }
                    return []
                }
                
                if !scentFamilyAccords.isEmpty {
                    fragrances = fragrances.filter { fragrance in
                        let fragranceAccords = fragrance.accords.map { $0.lowercased() }
                        return scentFamilyAccords.contains { accord in
                            fragranceAccords.contains(accord.lowercased())
                        }
                    }
                }
            }
            
            // Apply search query (searches in name, brand, notes, accords)
            if let query = query, !query.isEmpty {
                let lowerQuery = query.lowercased()
                fragrances = fragrances.filter { fragrance in
                    // Search in name
                    if fragrance.name.lowercased().contains(lowerQuery) {
                        return true
                    }
                    // Search in brand
                    if fragrance.brand.lowercased().contains(lowerQuery) {
                        return true
                    }
                    // Search in notes
                    let allNotes = fragrance.allNotes.map { $0.lowercased() }
                    if allNotes.contains(where: { $0.contains(lowerQuery) }) {
                        return true
                    }
                    // Search in accords
                    let fragranceAccords = fragrance.accords.map { $0.lowercased() }
                    if fragranceAccords.contains(where: { $0.contains(lowerQuery) }) {
                        return true
                    }
                    return false
                }
            }
            
            return fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Filter fragrances by price tier
    func filterByPriceTier(_ tier: Int) async throws -> [Fragrance] {
        do {
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .eq("price_tier", value: tier)
                .execute()
                .value
            
            return fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Filter fragrances by gender
    func filterByGender(_ gender: String) async throws -> [Fragrance] {
        do {
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .eq("gender", value: gender)
                .execute()
                .value
            
            return fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Filter fragrances by accord
    func filterByAccord(_ accord: String) async throws -> [Fragrance] {
        do {
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .or("accord1.eq.\(accord),accord2.eq.\(accord),accord3.eq.\(accord),accord4.eq.\(accord),accord5.eq.\(accord)")
                .execute()
                .value
            
            return fragrances
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Get trending fragrances
    /// Returns full Fragrance objects sorted by popularity (most saved/viewed)
    func fetchTrendingFragrances(daysBack: Int = 30, limit: Int = 10) async throws -> [Fragrance] {
        do {
            // Encode parameters as JSON and decode to Any for RPC call
            struct TrendingParams: Codable {
                let days_back: Int
                let limit_count: Int
                let action_types: [String]
            }
            
            let paramsStruct = TrendingParams(
                days_back: daysBack,
                limit_count: limit,
                action_types: ["viewed", "saved"]
            )
            
            // Use JSONEncoder to encode the struct, then decode to a dictionary
            // This ensures proper encoding of all types including arrays
            let encoder = JSONEncoder()
            let jsonData = try encoder.encode(paramsStruct)
            let jsonDict = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
            
            guard let paramsDict = jsonDict else {
                throw NSError(domain: "FragranceService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to encode RPC parameters"])
            }
            
            // The Supabase SDK needs the params to be Encodable, so we'll pass the struct directly
            // But if that doesn't work, we can try using the encoded data directly
            let result = try await supabase
                .rpc("get_trending_fragrances", params: paramsStruct)
                .execute()
            
            // Decode the trending fragrances
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let trending: [TrendingFragrance] = try decoder.decode([TrendingFragrance].self, from: result.data)
            
            // If no trending fragrances, return empty array
            guard !trending.isEmpty else {
                return []
            }
            
            // Fetch full Fragrance objects for the trending IDs
            let trendingIds = trending.map { $0.fragranceId }
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .in("id", values: trendingIds)
                .execute()
                .value
            
            // Sort fragrances by action count (maintain order from trending query)
            let fragranceMap = Dictionary(uniqueKeysWithValues: fragrances.map { ($0.id, $0) })
            let trendingMap = Dictionary(uniqueKeysWithValues: trending.map { ($0.fragranceId, $0.actionCount) })
            
            // Return fragrances in the order they appear in trending (sorted by action count)
            return trending.compactMap { trendingItem in
                fragranceMap[trendingItem.fragranceId]
            }
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Track a user action (view, save, etc.)
    func trackAction(fragranceId: UUID, action: ActionType) async throws {
        let userId: UUID
        do {
            let session = try await SupabaseManager.shared.client.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "FragranceService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let userAction = UserAction(
            id: UUID(),
            userId: userId,
            fragranceId: fragranceId,
            action: action,
            createdAt: Date()
        )
        
        try await supabase
            .from("user_actions")
            .insert(userAction)
            .execute()
    }
}

