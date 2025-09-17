import SwiftUI

/// Component for showing AI-powered workout completion suggestions
struct WorkoutCompletionSuggestions: View {
    let completedExercises: [String]
    let targetMuscleGroups: [MuscleGroup]
    let remainingTime: Int
    let onSuggestionSelected: (ExerciseSuggestion) -> Void
    
    @State private var suggestions: [ExerciseSuggestion] = []
    @State private var isLoading = false
    @State private var showingSuggestions = false
    
    private let suggestionEngine = SmartSuggestionEngine.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !suggestions.isEmpty || isLoading {
                // Header
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text("Complete Your Workout")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                }
                
                if !suggestions.isEmpty {
                    Text("Based on your current workout, here are some quick exercises to round out your session:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Suggestions list
                    ForEach(suggestions.prefix(3), id: \.id) { suggestion in
                        WorkoutCompletionSuggestionCard(
                            suggestion: suggestion,
                            onSelected: { onSuggestionSelected(suggestion) }
                        )
                    }
                }
            }
            
            // Generate suggestions button
            if suggestions.isEmpty && !isLoading {
                Button(action: generateSuggestions) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                        Text("Get Workout Completion Tips")
                            .fontWeight(.medium)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.1))
                    .foregroundColor(.blue)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .onAppear {
            if completedExercises.count >= 2 {
                generateSuggestions()
            }
        }
    }
    
    private func generateSuggestions() {
        guard !completedExercises.isEmpty else { return }
        
        isLoading = true
        
        Task { @MainActor in
            let workoutSuggestions = await suggestionEngine.generateWorkoutCompletionSuggestions(
                completedExercises: completedExercises,
                targetMuscleGroups: targetMuscleGroups,
                remainingTime: remainingTime
            )
            
            withAnimation(.easeInOut(duration: 0.3)) {
                suggestions = workoutSuggestions
                showingSuggestions = !workoutSuggestions.isEmpty
            }
            
            isLoading = false
        }
    }
}

/// Card for individual workout completion suggestions
struct WorkoutCompletionSuggestionCard: View {
    let suggestion: ExerciseSuggestion
    let onSelected: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Exercise type icon
            Image(systemName: exerciseTypeIcon)
                .font(.title3)
                .foregroundColor(exerciseTypeColor)
                .frame(width: 32, height: 32)
                .background(exerciseTypeColor.opacity(0.2))
                .cornerRadius(8)
            
            // Exercise info
            VStack(alignment: .leading, spacing: 4) {
                Text(suggestion.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(suggestion.reason)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // Duration estimate
                if let duration = estimatedDuration {
                    Text("~\(duration) min")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.2))
                        .foregroundColor(.green)
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            // Add button
            Button(action: onSelected) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var exerciseTypeIcon: String {
        switch suggestion.classification.exerciseType {
        case .strength: return "dumbbell.fill"
        case .cardio: return "heart.fill"
        case .flexibility: return "leaf.fill"
        case .balance: return "scale.3d"
        case .plyometric: return "bolt.fill"
        case .power: return "flame.fill"
        case .endurance: return "timer"
        }
    }
    
    private var exerciseTypeColor: Color {
        switch suggestion.classification.exerciseType {
        case .strength: return .blue
        case .cardio: return .red
        case .flexibility: return .green
        case .balance: return .purple
        case .plyometric: return .orange
        case .power: return .pink
        case .endurance: return .cyan
        }
    }
    
    private var estimatedDuration: Int? {
        // Simple duration estimation based on exercise type
        switch suggestion.classification.exerciseType {
        case .cardio: return 5
        case .flexibility: return 3
        case .strength: return 4
        case .plyometric: return 3
        case .balance: return 2
        default: return 3
        }
    }
}

/// Compact version for smaller spaces
struct CompactWorkoutSuggestions: View {
    let completedExercises: [String]
    let targetMuscleGroups: [MuscleGroup]
    let remainingTime: Int
    let onSuggestionSelected: (ExerciseSuggestion) -> Void
    
    @State private var suggestions: [ExerciseSuggestion] = []
    @State private var isLoading = false
    
    private let suggestionEngine = SmartSuggestionEngine.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !suggestions.isEmpty {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text("Quick Finishers")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                }
                
                ForEach(suggestions.prefix(2), id: \.id) { suggestion in
                    HStack {
                        Text(suggestion.exerciseName)
                            .font(.caption)
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        Button(action: { onSuggestionSelected(suggestion) }) {
                            Image(systemName: "plus.circle")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.vertical, 2)
                }
            } else if !isLoading {
                Button(action: generateSuggestions) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .font(.caption)
                        Text("Get Quick Finishers")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.blue)
                }
            }
            
            if isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.6)
                    Text("Finding suggestions...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .onAppear {
            if completedExercises.count >= 2 {
                generateSuggestions()
            }
        }
    }
    
    private func generateSuggestions() {
        guard !completedExercises.isEmpty else { return }
        
        isLoading = true
        
        Task { @MainActor in
            let workoutSuggestions = await suggestionEngine.generateWorkoutCompletionSuggestions(
                completedExercises: completedExercises,
                targetMuscleGroups: targetMuscleGroups,
                remainingTime: remainingTime
            )
            
            suggestions = workoutSuggestions
            isLoading = false
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        WorkoutCompletionSuggestions(
            completedExercises: ["Push-ups", "Squats", "Bench Press"],
            targetMuscleGroups: [.chest, .quadriceps, .abs],
            remainingTime: 10,
            onSuggestionSelected: { _ in }
        )
        
        CompactWorkoutSuggestions(
            completedExercises: ["Push-ups", "Squats"],
            targetMuscleGroups: [.chest, .quadriceps],
            remainingTime: 5,
            onSuggestionSelected: { _ in }
        )
    }
    .padding()
}
