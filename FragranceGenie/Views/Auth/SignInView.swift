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
                    .font(.appLargeTitle)
                
                Text("Find your perfect scent")
                    .font(.appSubheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 56)
            .padding(.bottom, 36)
            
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
                            .font(.appHeadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.appMaroon)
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
                .foregroundColor(.appMaroon)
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
                .font(.appHeadline)
                .foregroundColor(.appMaroon)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.appMaroon(opacity: 0.15))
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

