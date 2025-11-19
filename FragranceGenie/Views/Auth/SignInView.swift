import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @State private var email = ""
    @State private var password = ""
    @State private var showingSignUp = false
    @State private var showingQuiz = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("Fragrance Genie")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Find your perfect scent")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 60)
            .padding(.bottom, 40)
            
            // Form
            VStack(spacing: 20) {
                // Email field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("Enter your email", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)
                }
                
                // Password field
                VStack(alignment: .leading, spacing: 8) {
                    Text("Password")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    SecureField("Enter your password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.password)
                }
                
                // Error message
                if let error = authService.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // Sign in button
                Button {
                    Task {
                        do {
                            try await authService.signIn(email: email, password: password)
                            // Save pending quiz if exists
                            if quizService.pendingQuiz != nil {
                                try? await quizService.savePendingQuiz()
                            }
                        } catch {
                            // Error handled by authService.errorMessage
                        }
                    }
                } label: {
                    if authService.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                    } else {
                        Text("Sign In")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .cornerRadius(10)
                    }
                }
                .disabled(authService.isLoading || email.isEmpty || password.isEmpty)
            }
            .padding(.horizontal, 24)
            
            // Sign up link
            HStack {
                Text("Don't have an account?")
                    .foregroundColor(.secondary)
                
                Button("Sign Up") {
                    showingSignUp = true
                }
                .foregroundColor(.blue)
            }
            .padding(.top, 20)
            
            // Take Quiz button
            Button {
                showingQuiz = true
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Take Quiz")
                }
                .font(.headline)
                .foregroundColor(.purple)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple.opacity(0.1))
                .cornerRadius(10)
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            
            Spacer()
        }
        .sheet(isPresented: $showingSignUp) {
            SignUpView()
        }
        .fullScreenCover(isPresented: $showingQuiz) {
            QuizView()
        }
    }
}

#Preview {
    SignInView()
        .environmentObject(AuthService())
        .environmentObject(QuizService())
}

