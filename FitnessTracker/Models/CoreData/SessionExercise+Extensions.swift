import Foundation
import CoreData

extension SessionExercise {
    /// Safe accessor for exercise name
    var exerciseName: String {
        return exercise?.safeName ?? "Unknown Exercise"
    }
    
    /// Safe accessor for exercise
    var safeExercise: Exercise {
        guard let exercise = exercise else {
            // Create a placeholder exercise if none exists
            let placeholder = Exercise()
            placeholder.name = "Unknown Exercise"
            return placeholder
        }
        return exercise
    }
    
    /// Get set performances as array
    var setPerformanceArray: [SetPerformance] {
        return actualPerformance ?? []
    }
    
    /// Total sets completed in this session exercise
    var completedSetsCount: Int {
        return setPerformanceArray.count
    }
    
    /// Check if the session exercise was completed
    var wasCompleted: Bool {
        return isCompleted && completedSetsCount > 0
    }
    
    /// Calculate total reps performed
    var totalReps: Int {
        return setPerformanceArray.reduce(0) { $0 + $1.reps }
    }
    
    /// Calculate total weight lifted (weight * reps for each set)
    var totalWeightLifted: Double {
        return setPerformanceArray.reduce(0.0) { total, set in
            let weight = set.weight ?? 0
            return total + (weight * Double(set.reps))
        }
    }
    
    /// Get best set (highest weight or reps)
    var bestSet: SetPerformance? {
        return setPerformanceArray.max { lhs, rhs in
            // Compare by weight first, then by reps
            if let lhsWeight = lhs.weight, let rhsWeight = rhs.weight {
                return lhsWeight < rhsWeight
            }
            return lhs.reps < rhs.reps
        }
    }
    
    /// Format session exercise summary for display
    var summaryText: String {
        if setPerformanceArray.isEmpty {
            return "No sets completed"
        }
        
        let sets = completedSetsCount
        let reps = totalReps
        
        if let averageWeight = averageWeight, averageWeight > 0 {
            return "\(sets) sets • \(reps) total reps • \(String(format: "%.1f", averageWeight)) lbs avg"
        } else {
            return "\(sets) sets • \(reps) total reps"
        }
    }
    
    /// Calculate average weight across all sets
    var averageWeight: Double? {
        let weightsUsed = setPerformanceArray.compactMap { $0.weight }.filter { $0 > 0 }
        guard !weightsUsed.isEmpty else { return nil }
        
        return weightsUsed.reduce(0, +) / Double(weightsUsed.count)
    }
    
    /// Calculate total exercise duration
    var totalDuration: TimeInterval {
        return setPerformanceArray.compactMap { $0.duration }.reduce(0, +)
    }
}

extension WorkoutSession {
    /// Safe accessor for routine name
    var routineName: String {
        return routine?.safeName ?? "Unknown Routine"
    }
    
    /// Safe accessor for routine
    var safeRoutine: Routine? {
        return routine
    }
    
    /// Get exercises as array sorted by order index
    var exerciseArray: [SessionExercise] {
        guard let exerciseSet = exercises as? Set<SessionExercise> else { return [] }
        return exerciseSet.sorted { $0.orderIndex < $1.orderIndex }
    }
    
    /// Check if workout session is completed
    var wasCompleted: Bool {
        return isCompleted && endTime != nil
    }
    
    /// Calculate session duration in a readable format
    var formattedDuration: String {
        let duration = TimeInterval(totalDuration)
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Get total sets completed across all exercises
    var totalSetsCompleted: Int {
        return exerciseArray.reduce(0) { $0 + $1.completedSetsCount }
    }
    
    /// Get total reps completed across all exercises
    var totalRepsCompleted: Int {
        return exerciseArray.reduce(0) { $0 + $1.totalReps }
    }
    
    /// Calculate total weight lifted in this session
    var totalWeightLifted: Double {
        return exerciseArray.reduce(0.0) { $0 + $1.totalWeightLifted }
    }
    
    /// Get completion percentage (0.0 to 1.0)
    var completionPercentage: Double {
        guard let routine = routine else { return 0.0 }
        let totalExercises = routine.exerciseCount
        guard totalExercises > 0 else { return 0.0 }
        
        let completedExercises = exerciseArray.filter { $0.wasCompleted }.count
        return Double(completedExercises) / Double(totalExercises)
    }
    
    /// Check if this is a recent workout (within last 7 days)
    var isRecent: Bool {
        guard let startTime = startTime else { return false }
        let sevenDaysAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return startTime >= sevenDaysAgo
    }
    
    /// Safe accessor for notes
    var safeNotes: String {
        return notes ?? ""
    }
    
    /// Safe accessor for AI summary
    var safeAISummary: String {
        return aiSummary ?? ""
    }
}
