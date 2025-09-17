import Foundation
import CoreData

extension WorkoutTemplate {
    /// Computed property for safe name access
    var safeName: String {
        return name ?? "Unnamed Template"
    }
    
    /// Computed property for safe description access
    var safeDescription: String {
        return templateDescription ?? ""
    }
    
    /// Computed property for category enum
    var templateCategory: WorkoutTemplateCategory {
        get {
            return WorkoutTemplateCategory(rawValue: category ?? "general") ?? .general
        }
        set {
            category = newValue.rawValue
        }
    }
    
    /// Computed property for difficulty level enum
    var difficulty: DifficultyLevel {
        get {
            return DifficultyLevel(rawValue: difficultyLevel ?? "beginner") ?? .beginner
        }
        set {
            difficultyLevel = newValue.rawValue
        }
    }
    
    /// Get safe target muscle groups
    var safeTargetMuscleGroups: [String] {
        return targetMuscleGroups as? [String] ?? []
    }
    
    /// Get safe equipment required
    var safeEquipmentRequired: [String] {
        return equipmentRequired as? [String] ?? []
    }
    
    /// Get safe tags
    var safeTags: [String] {
        return tags as? [String] ?? []
    }
    
    /// Get ordered template exercises
    var orderedTemplateExercises: [TemplateExercise] {
        let exercisesSet = templateExercises as? Set<TemplateExercise> ?? []
        return exercisesSet.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    /// Total number of exercises in this template
    var exerciseCount: Int {
        return templateExercises?.count ?? 0
    }
    
    /// Calculate estimated calories based on exercises and duration
    var calculatedEstimatedCalories: Int {
        // If manually set, use that value
        if estimatedCalories > 0 {
            return Int(estimatedCalories)
        }
        
        // Otherwise calculate based on duration and difficulty
        let baseCaloriesPerMinute = difficulty == .advanced ? 8 : (difficulty == .intermediate ? 6 : 4)
        return Int(estimatedDuration) * baseCaloriesPerMinute
    }
    
    /// Check if template is empty
    var isEmpty: Bool {
        return exerciseCount == 0
    }
    
    /// Formatted duration string
    var formattedDuration: String {
        let duration = Int(estimatedDuration)
        let hours = duration / 60
        let minutes = duration % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Average rating as formatted string
    var formattedRating: String {
        if ratingCount > 0 && rating > 0 {
            return String(format: "%.1f", rating)
        }
        return "No ratings"
    }
    
    /// Usage statistics
    var usageStats: TemplateUsageStats {
        return TemplateUsageStats(
            totalUsage: Int(usageCount),
            averageRating: rating,
            completionRate: 0.85, // TODO: Calculate from actual usage data
            lastUsed: nil, // TODO: Track last usage
            popularityRank: nil // TODO: Calculate ranking
        )
    }
    
    /// Primary muscle groups as MuscleGroup enums
    var primaryMuscleGroups: [MuscleGroup] {
        return safeTargetMuscleGroups.compactMap { MuscleGroup(rawValue: $0) }
    }
    
    /// Check if template matches search criteria
    func matches(criteria: TemplateSearchCriteria) -> Bool {
        // Query matching
        if let query = criteria.query, !query.isEmpty {
            let searchableText = "\(safeName) \(safeDescription) \(safeTags.joined(separator: " "))"
            if !searchableText.localizedCaseInsensitiveContains(query) {
                return false
            }
        }
        
        // Category matching
        if let category = criteria.category {
            if templateCategory != category {
                return false
            }
        }
        
        // Difficulty matching
        if let difficultyLevel = criteria.difficultyLevel {
            if difficulty != difficultyLevel {
                return false
            }
        }
        
        // Muscle groups matching
        if !criteria.muscleGroups.isEmpty {
            let templateMuscles = Set(primaryMuscleGroups)
            let searchMuscles = Set(criteria.muscleGroups)
            if templateMuscles.isDisjoint(with: searchMuscles) {
                return false
            }
        }
        
        // Equipment matching
        if !criteria.equipment.isEmpty {
            let templateEquipment = Set(safeEquipmentRequired)
            let searchEquipment = Set(criteria.equipment)
            if !searchEquipment.isSubset(of: templateEquipment) {
                return false
            }
        }
        
        // Duration range matching
        if let durationRange = criteria.durationRange {
            if !durationRange.contains(Int(estimatedDuration)) {
                return false
            }
        }
        
        // Rating threshold matching
        if let ratingThreshold = criteria.ratingThreshold {
            if rating < ratingThreshold {
                return false
            }
        }
        
        // Premium filter
        if criteria.showPremiumOnly && !isPremium {
            return false
        }
        
        // Public filter
        if criteria.showPublicOnly && !isPublic {
            return false
        }
        
        return true
    }
    
    /// Convert template to routine
    func createRoutine(name: String? = nil, context: NSManagedObjectContext) -> Routine {
        let routine = Routine(context: context)
        routine.id = UUID()
        routine.name = name ?? safeName
        routine.primaryFocus = templateCategory.displayName
        routine.estimatedDuration = estimatedDuration
        routine.difficulty = difficulty
        routine.isCustom = true
        routine.sourceTemplate = self
        routine.createdAt = Date()
        routine.updatedAt = Date()
        
        // Copy template exercises to routine exercises
        for (index, templateExercise) in orderedTemplateExercises.enumerated() {
            guard let exercise = templateExercise.exercise else { continue }
            
            let routineExercise = RoutineExercise(context: context)
            routineExercise.id = UUID()
            routineExercise.routine = routine
            routineExercise.exercise = exercise
            routineExercise.sets = templateExercise.sets
            routineExercise.reps = templateExercise.reps
            routineExercise.weight = templateExercise.weight
            routineExercise.duration = templateExercise.duration
            routineExercise.restTime = templateExercise.restTime
            routineExercise.orderIndex = Int32(index)
        }
        
        return routine
    }
}

extension TemplateExercise {
    /// Computed property for safe exercise name
    var exerciseName: String {
        return exercise?.safeName ?? "Unknown Exercise"
    }
    
    /// Computed property for safe notes
    var safeNotes: String {
        return notes ?? ""
    }
    
    /// Format sets and reps for display
    var formattedSetsReps: String {
        if duration > 0 {
            return "\(sets) × \(duration)s"
        } else {
            return "\(sets) × \(reps)"
        }
    }
    
    /// Format weight for display
    var formattedWeight: String {
        if weight > 0 {
            return String(format: "%.0f lbs", weight)
        }
        return "Bodyweight"
    }
    
    /// Format rest time for display
    var formattedRestTime: String {
        let minutes = Int(restTime) / 60
        let seconds = Int(restTime) % 60
        
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
}
