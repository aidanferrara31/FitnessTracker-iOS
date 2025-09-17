import SwiftUI

/// Goals selection view for onboarding
struct OnboardingGoalsView: View {
    @State private var selectedGoals: Set<UserGoal> = []
    @State private var suggestedGoals: [UserGoal] = []
    
    let currentGoals: [UserGoal]
    let experienceLevel: DifficultyLevel
    
    let onUpdate: ([UserGoal]) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentGoals: [UserGoal],
        experienceLevel: DifficultyLevel,
        onUpdate: @escaping ([UserGoal]) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentGoals = currentGoals
        self.experienceLevel = experienceLevel
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        // Initialize selected goals
        _selectedGoals = State(initialValue: Set(currentGoals))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "target")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("What are your fitness goals?")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("Select all that apply - we'll tailor your experience accordingly")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Goals Selection
                VStack(spacing: 24) {
                    // Suggested Goals (based on experience level)
                    if !suggestedGoals.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                
                                Text("Recommended for \(experienceLevel.displayName.lowercased())s")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Spacer()
                            }
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 12) {
                                ForEach(suggestedGoals, id: \.self) { goal in
                                    GoalCard(
                                        goal: goal,
                                        isSelected: selectedGoals.contains(goal),
                                        isRecommended: true,
                                        onTap: {
                                            toggleGoal(goal)
                                        }
                                    )
                                }
                            }
                        }
                    }
                    
                    // All Goals
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "list.bullet")
                                .foregroundColor(.blue)
                            
                            Text("All Goals")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                        }
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(UserGoal.allCases, id: \.self) { goal in
                                GoalCard(
                                    goal: goal,
                                    isSelected: selectedGoals.contains(goal),
                                    isRecommended: false,
                                    onTap: {
                                        toggleGoal(goal)
                                    }
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Selection Summary
                if !selectedGoals.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            
                            Text("Selected Goals (\(selectedGoals.count))")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                        }
                        
                        FlowLayout(spacing: 8) {
                            ForEach(Array(selectedGoals), id: \.self) { goal in
                                HStack(spacing: 6) {
                                    Image(systemName: goal.iconName)
                                        .font(.caption)
                                    
                                    Text(goal.displayName)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                    
                                    Button(action: {
                                        toggleGoal(goal)
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                    }
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(goal.color.opacity(0.2))
                                )
                                .foregroundColor(goal.color)
                            }
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .padding(.horizontal, 24)
                }
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    Button(action: onBack) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                            Text("Back")
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 2)
                        )
                    }
                    
                    Button(action: onContinue) {
                        HStack(spacing: 8) {
                            Text("Continue")
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: canContinue ? [.blue, .blue.opacity(0.8)] : [.gray, .gray.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .disabled(!canContinue)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .onAppear {
            setupSuggestedGoals()
        }
    }
    
    // MARK: - Helper Methods
    
    private var canContinue: Bool {
        !selectedGoals.isEmpty
    }
    
    private func setupSuggestedGoals() {
        suggestedGoals = getSuggestedGoals(for: experienceLevel)
    }
    
    private func toggleGoal(_ goal: UserGoal) {
        if selectedGoals.contains(goal) {
            selectedGoals.remove(goal)
        } else {
            selectedGoals.insert(goal)
        }
        onUpdate(Array(selectedGoals))
    }
    
    private func getSuggestedGoals(for level: DifficultyLevel) -> [UserGoal] {
        switch level {
        case .beginner:
            return [.generalFitness, .loseWeight, .improveEndurance, .stressRelief]
        case .intermediate:
            return [.gainMuscle, .increaseStrength, .improveEndurance, .bodyRecomposition]
        case .advanced:
            return [.increaseStrength, .gainMuscle, .athleticPerformance, .bodyRecomposition]
        case .expert:
            return [.athleticPerformance, .increaseStrength, .gainMuscle, .improveFlexibility]
        }
    }
}

// MARK: - Goal Card

private struct GoalCard: View {
    let goal: UserGoal
    let isSelected: Bool
    let isRecommended: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Icon with selection indicator
                ZStack {
                    Circle()
                        .fill(isSelected ? goal.color : goal.color.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: goal.iconName)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : goal.color)
                    
                    // Recommended badge
                    if isRecommended && !isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "star.fill")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                            }
                            Spacer()
                        }
                        .frame(width: 50, height: 50)
                    }
                    
                    // Selection checkmark
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(goal.color)
                                            .frame(width: 16, height: 16)
                                    )
                            }
                            Spacer()
                        }
                        .frame(width: 50, height: 50)
                        .offset(x: 8, y: -8)
                    }
                }
                
                // Title
                Text(goal.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSelected ? .white : .primary)
                
                // Description
                Text(goal.description)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 160)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? goal.color : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? goal.color : (isRecommended ? .yellow.opacity(0.5) : .clear), lineWidth: 2)
                    )
                    .shadow(
                        color: isSelected ? goal.color.opacity(0.3) : .black.opacity(0.05),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 2
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}


// MARK: - Preview

#Preview {
    OnboardingGoalsView(
        currentGoals: [.generalFitness],
        experienceLevel: .beginner,
        onUpdate: { _ in },
        onContinue: {},
        onBack: {}
    )
}
