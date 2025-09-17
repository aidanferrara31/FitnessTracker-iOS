import Foundation

/// Represents the current state of a live workout session
enum WorkoutSessionState: String, CaseIterable {
    case notStarted = "not_started"
    case active = "active"
    case resting = "resting"
    case paused = "paused"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .notStarted:
            return "Ready to Start"
        case .active:
            return "Active"
        case .resting:
            return "Resting"
        case .paused:
            return "Paused"
        case .completed:
            return "Completed"
        }
    }
    
    var systemImageName: String {
        switch self {
        case .notStarted:
            return "play.circle"
        case .active:
            return "bolt.circle.fill"
        case .resting:
            return "clock.circle.fill"
        case .paused:
            return "pause.circle.fill"
        case .completed:
            return "checkmark.circle.fill"
        }
    }
}

/// Represents data for a live workout set in progress
struct LiveWorkoutSet {
    let setNumber: Int
    var reps: Int?
    var weight: Double?
    var duration: TimeInterval?
    var restTime: TimeInterval?
    var isCompleted: Bool = false
    var completedAt: Date?
    var notes: String?
    
    mutating func complete(reps: Int?, weight: Double?, duration: TimeInterval?, notes: String? = nil) {
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.notes = notes
        self.isCompleted = true
        self.completedAt = Date()
    }
}

/// Represents a live workout exercise in progress
struct LiveWorkoutExercise {
    let routineExercise: RoutineExercise
    let exercise: Exercise
    var currentSetIndex: Int = 0
    var sets: [LiveWorkoutSet]
    var isCompleted: Bool = false
    var completedAt: Date?
    
    init(routineExercise: RoutineExercise) {
        self.routineExercise = routineExercise
        self.exercise = routineExercise.exercise!
        
        // Initialize sets based on routine configuration
        self.sets = (1...routineExercise.sets).map { setNumber in
            LiveWorkoutSet(setNumber: Int(setNumber))
        }
    }
    
    var currentSet: LiveWorkoutSet? {
        guard currentSetIndex < sets.count else { return nil }
        return sets[currentSetIndex]
    }
    
    var completedSetsCount: Int {
        sets.filter { $0.isCompleted }.count
    }
    
    var totalSetsCount: Int {
        sets.count
    }
    
    var progress: Double {
        guard totalSetsCount > 0 else { return 0 }
        return Double(completedSetsCount) / Double(totalSetsCount)
    }
    
    mutating func completeCurrentSet(reps: Int?, weight: Double?, duration: TimeInterval?, notes: String? = nil) {
        guard currentSetIndex < sets.count else { return }
        
        sets[currentSetIndex].complete(
            reps: reps,
            weight: weight,
            duration: duration,
            notes: notes
        )
        
        currentSetIndex += 1
        
        // Mark exercise as completed if all sets are done
        if currentSetIndex >= sets.count {
            isCompleted = true
            completedAt = Date()
        }
    }
    
    var nextRestTime: TimeInterval {
        return TimeInterval(routineExercise.restTime)
    }
}
