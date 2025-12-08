import Foundation
import Supabase
import UIKit

/// Service for handling file uploads to Supabase Storage
@MainActor
class StorageService {
    static let shared = StorageService()
    
    private let supabase = SupabaseManager.shared.client
    private let bucketName = "quiz-results" // Storage bucket name
    
    // Set this to true if your bucket is public, false if private
    // You can change this based on your Supabase bucket configuration
    var isPublicBucket: Bool {
        // TODO: Set this based on your bucket configuration
        // For private buckets (recommended): return false
        // For public buckets: return true
        return false // Default to private for security
    }
    
    private init() {}
    
    /// Upload a quiz result image to Supabase Storage
    /// - Parameters:
    ///   - image: The UIImage to upload
    ///   - quizId: The UUID of the quiz
    /// - Returns: The file path (for private buckets) or public URL (for public buckets)
    func uploadQuizResultImage(image: UIImage, quizId: UUID) async throws -> String {
        // Convert UIImage to JPEG data
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw NSError(domain: "StorageService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Failed to convert image to JPEG"])
        }
        
        // Create file path: quiz-results/{userId}/{quizId}.jpg
        let userId: UUID
        do {
            let session = try await supabase.auth.session
            userId = session.user.id
        } catch {
            throw NSError(domain: "StorageService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }
        
        let fileName = "\(userId.uuidString)/\(quizId.uuidString).jpg"
        
        do {
            // Upload to Supabase Storage
            // Note: The Supabase Swift SDK storage API may vary - adjust if needed
            try await supabase.storage
                .from(bucketName)
                .upload(
                    path: fileName,
                    file: imageData,
                    options: FileOptions(
                        contentType: "image/jpeg",
                        upsert: true // Replace if exists
                    )
                )
            
            // Store the file path in the database (not a URL)
            // This allows us to generate URLs on-demand based on bucket type
            // For public buckets: We can generate public URLs when needed
            // For private buckets: We can generate signed URLs when needed
            // 
            // Return the file path - the ProfileView will generate the appropriate URL when loading
            return fileName
        } catch {
            print("Storage upload error: \(error)")
            // If the API is different, we might need to adjust the upload method
            // Common alternatives:
            // - supabase.storage.from(bucketName).upload(path: fileName, file: imageData)
            // - Check Supabase Swift SDK documentation for exact API
            throw error
        }
    }
    
    /// Get a URL for a stored file (handles both public and private buckets)
    /// - Parameter filePath: The file path stored in the database
    /// - Returns: A URL that can be used to access the file
    func getFileURL(filePath: String, isPublicBucket: Bool? = nil) async throws -> URL {
        let bucketIsPublic = isPublicBucket ?? self.isPublicBucket
        if bucketIsPublic {
            // For public buckets, return public URL
            return try supabase.storage
                .from(bucketName)
                .getPublicURL(path: filePath)
        } else {
            // For private buckets, generate signed URL
            // IMPORTANT: Only the URL expires, NOT the image file!
            // The image stays in storage permanently. We generate fresh signed URLs
            // on-demand each time the image is loaded, so expiry doesn't matter.
            // Expiry time: 24 hours (86400 seconds) - can be increased if needed
            return try await supabase.storage
                .from(bucketName)
                .createSignedURL(path: filePath, expiresIn: 86400) // 24 hours
        }
    }
    
    /// Download an image from Supabase Storage
    /// - Parameter filePath: The file path (for new format) or URL string (for legacy format)
    /// - Returns: The UIImage if successful
    /// 
    /// Note: For private buckets, this generates a fresh signed URL each time it's called.
    /// The image file itself is never deleted - only the URL expires, and we generate new ones on-demand.
    func downloadImage(from filePathOrUrl: String) async throws -> UIImage? {
        print("📥 StorageService: downloadImage called with: \(filePathOrUrl)")
        
        // Check if it's already a URL (legacy format or public bucket)
        if filePathOrUrl.hasPrefix("http://") || filePathOrUrl.hasPrefix("https://") {
            print("🌐 StorageService: Detected HTTP/HTTPS URL, downloading directly...")
            guard let url = URL(string: filePathOrUrl) else {
                print("❌ StorageService: Invalid URL format")
                return nil
            }
            do {
                let (data, response) = try await URLSession.shared.data(from: url)
                if let httpResponse = response as? HTTPURLResponse {
                    print("📡 StorageService: HTTP response status: \(httpResponse.statusCode)")
                    if httpResponse.statusCode != 200 {
                        print("❌ StorageService: HTTP error: \(httpResponse.statusCode)")
                        return nil
                    }
                }
                guard let image = UIImage(data: data) else {
                    print("❌ StorageService: Failed to create UIImage from data")
                    return nil
                }
                print("✅ StorageService: Successfully downloaded image from URL")
                return image
            } catch {
                print("❌ StorageService: Error downloading from URL: \(error)")
                throw error
            }
        }
        
        // It's a file path - generate a fresh signed URL (for private buckets) or public URL (for public buckets)
        // This ensures we always have a valid URL, even if previous signed URLs expired
        print("📁 StorageService: Detected file path, generating URL...")
        do {
            let url = try await getFileURL(filePath: filePathOrUrl)
            print("🔗 StorageService: Generated URL: \(url.absoluteString)")
            let (data, response) = try await URLSession.shared.data(from: url)
            if let httpResponse = response as? HTTPURLResponse {
                print("📡 StorageService: HTTP response status: \(httpResponse.statusCode)")
                if httpResponse.statusCode != 200 {
                    print("❌ StorageService: HTTP error: \(httpResponse.statusCode)")
                    return nil
                }
            }
            guard let image = UIImage(data: data) else {
                print("❌ StorageService: Failed to create UIImage from data")
                return nil
            }
            print("✅ StorageService: Successfully downloaded image from file path")
            return image
        } catch {
            print("❌ StorageService: Error generating URL or downloading: \(error)")
            throw error
        }
    }
    
    /// Delete a quiz result image from Supabase Storage
    /// - Parameter filePath: The file path stored in the database (format: {userId}/{quizId}.jpg)
    func deleteQuizResultImage(filePath: String) async throws {
        do {
            try await supabase.storage
                .from(bucketName)
                .remove(paths: [filePath])
        } catch {
            print("Storage delete error: \(error)")
            throw error
        }
    }
}

