import Foundation
import CoreData
import Combine

/// Repository for managing exercise data operations
@Observable
class ExerciseRepository {
    private let context: NSManagedObjectContext
    
    // Published properties for reactive UI
    private(set) var exercises: [Exercise] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    
    init(context: NSManagedObjectContext) {
        self.context = context
        loadExercises()
    }
    
    // MARK: - Fetch Operations
    
    /// Load all exercises from Core Data
    func loadExercises() {
        isLoading = true
        error = nil
        
        let request: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Exercise.name, ascending: true)
        ]
        
        do {
            exercises = try context.fetch(request)
        } catch {
            self.error = error
            exercises = []
        }
        
        isLoading = false
    }
    
    /// Search exercises by name or muscle groups
    func searchExercises(query: String) -> [Exercise] {
        guard !query.isEmpty else { return exercises }
        
        return exercises.filter { exercise in
            // Search in exercise name
            if let name = exercise.name, name.localizedCaseInsensitiveContains(query) {
                return true
            }
            
            // Search in primary muscle groups
            if let primaryMuscles = exercise.primaryMuscleGroups as? [String] {
                for muscleString in primaryMuscles {
                    if let muscle = MuscleGroup(rawValue: muscleString) {
                        if muscle.displayName.localizedCaseInsensitiveContains(query) {
                            return true
                        }
                    }
                }
            }
            
            // Search in secondary muscle groups
            if let secondaryMuscles = exercise.secondaryMuscleGroups as? [String] {
                for muscleString in secondaryMuscles {
                    if let muscle = MuscleGroup(rawValue: muscleString) {
                        if muscle.displayName.localizedCaseInsensitiveContains(query) {
                            return true
                        }
                    }
                }
            }
            
            return false
        }
    }
    
    /// Filter exercises by various criteria
    func filterExercises(
        muscleGroup: MuscleGroup? = nil,
        exerciseType: ExerciseType? = nil,
        difficultyLevel: DifficultyLevel? = nil,
        equipment: String? = nil,
        customOnly: Bool = false
    ) -> [Exercise] {
        return exercises.filter { exercise in
            // Filter by muscle group
            if let muscleGroup = muscleGroup {
                let primaryMuscles = exercise.primaryMuscleGroups as? [String] ?? []
                let secondaryMuscles = exercise.secondaryMuscleGroups as? [String] ?? []
                let allMuscles = primaryMuscles + secondaryMuscles
                
                if !allMuscles.contains(muscleGroup.rawValue) {
                    return false
                }
            }
            
            // Filter by exercise type
            if let exerciseType = exerciseType {
                if exercise.exerciseType != exerciseType.rawValue {
                    return false
                }
            }
            
            // Filter by difficulty level
            if let difficultyLevel = difficultyLevel {
                if exercise.difficultyLevel != difficultyLevel.rawValue {
                    return false
                }
            }
            
            // Filter by equipment
            if let equipment = equipment {
                let exerciseEquipment = exercise.equipmentRequired as? [String] ?? []
                if !exerciseEquipment.contains(equipment) {
                    return false
                }
            }
            
            // Filter by custom exercises only
            if customOnly && !exercise.isCustom {
                return false
            }
            
            return true
        }
    }
    
    // MARK: - CRUD Operations
    
    /// Create a new exercise
    func createExercise(
        name: String,
        instructions: String? = nil,
        primaryMuscleGroups: [MuscleGroup],
        secondaryMuscleGroups: [MuscleGroup] = [],
        exerciseType: ExerciseType,
        difficultyLevel: DifficultyLevel,
        equipmentRequired: [String] = []
    ) -> Exercise {
        let exercise = Exercise(context: context)
        exercise.setValue(UUID(), forKey: "id")
        exercise.name = name
        exercise.instructions = instructions
        exercise.primaryMuscleGroups = primaryMuscleGroups.map { $0.rawValue }
        exercise.secondaryMuscleGroups = secondaryMuscleGroups.map { $0.rawValue }
        exercise.exerciseType = exerciseType.rawValue
        exercise.difficultyLevel = difficultyLevel.rawValue
        exercise.equipmentRequired = equipmentRequired
        exercise.isCustom = true
        exercise.createdAt = Date()
        exercise.updatedAt = Date()
        
        saveContext()
        loadExercises() // Refresh the list
        
        return exercise
    }
    
    /// Update an existing exercise
    func updateExercise(
        _ exercise: Exercise,
        name: String? = nil,
        instructions: String? = nil,
        primaryMuscleGroups: [MuscleGroup]? = nil,
        secondaryMuscleGroups: [MuscleGroup]? = nil,
        exerciseType: ExerciseType? = nil,
        difficultyLevel: DifficultyLevel? = nil,
        equipmentRequired: [String]? = nil
    ) {
        if let name = name {
            exercise.name = name
        }
        
        if let instructions = instructions {
            exercise.instructions = instructions
        }
        
        if let primaryMuscleGroups = primaryMuscleGroups {
            exercise.primaryMuscleGroups = primaryMuscleGroups.map { $0.rawValue }
        }
        
        if let secondaryMuscleGroups = secondaryMuscleGroups {
            exercise.secondaryMuscleGroups = secondaryMuscleGroups.map { $0.rawValue }
        }
        
        if let exerciseType = exerciseType {
            exercise.exerciseType = exerciseType.rawValue
        }
        
        if let difficultyLevel = difficultyLevel {
            exercise.difficultyLevel = difficultyLevel.rawValue
        }
        
        if let equipmentRequired = equipmentRequired {
            exercise.equipmentRequired = equipmentRequired
        }
        
        exercise.updatedAt = Date()
        
        saveContext()
        loadExercises() // Refresh the list
    }
    
    /// Delete an exercise
    func deleteExercise(_ exercise: Exercise) {
        context.delete(exercise)
        saveContext()
        loadExercises() // Refresh the list
    }
    
    // MARK: - Helper Methods
    
    /// Get unique equipment from all exercises
    func getAllEquipment() -> [String] {
        let allEquipment = exercises.compactMap { exercise in
            exercise.equipmentRequired as? [String]
        }.flatMap { $0 }
        
        return Array(Set(allEquipment)).sorted()
    }
    
    /// Get exercises by muscle group category
    func getExercisesByCategory() -> [MuscleGroupCategory: [Exercise]] {
        var categorizedExercises: [MuscleGroupCategory: [Exercise]] = [:]
        
        for category in MuscleGroupCategory.allCases {
            categorizedExercises[category] = exercises.filter { exercise in
                let primaryMuscles = exercise.primaryMuscleGroups as? [String] ?? []
                return primaryMuscles.contains { muscleString in
                    if let muscle = MuscleGroup(rawValue: muscleString) {
                        return muscle.category == category
                    }
                    return false
                }
            }
        }
        
        return categorizedExercises
    }
    
    /// Save the Core Data context
    private func saveContext() {
        do {
            try context.save()
        } catch {
            self.error = error
            print("Error saving exercise: \(error)")
        }
    }
}
