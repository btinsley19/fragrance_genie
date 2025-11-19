//
//  FragranceGenieApp.swift
//  FragranceGenie
//
//  Created by Brian Tinsley on 11/17/25.
//

import SwiftUI

@main
struct FragranceGenieApp: App {
    // Initialize services
    @StateObject private var authService = AuthService()
    @StateObject private var fragranceService = FragranceService()
    @StateObject private var quizService = QuizService()
    @StateObject private var savedFragranceService = SavedFragranceService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(fragranceService)
                .environmentObject(quizService)
                .environmentObject(savedFragranceService)
        }
    }
}
