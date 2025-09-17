import Foundation
import CoreData

extension Routine {
    /// Computed property for safe name access
    var safeName: String {
        return name ?? "Unnamed Routine"
    }
    
    /// Computed property for safe primary focus access
    var safePrimaryFocus: String {
        return primaryFocus ?? "General Fitness"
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
    
    /// Get ordered exercises for this routine
    var orderedExercises: [RoutineExercise] {
        let exercisesSet = exercises as? Set<RoutineExercise> ?? []
        return exercisesSet.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    /// Total number of exercises in this routine
    var exerciseCount: Int {
        return exercises?.count ?? 0
    }
    
    /// Calculate estimated calories based on exercises and duration
    var estimatedCalories: Int {
        // Basic calculation based on duration and difficulty
        let baseCaloriesPerMinute = difficulty == .advanced ? 8 : (difficulty == .intermediate ? 6 : 4)
        return Int(estimatedDuration) * baseCaloriesPerMinute
    }
    
    /// Check if routine is empty
    var isEmpty: Bool {
        return exerciseCount == 0
    }
}

extension RoutineExercise {
    /// Computed property for safe exercise name
    var exerciseName: String {
        return exercise?.displayName ?? "Unknown Exercise"
    }
    
    /// Format weight for display
    var formattedWeight: String {
        if weight > 0 {
            return String(format: "%.1f kg", weight)
        }
        return "Bodyweight"
    }
    
    /// Format sets and reps for display
    var formattedSetsReps: String {
        if duration > 0 {
            let minutes = duration / 60
            let seconds = duration % 60
            return "\(sets) sets x \(minutes):\(String(format: "%02d", seconds))"
        } else {
            return "\(sets) sets x \(reps) reps"
        }
    }
    
    /// Format rest time for display
    var formattedRestTime: String {
        if restTime >= 60 {
            let minutes = restTime / 60
            let seconds = restTime % 60
            if seconds == 0 {
                return "\(minutes)m rest"
            } else {
                return "\(minutes)m \(seconds)s rest"
            }
        } else {
            return "\(restTime)s rest"
        }
    }
    
    /// Check if this is a time-based exercise
    var isTimeBased: Bool {
        return duration > 0
    }
    
    /// Check if this is a weighted exercise
    var isWeighted: Bool {
        return weight > 0
    }
}
