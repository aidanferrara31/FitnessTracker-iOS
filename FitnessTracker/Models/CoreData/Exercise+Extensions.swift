import Foundation
import CoreData

// MARK: - Exercise Extensions

// Exercise already has an 'id' UUID attribute from Core Data, so it automatically conforms to Identifiable
// We just need to ensure the id is never nil

extension Exercise {
    /// Computed property for primary muscle groups as MuscleGroup enum array
    var primaryMuscles: [MuscleGroup] {
        guard let muscleStrings = primaryMuscleGroups as? [String] else { return [] }
        return muscleStrings.compactMap { MuscleGroup(rawValue: $0) }
    }
    
    /// Computed property for secondary muscle groups as MuscleGroup enum array
    var secondaryMuscles: [MuscleGroup] {
        guard let muscleStrings = secondaryMuscleGroups as? [String] else { return [] }
        return muscleStrings.compactMap { MuscleGroup(rawValue: $0) }
    }
    
    /// Computed property for exercise type as enum
    var type: ExerciseType {
        return ExerciseType(rawValue: exerciseType ?? "strength") ?? .strength
    }
    
    /// Computed property for difficulty level as enum
    var difficulty: DifficultyLevel {
        return DifficultyLevel(rawValue: difficultyLevel ?? "beginner") ?? .beginner
    }
    
    /// Computed property for equipment as string array
    var equipment: [String] {
        return equipmentRequired as? [String] ?? []
    }
    
    /// Display name for the exercise
    var displayName: String {
        return name ?? "Unknown Exercise"
    }
    
    /// Safe accessor for exercise name (alias for displayName)
    var safeName: String {
        return displayName
    }
    
    /// Safe accessor for instructions
    var safeInstructions: String {
        return instructions ?? ""
    }
    
    /// Check if exercise has any equipment requirements
    var requiresEquipment: Bool {
        return !equipment.isEmpty
    }
    
    /// Get all muscle groups (primary + secondary)
    var allMuscleGroups: [MuscleGroup] {
        return primaryMuscles + secondaryMuscles
    }
}
