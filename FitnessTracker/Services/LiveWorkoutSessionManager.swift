import Foundation
import CoreData
import SwiftUI
import AVFoundation
import UserNotifications

/// Manages live workout sessions with timer functionality and data persistence
@Observable
class LiveWorkoutSessionManager {
    private let context: NSManagedObjectContext
    private var workoutSession: WorkoutSession?
    private var timer: Timer?
    private var restTimer: Timer?
    
    // MARK: - Published Properties
    private(set) var currentRoutine: Routine?
    private(set) var currentState: WorkoutSessionState = .notStarted
    private(set) var exercises: [LiveWorkoutExercise] = []
    private(set) var currentExerciseIndex: Int = 0
    private(set) var sessionDuration: TimeInterval = 0
    private(set) var restTimeRemaining: TimeInterval = 0
    private(set) var isRestTimerActive: Bool = false
    private(set) var startTime: Date?
    private(set) var endTime: Date?
    
    // MARK: - Computed Properties
    var currentExercise: LiveWorkoutExercise? {
        guard currentExerciseIndex < exercises.count else { return nil }
        return exercises[currentExerciseIndex]
    }
    
    var completedExercisesCount: Int {
        exercises.filter { $0.isCompleted }.count
    }
    
    var totalExercisesCount: Int {
        exercises.count
    }
    
    var overallProgress: Double {
        guard totalExercisesCount > 0 else { return 0 }
        return Double(completedExercisesCount) / Double(totalExercisesCount)
    }
    
    var isSessionActive: Bool {
        currentState == .active || currentState == .resting || currentState == .paused
    }
    
    var canStartWorkout: Bool {
        currentState == .notStarted && currentRoutine != nil
    }
    
    var canPauseWorkout: Bool {
        currentState == .active || currentState == .resting
    }
    
    var canResumeWorkout: Bool {
        currentState == .paused
    }
    
    var canCompleteWorkout: Bool {
        isSessionActive && !exercises.isEmpty
    }
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext) {
        self.context = context
        setupAudioSession()
        requestNotificationPermission()
    }
    
    // MARK: - Session Management
    
    func startWorkout(with routine: Routine) {
        guard currentState == .notStarted else { return }
        
        currentRoutine = routine
        exercises = routine.orderedExercises.map { LiveWorkoutExercise(routineExercise: $0) }
        currentExerciseIndex = 0
        startTime = Date()
        sessionDuration = 0
        
        // Create Core Data workout session
        let session = WorkoutSession(context: context)
        session.id = UUID()
        session.routine = routine
        session.startTime = startTime
        session.isCompleted = false
        session.createdAt = Date()
        workoutSession = session
        
        currentState = .active
        startSessionTimer()
        
        print("Workout started: \(routine.safeName)")
    }
    
    func pauseWorkout() {
        guard canPauseWorkout else { return }
        
        currentState = .paused
        stopSessionTimer()
        stopRestTimer()
        
        print("Workout paused")
    }
    
    func resumeWorkout() {
        guard canResumeWorkout else { return }
        
        currentState = .active
        startSessionTimer()
        
        print("Workout resumed")
    }
    
    func completeWorkout(notes: String? = nil) {
        guard canCompleteWorkout else { return }
        
        endTime = Date()
        currentState = .completed
        stopSessionTimer()
        stopRestTimer()
        
        // Update Core Data session
        if let session = workoutSession {
            session.endTime = endTime
            session.totalDuration = Int32(sessionDuration)
            session.notes = notes
            session.isCompleted = true
            
            // Save session exercises
            saveSessionExercisesToCoreData()
        }
        
        saveContext()
        print("Workout completed after \(Int(sessionDuration / 60)) minutes")
    }
    
    func abandonWorkout() {
        endTime = Date()
        currentState = .notStarted
        stopSessionTimer()
        stopRestTimer()
        
        // Delete incomplete session from Core Data
        if let session = workoutSession {
            context.delete(session)
            saveContext()
        }
        
        reset()
        print("Workout abandoned")
    }
    
    // MARK: - Exercise and Set Management
    
    func completeCurrentSet(reps: Int?, weight: Double?, duration: TimeInterval?, notes: String? = nil) {
        guard var currentExercise = currentExercise,
              currentExercise.currentSetIndex < currentExercise.totalSetsCount else { return }
        
        currentExercise.completeCurrentSet(
            reps: reps,
            weight: weight,
            duration: duration,
            notes: notes
        )
        
        exercises[currentExerciseIndex] = currentExercise
        
        // Check if exercise is completed and move to next
        if currentExercise.isCompleted {
            moveToNextExercise()
        } else {
            // Start rest timer for next set
            startRestTimer(duration: currentExercise.nextRestTime)
        }
    }
    
    func moveToNextExercise() {
        guard currentExerciseIndex < exercises.count - 1 else {
            // All exercises completed
            completeWorkout()
            return
        }
        
        currentExerciseIndex += 1
        stopRestTimer()
        currentState = .active
        
        print("Moving to next exercise: \(exercises[currentExerciseIndex].exercise.safeName)")
    }
    
    func moveToPreviousExercise() {
        guard currentExerciseIndex > 0 else { return }
        
        currentExerciseIndex -= 1
        stopRestTimer()
        currentState = .active
        
        print("Moving to previous exercise: \(exercises[currentExerciseIndex].exercise.safeName)")
    }
    
    // MARK: - Timer Management
    
    private func startSessionTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.sessionDuration += 1
        }
    }
    
    private func stopSessionTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func startRestTimer(duration: TimeInterval) {
        restTimeRemaining = duration
        isRestTimerActive = true
        currentState = .resting
        
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.restTimeRemaining > 0 {
                self.restTimeRemaining -= 1
            } else {
                self.stopRestTimer()
                self.currentState = .active
                self.playRestCompleteSound()
                self.sendRestCompleteNotification()
            }
        }
    }
    
    private func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        isRestTimerActive = false
        restTimeRemaining = 0
    }
    
    func skipRestTimer() {
        stopRestTimer()
        currentState = .active
    }
    
    // MARK: - Audio and Notifications
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    private func playRestCompleteSound() {
        // Play system sound
        AudioServicesPlaySystemSound(1016) // SMS alert sound
    }
    
    private func sendRestCompleteNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Rest Complete"
        content.body = "Time to start your next set!"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: "rest-complete-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    // MARK: - Core Data Persistence
    
    private func saveSessionExercisesToCoreData() {
        guard let session = workoutSession else { return }
        
        for liveExercise in exercises {
            let sessionExercise = SessionExercise(context: context)
            sessionExercise.id = UUID()
            sessionExercise.session = session
            sessionExercise.exercise = liveExercise.exercise
            sessionExercise.orderIndex = Int32(exercises.firstIndex(of: liveExercise) ?? 0)
            sessionExercise.setsCompleted = Int32(liveExercise.completedSetsCount)
            sessionExercise.isCompleted = liveExercise.isCompleted
            if liveExercise.isCompleted {
                sessionExercise.endTime = liveExercise.completedAt
            }
            
            // Convert live sets to SetPerformance data
            let completedSets = liveExercise.sets.filter { $0.isCompleted }
            let setPerformances = completedSets.map { set in
                SetPerformance(
                    reps: set.reps ?? 0,
                    weight: set.weight,
                    duration: set.duration,
                    restTime: set.restTime,
                    notes: set.notes
                )
            }
            
            sessionExercise.actualPerformance = setPerformances
        }
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
    
    // MARK: - Reset
    
    private func reset() {
        currentRoutine = nil
        exercises = []
        currentExerciseIndex = 0
        sessionDuration = 0
        restTimeRemaining = 0
        isRestTimerActive = false
        startTime = nil
        endTime = nil
        workoutSession = nil
    }
    
    deinit {
        stopSessionTimer()
        stopRestTimer()
    }
}

// MARK: - LiveWorkoutExercise Equatable

extension LiveWorkoutExercise: Equatable {
    static func == (lhs: LiveWorkoutExercise, rhs: LiveWorkoutExercise) -> Bool {
        lhs.routineExercise.objectID == rhs.routineExercise.objectID
    }
}
