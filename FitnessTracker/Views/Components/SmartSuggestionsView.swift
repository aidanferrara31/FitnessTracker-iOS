import SwiftUI

/// View component for displaying smart exercise suggestions
struct SmartSuggestionsView: View {
    let suggestions: [ExerciseSuggestion]
    let onSuggestionSelected: (ExerciseSuggestion) -> Void
    let onSuggestionDismissed: (ExerciseSuggestion) -> Void
    
    @State private var dismissedSuggestions: Set<UUID> = []
    
    var visibleSuggestions: [ExerciseSuggestion] {
        suggestions.filter { !dismissedSuggestions.contains($0.id) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if !visibleSuggestions.isEmpty {
                // Header
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.blue)
                    Text("Smart Suggestions")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text("\(visibleSuggestions.count)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .foregroundColor(.blue)
                        .cornerRadius(8)
                }
                
                // Suggestions List
                LazyVStack(spacing: 12) {
                    ForEach(visibleSuggestions.prefix(5), id: \.id) { suggestion in
                        SuggestionCard(
                            suggestion: suggestion,
                            onSelected: { onSuggestionSelected(suggestion) },
                            onDismissed: { 
                                withAnimation(.easeOut(duration: 0.3)) {
                                    dismissedSuggestions.insert(suggestion.id)
                                }
                                onSuggestionDismissed(suggestion)
                            }
                        )
                    }
                    
                    if visibleSuggestions.count > 5 {
                        ShowMoreSuggestionsButton(remainingCount: visibleSuggestions.count - 5)
                    }
                }
            }
        }
    }
}

/// Individual suggestion card
struct SuggestionCard: View {
    let suggestion: ExerciseSuggestion
    let onSelected: () -> Void
    let onDismissed: () -> Void
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with exercise name and suggestion type
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.exerciseName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(suggestion.reason)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(isExpanded ? nil : 2)
                }
                
                Spacer()
                
                VStack(spacing: 8) {
                    SuggestionTypeIcon(type: suggestion.suggestionType)
                    ConfidenceIndicator(confidence: suggestion.confidence)
                }
            }
            
            if isExpanded {
                // Expanded content with classification details
                VStack(alignment: .leading, spacing: 12) {
                    Divider()
                    
                    // Classification preview
                    ClassificationPreview(classification: suggestion.classification)
                    
                    if suggestion.isReplacement, let replacedExercise = suggestion.replacesExercise {
                        ReplacementIndicator(replacedExercise: replacedExercise)
                    }
                }
            }
            
            // Action buttons
            HStack {
                Button(action: onSelected) {
                    HStack(spacing: 4) {
                        Image(systemName: suggestion.isReplacement ? "arrow.triangle.2.circlepath" : "plus")
                            .font(.caption)
                        Text(suggestion.isReplacement ? "Replace" : "Add")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.caption)
                        Text(isExpanded ? "Less" : "Details")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.secondary)
                    .cornerRadius(8)
                }
                
                Spacer()
                
                Button(action: onDismissed) {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(suggestionBorderColor, lineWidth: 1)
        )
    }
    
    private var suggestionBorderColor: Color {
        switch suggestion.suggestionType {
        case .recommended: return .blue.opacity(0.3)
        case .optional: return .green.opacity(0.3)
        case .replacement: return .orange.opacity(0.3)
        case .experimental: return .purple.opacity(0.3)
        }
    }
}

/// Icon indicating the type of suggestion
struct SuggestionTypeIcon: View {
    let type: SuggestionType
    
    var body: some View {
        Image(systemName: type.iconName)
            .font(.caption)
            .foregroundColor(typeColor)
            .padding(6)
            .background(typeColor.opacity(0.2))
            .cornerRadius(6)
    }
    
    private var typeColor: Color {
        switch type {
        case .recommended: return .blue
        case .optional: return .green
        case .replacement: return .orange
        case .experimental: return .purple
        }
    }
}

/// Confidence indicator for suggestions
struct ConfidenceIndicator: View {
    let confidence: Double
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(index < confidenceLevel ? confidenceColor : Color.gray.opacity(0.3))
                    .frame(width: 4, height: 4)
            }
        }
    }
    
    private var confidenceLevel: Int {
        switch confidence {
        case 0.8...1.0: return 3
        case 0.6..<0.8: return 2
        case 0.4..<0.6: return 1
        default: return 0
        }
    }
    
    private var confidenceColor: Color {
        switch confidence {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .blue
        case 0.4..<0.6: return .orange
        default: return .red
        }
    }
}

/// Preview of exercise classification
struct ClassificationPreview: View {
    let classification: ExerciseClassification
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Muscle groups
            HStack {
                Text("Targets:")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Text(classification.primaryMuscleGroups.map { $0.displayName }.joined(separator: ", "))
                    .font(.caption)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Exercise type and difficulty
            HStack {
                ExerciseTypeTag(type: classification.exerciseType)
                DifficultyTag(difficulty: classification.suggestedDifficulty)
                
                Spacer()
            }
            
            // Equipment (if any)
            if !classification.suggestedEquipment.isEmpty {
                HStack {
                    Text("Equipment:")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    Text(classification.suggestedEquipment.joined(separator: ", "))
                        .font(.caption)
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }
        }
        .padding(8)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(8)
    }
}

/// Indicator for replacement suggestions
struct ReplacementIndicator: View {
    let replacedExercise: String
    
    var body: some View {
        HStack {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.caption)
                .foregroundColor(.orange)
            
            Text("Replaces: \(replacedExercise)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
        .padding(8)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(8)
    }
}

/// Button to show more suggestions
struct ShowMoreSuggestionsButton: View {
    let remainingCount: Int
    
    var body: some View {
        Button(action: {
            // This would typically show a modal or navigate to a full suggestions view
        }) {
            HStack {
                Text("Show \(remainingCount) more suggestions")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
            }
            .foregroundColor(.blue)
            .padding()
            .background(Color.blue.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

/// Compact suggestions view for showing in limited space
struct CompactSuggestionsView: View {
    let suggestions: [ExerciseSuggestion]
    let onSuggestionSelected: (ExerciseSuggestion) -> Void
    
    var topSuggestions: [ExerciseSuggestion] {
        suggestions.prefix(3).map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("Suggestions")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            ForEach(topSuggestions, id: \.id) { suggestion in
                CompactSuggestionRow(
                    suggestion: suggestion,
                    onSelected: { onSuggestionSelected(suggestion) }
                )
            }
            
            if suggestions.count > 3 {
                Text("and \(suggestions.count - 3) more...")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

/// Compact row for suggestions
struct CompactSuggestionRow: View {
    let suggestion: ExerciseSuggestion
    let onSelected: () -> Void
    
    var body: some View {
        HStack {
            SuggestionTypeIcon(type: suggestion.suggestionType)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(suggestion.exerciseName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(suggestion.reason)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Button(action: onSelected) {
                Image(systemName: "plus.circle")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
    }
}

#Preview {
    let sampleSuggestions = [
        ExerciseSuggestion(
            exerciseName: "Dumbbell Bench Press",
            reason: "Great compound exercise for chest development",
            confidence: 0.92,
            classification: ExerciseClassification(
                confidence: 0.88,
                primaryMuscleGroups: [.chest],
                secondaryMuscleGroups: [.triceps, .shoulders],
                exerciseType: .strength,
                suggestedDifficulty: .intermediate,
                suggestedEquipment: ["Dumbbells", "Bench"],
                analysis: "Excellent chest builder with secondary tricep and shoulder involvement."
            ),
            priority: 3
        ),
        ExerciseSuggestion(
            exerciseName: "Pull-ups",
            reason: "Balance your pushing exercises with pulling movement",
            confidence: 0.85,
            classification: ExerciseClassification(
                confidence: 0.90,
                primaryMuscleGroups: [.lats],
                secondaryMuscleGroups: [.biceps, .rhomboids],
                exerciseType: .strength,
                suggestedDifficulty: .intermediate,
                suggestedEquipment: ["Pull-up Bar"],
                analysis: "Fundamental pulling exercise for back development."
            ),
            priority: 2
        )
    ]
    
    SmartSuggestionsView(
        suggestions: sampleSuggestions,
        onSuggestionSelected: { _ in },
        onSuggestionDismissed: { _ in }
    )
    .padding()
}
