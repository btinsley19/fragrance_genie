import SwiftUI
import UIKit

struct QuizResultsView: View {
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) var dismiss
    var onDismiss: (() -> Void)? = nil
    
    @State private var isGeneratingImage = false
    @State private var showPreview = false
    @State private var showShareSheet = false
    @State private var shareImage: UIImage?
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var showSignUp = false
    @State private var showSignIn = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.appMaroon(opacity: 0.05), Color.gray.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(spacing: 12) {
                            Text("Your Perfect Matches")
                                .font(.appLargeTitle)
                                .multilineTextAlignment(.center)
                            
                            Text("Based on your preferences, here are your top 5 fragrance recommendations")
                                .font(.appSubheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.top, 32)
                        
                        // Recommendations
                        if quizService.recommendations.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 50))
                                    .foregroundColor(.appMaroon)
                                
                                Text("No recommendations found")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 60)
                        } else {
                            VStack(spacing: 20) {
                                ForEach(Array(quizService.recommendations.enumerated()), id: \.element.id) { index, fragrance in
                                    NavigationLink(destination: FragranceDetailView(fragrance: fragrance)) {
                                        FragranceRecommendationCard(
                                            fragrance: fragrance,
                                            rank: index + 1
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Action buttons
                        VStack(spacing: 12) {
                            // Show signup prompt for guests
                            if !authService.isAuthenticated {
                                VStack(spacing: 16) {
                                    VStack(spacing: 8) {
                                        Image(systemName: "lock.fill")
                                            .font(.title)
                                            .foregroundColor(.appMaroon)
                                        
                                        Text("Create an account to save your results")
                                            .font(.headline)
                                            .multilineTextAlignment(.center)
                                        
                                        Text("Sign up to save your quiz results and access them anytime")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                    }
                                    .padding()
                                    .background(Color.appMaroon.opacity(0.1))
                                    .cornerRadius(12)
                                    
                                    Button(action: {
                                        showSignUp = true
                                    }) {
                                        Text("Sign Up to Save Results")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(Color.appMaroon)
                                            .cornerRadius(12)
                                    }
                                    
                                    Button(action: {
                                        showSignIn = true
                                    }) {
                                        Text("Log In if you already have account")
                                            .font(.subheadline)
                                            .foregroundColor(.appMaroon)
                                    }
                                }
                                .padding(.horizontal, 20)
                            } else {
                                // Authenticated users see normal buttons
                                Button(action: {
                                    generateAndShareImage()
                                }) {
                                    HStack {
                                        if isGeneratingImage {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Image(systemName: "square.and.arrow.up")
                                        }
                                        Text(isGeneratingImage ? "Generating..." : "Share Results")
                                    }
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(isGeneratingImage ? Color.appMaroon.opacity(0.7) : Color.appMaroon)
                                    .cornerRadius(12)
                                }
                                .disabled(isGeneratingImage)
                                
                                Button(action: {
                                    if let onDismiss = onDismiss {
                                        onDismiss()
                                    } else {
                                        dismiss()
                                    }
                                }) {
                                    Text("Done")
                                        .font(.headline)
                                        .foregroundColor(.appMaroon)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.appMaroon.opacity(0.1))
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationTitle("Results")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showPreview) {
            if let shareImage = shareImage {
                ImagePreviewSheet(
                    image: shareImage,
                    onShare: {
                        showPreview = false
                        showShareSheet = true
                    },
                    onDismiss: {
                        showPreview = false
                    }
                )
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let shareImage = shareImage {
                ShareSheet(activityItems: [shareImage])
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView(onSignUpSuccess: {
                // Save pending quiz after successful signup
                Task {
                    do {
                        try await quizService.savePendingQuiz()
                    } catch {
                        errorMessage = "Failed to save quiz: \(error.localizedDescription)"
                        showError = true
                    }
                }
            })
        }
        .sheet(isPresented: $showSignIn) {
            SignInView()
        }
        .onChange(of: authService.isAuthenticated) { oldValue, newValue in
            // If user just authenticated and we have a pending quiz, save it
            if newValue && !oldValue && quizService.pendingQuiz != nil {
                Task {
                    do {
                        try await quizService.savePendingQuiz()
                    } catch {
                        errorMessage = "Failed to save quiz: \(error.localizedDescription)"
                        showError = true
                    }
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {
                showError = false
            }
        } message: {
            if let error = errorMessage {
                Text(error)
            }
        }
    }
    
    // MARK: - Image Generation
    
    private func generateAndShareImage() {
        guard let quiz = quizService.currentQuiz,
              !quizService.recommendations.isEmpty else {
            errorMessage = "No quiz data available"
            showError = true
            return
        }
        
        isGeneratingImage = true
        
        Task {
            do {
                // Get user name from email
                let userName = authService.currentUser?.email.components(separatedBy: "@").first
                
                // Create the card view
                let cardView = ResultsCardView(
                    recommendations: quizService.recommendations,
                    feelings: quiz.feelings,
                    scentFamilies: quiz.scentFamilies,
                    userName: userName
                )
                
                // Generate image (taller to fit all content)
                let cardSize = CGSize(width: 1080, height: 1620)
                let image: UIImage?
                
                if #available(iOS 16.0, *) {
                    image = await ImageGenerator.generateImageWithRenderer(
                        from: cardView,
                        size: cardSize
                    )
                } else {
                    image = await ImageGenerator.generateImage(
                        from: cardView,
                        size: cardSize
                    )
                }
                
                await MainActor.run {
                    isGeneratingImage = false
                    
                    if let image = image {
                        shareImage = image
                        showPreview = true
                        
                        // Optionally save to database (async, don't block)
                        Task {
                            await saveImageToDatabase(quizId: quiz.id, image: image)
                        }
                    } else {
                        errorMessage = "Failed to generate image. Please try again."
                        showError = true
                    }
                }
            } catch {
                await MainActor.run {
                    isGeneratingImage = false
                    errorMessage = "Error generating image: \(error.localizedDescription)"
                    showError = true
                }
            }
        }
    }
    
    private func saveImageToDatabase(quizId: UUID, image: UIImage) async {
        // Upload to Supabase Storage for persistence across devices and sessions
        do {
            print("📤 QuizResultsView: Starting image upload for quiz \(quizId)")
            let filePath = try await StorageService.shared.uploadQuizResultImage(image: image, quizId: quizId)
            
            print("✅ QuizResultsView: Image uploaded successfully. File path: \(filePath)")
            
            // Update quiz with Supabase Storage file path
            try await quizService.updateQuizImageUrl(quizId: quizId, imageUrl: filePath)
            
            print("✅ QuizResultsView: Quiz updated with image URL: \(filePath)")
        } catch {
            print("❌ QuizResultsView: Failed to upload image to Supabase Storage: \(error)")
            print("   Error details: \(error.localizedDescription)")
            
            // Fallback: Save locally as backup (but this won't persist across devices)
            if let imageData = image.jpegData(compressionQuality: 0.9) {
                let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                let imagePath = documentsPath.appendingPathComponent("quiz_\(quizId.uuidString).jpg")
                
                do {
                    try imageData.write(to: imagePath)
                    let localUrl = imagePath.absoluteString
                    print("💾 QuizResultsView: Saved image locally as fallback: \(localUrl)")
                    try? await quizService.updateQuizImageUrl(quizId: quizId, imageUrl: localUrl)
                } catch {
                    print("❌ QuizResultsView: Failed to save image locally: \(error)")
                }
            }
        }
    }
}

// MARK: - Image Preview Sheet

struct ImagePreviewSheet: View {
    let image: UIImage
    let onShare: () -> Void
    let onDismiss: () -> Void
    var onDelete: (() -> Void)? = nil // Optional delete callback
    var isDeleting: Bool = false // Optional loading state for delete
    
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                GeometryReader { geometry in
                    ScrollView([.horizontal, .vertical], showsIndicators: false) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: min(image.size.width, geometry.size.width))
                            .frame(maxHeight: geometry.size.height)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Preview")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        onDismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    if let onDelete = onDelete {
                        Button(action: {
                            showDeleteConfirmation = true
                        }) {
                            if isDeleting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .red))
                            } else {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                        .disabled(isDeleting)
                    }
                    
                    Button(action: onShare) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share")
                        }
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    }
                }
            }
            .confirmationDialog("Delete Image", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    onDelete?()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Are you sure you want to delete this quiz result image? This action cannot be undone.")
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Fragrance Recommendation Card

struct FragranceRecommendationCard: View {
    let fragrance: Fragrance
    let rank: Int
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(Color.appMaroon)
                    .frame(width: 40, height: 40)
                
                Text("\(rank)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // Fragrance image
            AsyncImage(url: URL(string: fragrance.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    )
            }
            .frame(width: 80, height: 80)
            .cornerRadius(12)
            .clipped()
            
            // Fragrance info
            VStack(alignment: .leading, spacing: 6) {
                Text(fragrance.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(fragrance.brand)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    // Price tier
                    Text(fragrance.priceTierDisplay)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.appMaroon)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.appMaroon.opacity(0.1))
                        .cornerRadius(6)
                    
                    // Rating
                    if let rating = fragrance.ratingValue {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.caption)
                            Text(String(format: "%.1f", rating))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            
            Spacer()
            
            // View button
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.caption)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
}

#Preview {
    QuizResultsView()
        .environmentObject({
            let service = QuizService()
            service.recommendations = [
                Fragrance(
                    id: UUID(),
                    name: "Sample Fragrance",
                    brand: "Sample Brand",
                    priceTier: 2,
                    imageUrl: "https://example.com/image.jpg",
                    purchaseUrl: nil,
                    ratingValue: 4.5,
                    topNotes: ["Bergamot", "Lemon"],
                    middleNotes: ["Jasmine", "Rose"],
                    baseNotes: ["Sandalwood", "Musk"],
                    accord1: "citrus",
                    accord2: "floral",
                    accord3: "woody",
                    accord4: nil,
                    accord5: nil,
                    description: "A beautiful fragrance",
                    gender: "unisex",
                    createdAt: nil,
                    updatedAt: nil
                )
            ]
            return service
        }())
}

