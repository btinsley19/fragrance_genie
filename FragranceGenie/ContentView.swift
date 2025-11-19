//
//  ContentView.swift
//  FragranceGenie
//
//  Created by Brian Tinsley on 11/17/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var quizService: QuizService
    @State private var showQuiz = false
    @State private var hasSeenQuiz = UserDefaults.standard.bool(forKey: "has_seen_quiz")
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                MainTabView()
            } else {
                // Guest mode: show quiz first, then sign-in
                if !hasSeenQuiz && quizService.recommendations.isEmpty {
                    // Show quiz for first-time users
                    QuizView()
                        .onAppear {
                            showQuiz = true
                        }
                } else if !quizService.recommendations.isEmpty {
                    // Show results if quiz was completed
                    QuizResultsView()
                } else {
                    // Show sign-in for returning guests
                    SignInView()
                }
            }
        }
        .onAppear {
            authService.checkAuthStatus()
        }
        .onChange(of: quizService.recommendations.count) { oldCount, newCount in
            // Mark that user has seen quiz when they get results
            if newCount > 0 && !hasSeenQuiz {
                UserDefaults.standard.set(true, forKey: "has_seen_quiz")
                hasSeenQuiz = true
            }
        }
        .onChange(of: authService.isAuthenticated) { oldValue, newValue in
            // When user authenticates, save pending quiz if exists
            if newValue && !oldValue && quizService.pendingQuiz != nil {
                Task {
                    do {
                        try await quizService.savePendingQuiz()
                    } catch {
                        print("Failed to save pending quiz: \(error.localizedDescription)")
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService())
}
