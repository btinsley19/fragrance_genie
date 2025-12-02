import SwiftUI

struct QuizView: View {
    @EnvironmentObject var quizService: QuizService
    @EnvironmentObject var authService: AuthService
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedFeelings: Set<QuizConfig.Feeling> = []
    @State private var selectedScentFamilies: Set<QuizConfig.ScentFamily> = []
    @State private var selectedBudgets: Set<QuizConfig.Budget> = []
    @State private var currentStep: QuizStep = .feelings
    @State private var showResults = false
    @State private var errorMessage: String?
    @State private var shouldDismiss = false
    
    enum QuizStep {
        case feelings
        case scentFamilies
        case budget
    }
    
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
                
                VStack(spacing: 0) {
                    // Progress indicator
                    ProgressView(value: progressValue)
                        .progressViewStyle(LinearProgressViewStyle(tint: .appMaroon))
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    
                    // Step content
                    ScrollView {
                        VStack(spacing: 24) {
                            // Title and description
                            VStack(spacing: 8) {
                                Text(stepTitle)
                                    .font(.appLargeTitle)
                                    .multilineTextAlignment(.center)
                                
                                Text(stepDescription)
                                    .font(.appSubheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                            .padding(.top, 28)
                            
                            // Selection content based on step
                            switch currentStep {
                            case .feelings:
                                feelingsSelectionView
                            case .scentFamilies:
                                scentFamiliesSelectionView
                            case .budget:
                                budgetSelectionView
                            }
                            
                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Navigation buttons
                    HStack(spacing: 16) {
                        if currentStep != .feelings {
                            Button(action: previousStep) {
                                Text("Back")
                                    .font(.appHeadline)
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.gray.opacity(0.15))
                                    .cornerRadius(10)
                            }
                        }
                        
                        Button(action: nextStep) {
                            HStack {
                                if quizService.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text(currentStep == .budget ? "Get Recommendations" : "Continue")
                                        .font(.appHeadline)
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(canProceed ? Color.appMaroon : Color.gray)
                            .cornerRadius(10)
                        }
                        .disabled(!canProceed || quizService.isLoading)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("Find Your Scent")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                if let error = errorMessage {
                    Text(error)
                }
            }
            .fullScreenCover(isPresented: $showResults) {
                QuizResultsView(onDismiss: {
                    showResults = false
                    shouldDismiss = true
                })
            }
            .onChange(of: shouldDismiss) { oldValue, newValue in
                if newValue {
                    dismiss()
                }
            }
        }
    }
    
    // MARK: - Progress
    
    private var progressValue: Double {
        switch currentStep {
        case .feelings: return 0.33
        case .scentFamilies: return 0.66
        case .budget: return 1.0
        }
    }
    
    private var stepTitle: String {
        switch currentStep {
        case .feelings: return "How do you want to feel?"
        case .scentFamilies: return "What scents do you love?"
        case .budget: return "What's your budget?"
        }
    }
    
    private var stepDescription: String {
        switch currentStep {
        case .feelings: return "Select all that apply"
        case .scentFamilies: return "Choose your favorite scent families"
        case .budget: return "Select all that apply (optional)"
        }
    }
    
    // MARK: - Validation
    
    private var canProceed: Bool {
        switch currentStep {
        case .feelings: return !selectedFeelings.isEmpty
        case .scentFamilies: return !selectedScentFamilies.isEmpty
        case .budget: return true // Budget is optional, can always proceed
        }
    }
    
    // MARK: - Feelings Selection
    
    private var feelingsSelectionView: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(QuizConfig.Feeling.allCases, id: \.self) { feeling in
                FeelingCard(
                    feeling: feeling,
                    isSelected: selectedFeelings.contains(feeling)
                ) {
                    if selectedFeelings.contains(feeling) {
                        selectedFeelings.remove(feeling)
                    } else {
                        selectedFeelings.insert(feeling)
                    }
                }
            }
        }
    }
    
    // MARK: - Scent Families Selection
    
    private var scentFamiliesSelectionView: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            ForEach(QuizConfig.ScentFamily.allCases, id: \.self) { family in
                ScentFamilyCard(
                    family: family,
                    isSelected: selectedScentFamilies.contains(family)
                ) {
                    if selectedScentFamilies.contains(family) {
                        selectedScentFamilies.remove(family)
                    } else {
                        selectedScentFamilies.insert(family)
                    }
                }
            }
        }
    }
    
    // MARK: - Budget Selection
    
    private var budgetSelectionView: some View {
        VStack(spacing: 16) {
            ForEach(QuizConfig.Budget.allCases, id: \.self) { budget in
                BudgetCard(
                    budget: budget,
                    isSelected: selectedBudgets.contains(budget)
                ) {
                    if selectedBudgets.contains(budget) {
                        selectedBudgets.remove(budget)
                    } else {
                        selectedBudgets.insert(budget)
                    }
                }
            }
        }
    }
    
    // MARK: - Navigation
    
    private func previousStep() {
        withAnimation {
            switch currentStep {
            case .scentFamilies:
                currentStep = .feelings
            case .budget:
                currentStep = .scentFamilies
            case .feelings:
                break
            }
        }
    }
    
    private func nextStep() {
        if currentStep == .budget {
            submitQuiz()
        } else {
            withAnimation {
                switch currentStep {
                case .feelings:
                    currentStep = .scentFamilies
                case .scentFamilies:
                    currentStep = .budget
                case .budget:
                    break
                }
            }
        }
    }
    
    private func submitQuiz() {
        Task {
            do {
                let feelings = selectedFeelings.map { $0.rawValue }
                let scentFamilies = selectedScentFamilies.map { $0.rawValue }
                let budgets = selectedBudgets.isEmpty ? nil : selectedBudgets.map { $0.rawValue }
                
                // Use appropriate method based on authentication status
                let recommendations: [Fragrance]
                if authService.isAuthenticated {
                    recommendations = try await quizService.submitQuiz(
                        feelings: feelings,
                        scentFamilies: scentFamilies,
                        budgets: budgets
                    )
                } else {
                    // Guest mode: get recommendations without saving
                    recommendations = try await quizService.getRecommendationsWithoutAuth(
                        feelings: feelings,
                        scentFamilies: scentFamilies,
                        budgets: budgets
                    )
                }
                
                // Ensure recommendations are set before showing results
                await MainActor.run {
                    // Use the returned recommendations value
                    if !recommendations.isEmpty {
                        // For guest mode, dismiss QuizView and let ContentView show QuizResultsView
                        // For authenticated users, show fullScreenCover
                        if authService.isAuthenticated {
                            showResults = true
                        } else {
                            // Guest mode: dismiss and let ContentView handle showing results
                            shouldDismiss = true
                        }
                    } else {
                        errorMessage = "Unable to fetch fragrances. Please check your internet connection and try again. If the problem persists, you may need to sign up to continue."
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to get recommendations: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Feeling Card

struct FeelingCard: View {
    let feeling: QuizConfig.Feeling
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(feeling.displayName)
                    .font(.appHeadline)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(height: 76)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.appMaroon : Color.gray.opacity(0.1))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.appMaroon : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Scent Family Card

struct ScentFamilyCard: View {
    let family: QuizConfig.ScentFamily
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(family.displayName)
                    .font(.appHeadline)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(height: 76)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.appMaroon : Color.gray.opacity(0.1))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.appMaroon : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Budget Card

struct BudgetCard: View {
    let budget: QuizConfig.Budget
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(budget.displayName)
                        .font(.appHeadline)
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    Text(budget.symbol)
                        .font(.appTitle2)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : .secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.white)
                        .font(.appTitle2)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.gray)
                        .font(.appTitle3)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.appMaroon : Color.gray.opacity(0.1))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.appMaroon : Color.gray.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    QuizView()
        .environmentObject(QuizService())
}

