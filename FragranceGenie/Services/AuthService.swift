import Foundation
import Supabase

/// Service for handling authentication
@MainActor
class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let supabase = SupabaseManager.shared.client
    
    init() {
        checkAuthStatus()
    }
    
    /// Check if user is currently authenticated
    func checkAuthStatus() {
        Task {
            do {
                let session = try await supabase.auth.session
                await loadUserProfile(userId: session.user.id)
                isAuthenticated = true
            } catch {
                print("Error checking auth status: \(error)")
                isAuthenticated = false
                currentUser = nil
            }
        }
    }
    
    /// Sign up a new user
    func signUp(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        // Trim whitespace from email
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Basic email validation
        guard !trimmedEmail.isEmpty else {
            errorMessage = "Email cannot be empty"
            throw NSError(domain: "AuthService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Email cannot be empty"])
        }
        
        do {
            let response = try await supabase.auth.signUp(
                email: trimmedEmail,
                password: password
            )
            
            // Create user profile in public.users table using database function
            // The function uses SECURITY DEFINER to bypass RLS
            try await createUserProfile(userId: response.user.id, email: trimmedEmail)
            await loadUserProfile(userId: response.user.id)
            isAuthenticated = true
        } catch {
            // Parse Supabase error for better user feedback
            let errorString = error.localizedDescription
            print("Sign up error: \(errorString)") // Debug logging
            
            if errorString.contains("already registered") || errorString.contains("already exists") {
                errorMessage = "An account with this email already exists. Please sign in instead."
            } else if errorString.contains("invalid email") || errorString.contains("email format") || errorString.contains("Email format") {
                errorMessage = "Please enter a valid email address"
            } else if errorString.contains("Password") && errorString.contains("weak") {
                errorMessage = "Password is too weak. Please choose a stronger password."
            } else {
                // Show the actual error for debugging, but make it user-friendly
                errorMessage = "Sign up failed: \(errorString)"
            }
            throw error
        }
    }
    
    /// Sign in an existing user
    func signIn(email: String, password: String) async throws {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        // Trim whitespace from email
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            let response = try await supabase.auth.signIn(
                email: trimmedEmail,
                password: password
            )
            
            await loadUserProfile(userId: response.user.id)
            isAuthenticated = true
        } catch {
            // Parse Supabase error for better user feedback
            let errorString = error.localizedDescription
            if errorString.contains("Invalid login credentials") || errorString.contains("invalid") {
                errorMessage = "Invalid email or password. Please try again."
            } else {
                errorMessage = errorString
            }
            throw error
        }
    }
    
    /// Sign out the current user
    func signOut() async throws {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            try await supabase.auth.signOut()
            currentUser = nil
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Load user profile from database
    private func loadUserProfile(userId: UUID) async {
        do {
            let user: User = try await supabase
                .from("users")
                .select()
                .eq("id", value: userId)
                .single()
                .execute()
                .value
            
            currentUser = user
        } catch {
            print("Error loading user profile: \(error)")
            // User might not have a profile yet, that's okay
        }
    }
    
    /// Create user profile in public.users table
    /// Uses a database function to bypass RLS during sign-up
    private func createUserProfile(userId: UUID, email: String) async throws {
        // Try using the database function first (bypasses RLS)
        do {
            try await supabase
                .rpc("create_user_profile", params: [
                    "user_id": userId.uuidString,
                    "user_email": email
                ])
                .execute()
        } catch {
            // Fallback: Try direct insert (might work if session is established)
            // This is a fallback in case the RPC call format is wrong
            let userProfile = User(
                id: userId,
                email: email,
                createdAt: Date()
            )
            
            try await supabase
                .from("users")
                .insert(userProfile)
                .execute()
        }
    }
    
    /// Get current user ID
    var currentUserId: UUID? {
        get async {
            do {
                let session = try await supabase.auth.session
                return session.user.id
            } catch {
                return nil
            }
        }
    }
}

