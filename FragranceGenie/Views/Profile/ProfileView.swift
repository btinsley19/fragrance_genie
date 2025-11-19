import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @State private var quizHistory: [Quiz] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false
    @State private var notificationsEnabled = UserDefaults.standard.bool(forKey: "notifications_enabled")
    @State private var selectedImage: UIImage?
    @State private var selectedQuiz: Quiz?
    @State private var showImagePreview = false
    @State private var showShareSheet = false
    @State private var isDeleting = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        if let user = authService.currentUser {
                            Text(user.email)
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        Text("Profile")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top)
                    
                    // Past Quiz Results Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Past Quiz Results")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else if quizHistory.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.system(size: 48))
                                    .foregroundColor(.secondary)
                                Text("No quiz results yet")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text("Take a quiz to see your results here")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                        } else {
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)
                            ], spacing: 12) {
                                ForEach(quizHistory.filter { $0.generatedImageUrl != nil }) { quiz in
                                    QuizImageCard(quiz: quiz) { image in
                                        selectedImage = image
                                        selectedQuiz = quiz
                                        showImagePreview = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Settings Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Settings")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 0) {
                            // Notifications Toggle
                            HStack {
                                Label("Notifications", systemImage: "bell.fill")
                                    .foregroundColor(.primary)
                                Spacer()
                                Toggle("", isOn: $notificationsEnabled)
                                    .labelsHidden()
                                    .onChange(of: notificationsEnabled) { newValue in
                                        UserDefaults.standard.set(newValue, forKey: "notifications_enabled")
                                    }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            
                            Divider()
                                .padding(.leading)
                            
                            // Privacy Policy Link
                            NavigationLink(destination: WebView(url: URL(string: "https://www.example.com/privacy-policy")!)) {
                                HStack {
                                    Label("Privacy Policy", systemImage: "hand.raised.fill")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color(.systemBackground))
                            }
                            
                            Divider()
                                .padding(.leading)
                            
                            // Terms and Conditions Link
                            NavigationLink(destination: WebView(url: URL(string: "https://www.example.com/terms-and-conditions")!)) {
                                HStack {
                                    Label("Terms and Conditions", systemImage: "doc.text.fill")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                                .background(Color(.systemBackground))
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    // Sign Out Button
                    Button(action: {
                        Task {
                            do {
                                try await authService.signOut()
                            } catch {
                                errorMessage = "Failed to sign out: \(error.localizedDescription)"
                                showError = true
                            }
                        }
                    }) {
                        Text("Sign Out")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                loadQuizHistory()
            }
            .sheet(isPresented: $showImagePreview) {
                if let image = selectedImage {
                    ImagePreviewSheet(
                        image: image,
                        onShare: {
                            showImagePreview = false
                            showShareSheet = true
                        },
                        onDismiss: {
                            showImagePreview = false
                            selectedQuiz = nil
                        },
                        onDelete: {
                            deleteQuizImage()
                        },
                        isDeleting: isDeleting
                    )
                } else {
                    // Fallback if image is nil
                    VStack {
                        ProgressView()
                        Text("Loading image...")
                            .foregroundColor(.secondary)
                            .padding()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let image = selectedImage {
                    ShareSheet(activityItems: [image])
                }
            }
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage ?? "An unknown error occurred")
            }
        }
    }
    
    private func loadQuizHistory() {
        isLoading = true
        Task {
            do {
                let quizzes = try await quizService.fetchQuizHistory()
                await MainActor.run {
                    quizHistory = quizzes
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load quiz history: \(error.localizedDescription)"
                    showError = true
                    isLoading = false
                }
            }
        }
    }
    
    private func deleteQuizImage() {
        guard let quiz = selectedQuiz,
              let imagePath = quiz.generatedImageUrl else {
            errorMessage = "No image to delete"
            showError = true
            return
        }
        
        isDeleting = true
        
        Task {
            do {
                // Delete from Supabase Storage (if it's a file path, not a legacy URL)
                if !imagePath.hasPrefix("http://") && !imagePath.hasPrefix("https://") && !imagePath.hasPrefix("file://") {
                    try await StorageService.shared.deleteQuizResultImage(filePath: imagePath)
                }
                
                // Remove image URL from quiz in database
                try await quizService.removeQuizImageUrl(quizId: quiz.id)
                
                // Close preview and reload quiz history
                await MainActor.run {
                    showImagePreview = false
                    selectedImage = nil
                    selectedQuiz = nil
                    isDeleting = false
                    loadQuizHistory() // Reload to reflect deletion
                }
            } catch {
                await MainActor.run {
                    isDeleting = false
                    errorMessage = "Failed to delete image: \(error.localizedDescription)"
                    showError = true
                }
            }
        }
    }
}

// MARK: - Quiz Image Card
struct QuizImageCard: View {
    let quiz: Quiz
    let onTap: (UIImage) -> Void
    @State private var image: UIImage?
    @State private var isLoading = true
    
    var body: some View {
        Button(action: {
            guard let image = image, !isLoading else { return }
            onTap(image)
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                    .aspectRatio(0.75, contentMode: .fit)
                
                if isLoading {
                    ProgressView()
                } else if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "photo")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("Image not found")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Date overlay
                if let createdAt = quiz.createdAt {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Text(formatDate(createdAt))
                                .font(.caption2)
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Color.black.opacity(0.6))
                                .cornerRadius(6)
                                .padding(8)
                        }
                    }
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isLoading || image == nil)
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        guard let imageUrl = quiz.generatedImageUrl else {
            isLoading = false
            return
        }
        
        // Handle HTTP/HTTPS URLs (legacy format or public bucket URLs)
        // Also handle file paths (new format: stored as paths, not URLs)
        if imageUrl.hasPrefix("http://") || imageUrl.hasPrefix("https://") || !imageUrl.contains("://") {
            // If it's a URL or a file path (doesn't contain ://), use StorageService
            Task {
                do {
                    if let loadedImage = try await StorageService.shared.downloadImage(from: imageUrl) {
                        await MainActor.run {
                            image = loadedImage
                            isLoading = false
                        }
                    } else {
                        await MainActor.run {
                            isLoading = false
                        }
                    }
                } catch {
                    print("Failed to load image from StorageService: \(error)")
                    await MainActor.run {
                        isLoading = false
                    }
                }
            }
            return
        }
        
        // Handle file:// URLs (legacy local storage)
        if imageUrl.hasPrefix("file://") {
            if let url = URL(string: imageUrl),
               let imageData = try? Data(contentsOf: url),
               let loadedImage = UIImage(data: imageData) {
                image = loadedImage
                isLoading = false
                return
            }
        }
        
        // Try to extract file path and load directly (legacy local storage)
        if let url = URL(string: imageUrl) {
            let filePath = url.path
            if let imageData = try? Data(contentsOf: URL(fileURLWithPath: filePath)),
               let loadedImage = UIImage(data: imageData) {
                image = loadedImage
                isLoading = false
                return
            }
        }
        
        // Fallback: Try to construct path from quiz ID (legacy local storage)
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let imagePath = documentsPath.appendingPathComponent("quiz_\(quiz.id.uuidString).jpg")
        
        if let imageData = try? Data(contentsOf: imagePath),
           let loadedImage = UIImage(data: imageData) {
            image = loadedImage
        }
        
        isLoading = false
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Web View for Privacy Policy and Terms
import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        let request = URLRequest(url: url)
        webView.load(request)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            print("WebView failed to load: \(error.localizedDescription)")
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
}

