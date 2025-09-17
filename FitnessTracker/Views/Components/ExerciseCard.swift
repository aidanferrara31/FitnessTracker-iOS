import SwiftUI
import CoreData

/// A card component for displaying exercise information in lists
struct ExerciseCard: View {
    let exercise: Exercise
    let showDetails: Bool
    let onTap: (() -> Void)?
    
    init(exercise: Exercise, showDetails: Bool = false, onTap: (() -> Void)? = nil) {
        self.exercise = exercise
        self.showDetails = showDetails
        self.onTap = onTap
    }
    
    var body: some View {
        Button(action: {
            onTap?()
        }) {
            VStack(alignment: .leading, spacing: 8) {
                // Header with exercise name and difficulty
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(exercise.name ?? "Unknown Exercise")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        if showDetails && exercise.instructions != nil {
                            Text(exercise.instructions ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    
                    Spacer()
                    
                    // Difficulty badge
                    DifficultyBadge(difficulty: DifficultyLevel(rawValue: exercise.difficultyLevel ?? "beginner") ?? .beginner)
                }
                
                // Exercise type and muscle groups
                HStack {
                    // Exercise type
                    ExerciseTypeBadge(type: ExerciseType(rawValue: exercise.exerciseType ?? "strength") ?? .strength)
                    
                    Spacer()
                    
                    // Custom exercise indicator
                    if exercise.isCustom {
                        Image(systemName: "person.badge.plus")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                // Primary muscle groups
                if let primaryMuscles = exercise.primaryMuscleGroups as? [String], !primaryMuscles.isEmpty {
                    MuscleGroupTags(muscleGroups: primaryMuscles, isPrimary: true)
                }
                
                // Equipment required (if any)
                if let equipment = exercise.equipmentRequired as? [String], !equipment.isEmpty {
                    EquipmentTags(equipment: equipment)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Badge for displaying exercise difficulty level
struct DifficultyBadge: View {
    let difficulty: DifficultyLevel
    
    var body: some View {
        Text(difficulty.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(difficultyColor.opacity(0.2))
            .foregroundColor(difficultyColor)
            .cornerRadius(6)
    }
    
    private var difficultyColor: Color {
        switch difficulty {
        case .beginner:
            return .green
        case .intermediate:
            return .orange
        case .advanced:
            return .red
        case .expert:
            return .purple
        }
    }
}

/// Badge for displaying exercise type
struct ExerciseTypeBadge: View {
    let type: ExerciseType
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: typeIcon)
                .font(.caption2)
            Text(type.displayName)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.blue.opacity(0.1))
        .foregroundColor(.blue)
        .cornerRadius(6)
    }
    
    private var typeIcon: String {
        switch type {
        case .strength:
            return "dumbbell"
        case .power:
            return "bolt"
        case .endurance:
            return "figure.run"
        case .flexibility:
            return "figure.flexibility"
        case .cardio:
            return "heart"
        case .balance:
            return "figure.mind.and.body"
        case .plyometric:
            return "figure.jumprope"
        }
    }
}

/// Tags for displaying muscle groups
struct MuscleGroupTags: View {
    let muscleGroups: [String]
    let isPrimary: Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(muscleGroups.prefix(3), id: \.self) { muscleGroupString in
                    if let muscleGroup = MuscleGroup(rawValue: muscleGroupString) {
                        Text(muscleGroup.displayName)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(isPrimary ? Color.red.opacity(0.15) : Color.gray.opacity(0.15))
                            .foregroundColor(isPrimary ? .red : .secondary)
                            .cornerRadius(4)
                    }
                }
                
                if muscleGroups.count > 3 {
                    Text("+\(muscleGroups.count - 3)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
    }
}

/// Tags for displaying required equipment
struct EquipmentTags: View {
    let equipment: [String]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Image(systemName: "wrench.and.screwdriver")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                ForEach(equipment.prefix(2), id: \.self) { item in
                    Text(item)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.orange.opacity(0.15))
                        .foregroundColor(.orange)
                        .cornerRadius(4)
                }
                
                if equipment.count > 2 {
                    Text("+\(equipment.count - 2)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        // Create a sample exercise for preview
        let context = PersistenceController.preview.container.viewContext
        let sampleExercise = Exercise(context: context)
        sampleExercise.name = "Push-ups"
        sampleExercise.exerciseType = ExerciseType.strength.rawValue
        sampleExercise.difficultyLevel = DifficultyLevel.beginner.rawValue
        sampleExercise.primaryMuscleGroups = [MuscleGroup.chest.rawValue, MuscleGroup.triceps.rawValue]
        sampleExercise.secondaryMuscleGroups = [MuscleGroup.shoulders.rawValue]
        sampleExercise.equipmentRequired = []
        sampleExercise.isCustom = false
        sampleExercise.instructions = "Start in plank position, lower body to ground, push back up"
        
        return VStack(spacing: 16) {
            ExerciseCard(exercise: sampleExercise, showDetails: false)
            ExerciseCard(exercise: sampleExercise, showDetails: true)
        }
        .padding()
    }
}
