import Foundation
import Supabase

/// Service for managing saved/bookmarked fragrances
@MainActor
class SavedFragranceService: ObservableObject {
    @Published var savedFragrances: [Fragrance] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabase = SupabaseManager.shared.client
    
    /// Fetch all saved fragrances for current user
    func fetchSavedFragrances() async throws {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "SavedFragranceService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            // First get the saved fragrance IDs
            let saved: [UserSavedFragrance] = try await supabase
                .from("user_saved_fragrances")
                .select()
                .eq("user_id", value: userId)
                .order("created_at", ascending: false)
                .execute()
                .value
            
            // Then fetch the actual fragrance data
            let fragranceIds = saved.map { $0.fragranceId }
            
            if fragranceIds.isEmpty {
                self.savedFragrances = []
                return
            }
            
            let fragrances: [Fragrance] = try await supabase
                .from("fragrances")
                .select()
                .in("id", values: fragranceIds)
                .execute()
                .value
            
            // Maintain the order from saved list
            let fragranceDict = Dictionary(uniqueKeysWithValues: fragrances.map { ($0.id, $0) })
            self.savedFragrances = saved.compactMap { fragranceDict[$0.fragranceId] }
            
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Save a fragrance
    func saveFragrance(_ fragrance: Fragrance) async throws {
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "SavedFragranceService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            let savedFragrance = UserSavedFragrance(
                id: UUID(),
                userId: userId,
                fragranceId: fragrance.id,
                createdAt: Date()
            )
            
            try await supabase
                .from("user_saved_fragrances")
                .insert(savedFragrance)
                .execute()
            
            // Track action
            let fragranceService = FragranceService()
            try await fragranceService.trackAction(fragranceId: fragrance.id, action: .saved)
            
            // Refresh saved list
            try await fetchSavedFragrances()
            
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Unsave a fragrance
    func unsaveFragrance(_ fragrance: Fragrance) async throws {
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "SavedFragranceService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        do {
            try await supabase
                .from("user_saved_fragrances")
                .delete()
                .eq("user_id", value: userId)
                .eq("fragrance_id", value: fragrance.id)
                .execute()
            
            // Refresh saved list
            try await fetchSavedFragrances()
            
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Check if a fragrance is saved
    func isSaved(_ fragrance: Fragrance) async -> Bool {
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            return false
        }
        
        do {
            let saved: [UserSavedFragrance] = try await supabase
                .from("user_saved_fragrances")
                .select()
                .eq("user_id", value: userId)
                .eq("fragrance_id", value: fragrance.id)
                .limit(1)
                .execute()
                .value
            
            return !saved.isEmpty
        } catch {
            return false
        }
    }
}

