import SwiftUI

/// Experience level selection view for onboarding
struct OnboardingExperienceLevelView: View {
    @State private var selectedLevel: DifficultyLevel
    @State private var showingLevelDetail = false
    @State private var detailLevel: DifficultyLevel = .beginner
    
    let currentLevel: DifficultyLevel
    
    let onUpdate: (DifficultyLevel) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentLevel: DifficultyLevel,
        onUpdate: @escaping (DifficultyLevel) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentLevel = currentLevel
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        _selectedLevel = State(initialValue: currentLevel)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("What's your fitness experience?")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("This helps us recommend appropriate exercises and routines")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Experience Level Cards
                VStack(spacing: 16) {
                    ForEach(DifficultyLevel.allCases, id: \.self) { level in
                        ExperienceLevelCard(
                            level: level,
                            isSelected: selectedLevel == level,
                            onTap: {
                                selectedLevel = level
                                onUpdate(level)
                            },
                            onDetailTap: {
                                detailLevel = level
                                showingLevelDetail = true
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                // Selected Level Summary
                SelectedLevelSummary(level: selectedLevel)
                    .padding(.horizontal, 24)
                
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
                                gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showingLevelDetail) {
            ExperienceLevelDetailView(level: detailLevel)
        }
    }
}

// MARK: - Experience Level Card

private struct ExperienceLevelCard: View {
    let level: DifficultyLevel
    let isSelected: Bool
    let onTap: () -> Void
    let onDetailTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Level Indicator
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(isSelected ? level.color : level.color.opacity(0.15))
                            .frame(width: 60, height: 60)
                        
                        VStack(spacing: 2) {
                            Text("\(level.numericValue)")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(isSelected ? .white : level.color)
                            
                            Text("LEVEL")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(isSelected ? .white.opacity(0.8) : level.color.opacity(0.7))
                        }
                    }
                    
                    // Progress bars
                    HStack(spacing: 2) {
                        ForEach(1...4, id: \.self) { index in
                            Rectangle()
                                .fill(index <= level.numericValue ? (isSelected ? .white : level.color) : Color(.systemGray5))
                                .frame(width: 8, height: 3)
                                .cornerRadius(1.5)
                        }
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(level.displayName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(isSelected ? .white : .primary)
                        
                        Spacer()
                        
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    
                    Text(level.description)
                        .font(.subheadline)
                        .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                        .multilineTextAlignment(.leading)
                    
                    // Learn More Button
                    Button(action: onDetailTap) {
                        HStack(spacing: 4) {
                            Text("Learn more")
                                .font(.caption)
                                .fontWeight(.medium)
                            
                            Image(systemName: "info.circle")
                                .font(.caption)
                        }
                        .foregroundColor(isSelected ? .white.opacity(0.8) : level.color)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Spacer()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? level.color : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? level.color : .clear, lineWidth: 2)
                    )
                    .shadow(
                        color: isSelected ? level.color.opacity(0.3) : .black.opacity(0.05),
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

// MARK: - Selected Level Summary

private struct SelectedLevelSummary: View {
    let level: DifficultyLevel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                
                Text("What this means for you")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                SummaryItem(
                    icon: "dumbbell.fill",
                    title: "Exercise Selection",
                    description: getExerciseDescription(for: level),
                    color: .blue
                )
                
                SummaryItem(
                    icon: "calendar",
                    title: "Recommended Frequency",
                    description: getFrequencyDescription(for: level),
                    color: .green
                )
                
                SummaryItem(
                    icon: "brain.head.profile",
                    title: "AI Coach Approach",
                    description: getCoachDescription(for: level),
                    color: .purple
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private func getExerciseDescription(for level: DifficultyLevel) -> String {
        switch level {
        case .beginner:
            return "Focus on basic movements and proper form"
        case .intermediate:
            return "Mix of compound and isolation exercises"
        case .advanced:
            return "Complex movements and progressive overload"
        case .expert:
            return "Advanced techniques and periodization"
        }
    }
    
    private func getFrequencyDescription(for level: DifficultyLevel) -> String {
        switch level {
        case .beginner:
            return "2-3 workouts per week with rest days"
        case .intermediate:
            return "3-4 workouts per week with variation"
        case .advanced:
            return "4-5 workouts per week with periodization"
        case .expert:
            return "5-6 workouts per week with advanced programming"
        }
    }
    
    private func getCoachDescription(for level: DifficultyLevel) -> String {
        switch level {
        case .beginner:
            return "Extra guidance on form and safety"
        case .intermediate:
            return "Balanced motivation and technique tips"
        case .advanced:
            return "Performance-focused feedback and challenges"
        case .expert:
            return "Advanced analytics and optimization"
        }
    }
}

// MARK: - Summary Item

private struct SummaryItem: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

// MARK: - Experience Level Detail View

private struct ExperienceLevelDetailView: View {
    let level: DifficultyLevel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(level.color)
                                .frame(width: 80, height: 80)
                            
                            VStack(spacing: 2) {
                                Text("\(level.numericValue)")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Text("LEVEL")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        
                        Text(level.displayName)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(level.description)
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)
                    
                    // Characteristics
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Characteristics", systemImage: "person.fill")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            ForEach(getCharacteristics(for: level), id: \.self) { characteristic in
                                HStack(spacing: 12) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    
                                    Text(characteristic)
                                        .font(.subheadline)
                                    
                                    Spacer()
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                    
                    // Typical Goals
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Typical Goals", systemImage: "target")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 8) {
                            ForEach(getTypicalGoals(for: level), id: \.self) { goal in
                                HStack(spacing: 12) {
                                    Image(systemName: "star.fill")
                                        .foregroundColor(.yellow)
                                    
                                    Text(goal)
                                        .font(.subheadline)
                                    
                                    Spacer()
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.secondarySystemBackground))
                        )
                    }
                    
                    // Progression Timeline
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Progression Timeline", systemImage: "clock")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(getProgressionTimeline(for: level))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.secondarySystemBackground))
                            )
                    }
                }
                .padding(20)
            }
            .navigationTitle("Experience Level")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func getCharacteristics(for level: DifficultyLevel) -> [String] {
        switch level {
        case .beginner:
            return [
                "New to structured exercise",
                "Learning basic movement patterns",
                "Building exercise habit",
                "Focus on form over intensity"
            ]
        case .intermediate:
            return [
                "6+ months of regular exercise",
                "Comfortable with basic movements",
                "Ready for increased complexity",
                "Understanding of workout structure"
            ]
        case .advanced:
            return [
                "2+ years of consistent training",
                "Proficient in complex movements",
                "Understands progressive overload",
                "Can handle high training volume"
            ]
        case .expert:
            return [
                "5+ years of dedicated training",
                "Advanced movement proficiency",
                "Competition experience or equivalent",
                "Deep understanding of training principles"
            ]
        }
    }
    
    private func getTypicalGoals(for level: DifficultyLevel) -> [String] {
        switch level {
        case .beginner:
            return [
                "Establish exercise routine",
                "Learn proper form",
                "Build basic fitness",
                "Weight management"
            ]
        case .intermediate:
            return [
                "Muscle gain and strength",
                "Improved body composition",
                "Sport-specific training",
                "Breaking through plateaus"
            ]
        case .advanced:
            return [
                "Advanced strength goals",
                "Aesthetic refinement",
                "Athletic performance",
                "Specialized training"
            ]
        case .expert:
            return [
                "Elite performance",
                "Competition preparation",
                "Strength sport mastery",
                "Advanced periodization"
            ]
        }
    }
    
    private func getProgressionTimeline(for level: DifficultyLevel) -> String {
        switch level {
        case .beginner:
            return "Typically takes 3-6 months to progress to intermediate level with consistent training and focus on learning proper movement patterns."
        case .intermediate:
            return "Usually takes 1-2 years to advance to advanced level, requiring progressive overload and more sophisticated programming."
        case .advanced:
            return "May take 2-5 years to reach expert level, demanding exceptional dedication, advanced techniques, and often coaching."
        case .expert:
            return "Represents years of dedicated training and mastery. Focus shifts to maintenance, specialization, and continued refinement."
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingExperienceLevelView(
        currentLevel: .beginner,
        onUpdate: { _ in },
        onContinue: {},
        onBack: {}
    )
}

#Preview("Detail View") {
    ExperienceLevelDetailView(level: .advanced)
}
