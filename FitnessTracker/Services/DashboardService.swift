import Foundation
import CoreData
import SwiftUI

/// Service for aggregating dashboard data and providing centralized dashboard functionality
@Observable
class DashboardService {
    private let context: NSManagedObjectContext
    private let progressAnalyticsService: ProgressAnalyticsService
    private let achievementSystem: AchievementSystem
    private let routineRepository: RoutineRepository
    
    // MARK: - Published Properties
    private(set) var dashboardData: DashboardData?
    private(set) var isLoading = false
    private(set) var error: Error?
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext) {
        self.context = context
        self.progressAnalyticsService = ProgressAnalyticsService(context: context)
        self.achievementSystem = AchievementSystem(context: context)
        self.routineRepository = RoutineRepository(context: context)
    }
    
    // MARK: - Dashboard Data Loading
    
    /// Loads all dashboard data asynchronously
    func loadDashboardData() async {
        DispatchQueue.main.async {
            self.isLoading = true
            self.error = nil
        }
        
        do {
            async let todaysWorkout = getTodaysWorkout()
            async let recentActivity = getRecentActivity()
            async let progressSummary = getProgressSummary()
            async let quickStartOptions = getQuickStartOptions()
            
            let data = DashboardData(
                todaysWorkout: await todaysWorkout,
                recentActivity: await recentActivity,
                progressSummary: await progressSummary,
                quickStartOptions: await quickStartOptions,
                lastUpdated: Date()
            )
            
            DispatchQueue.main.async {
                self.dashboardData = data
                self.isLoading = false
            }
        } catch {
            DispatchQueue.main.async {
                self.error = error
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Today's Workout
    
    private func getTodaysWorkout() async -> TodaysWorkout? {
        do {
            // Check for any active workout session
            let activeSession = try await fetchActiveWorkoutSession()
            if let session = activeSession {
                return TodaysWorkout(
                    type: .inProgress,
                    routine: session.routine,
                    estimatedDuration: Int(session.routine?.estimatedDuration ?? 0),
                    progress: calculateSessionProgress(session),
                    startedAt: session.startTime
                )
            }
            
            // Check for scheduled workout (placeholder - could be enhanced with scheduling feature)
            let suggestedRoutine = await getSuggestedRoutineForToday()
            if let routine = suggestedRoutine {
                return TodaysWorkout(
                    type: .suggested,
                    routine: routine,
                    estimatedDuration: Int(routine.estimatedDuration),
                    progress: 0.0,
                    startedAt: nil
                )
            }
            
            return nil
        } catch {
            print("Error getting today's workout: \(error)")
            return nil
        }
    }
    
    private func fetchActiveWorkoutSession() async throws -> WorkoutSession? {
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
                request.predicate = NSPredicate(format: "isCompleted == NO")
                request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.startTime, ascending: false)]
                request.fetchLimit = 1
                
                do {
                    let sessions = try self.context.fetch(request)
                    continuation.resume(returning: sessions.first)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func getSuggestedRoutineForToday() async -> Routine? {
        // Simple logic: suggest a routine based on last workout muscle groups
        do {
            let recentSessions = try await fetchRecentWorkoutSessions(limit: 3)
            let recentMuscleGroups = getRecentMuscleGroups(from: recentSessions)
            
            // Find a routine that targets different muscle groups
            let availableRoutines = routineRepository.routines
            let suggestedRoutine = availableRoutines.first { routine in
                let routineMuscleGroups = getRoutineMuscleGroups(routine)
                return !routineMuscleGroups.isEmpty && 
                       Set(routineMuscleGroups).intersection(Set(recentMuscleGroups)).count <= 1
            }
            
            return suggestedRoutine ?? availableRoutines.first
        } catch {
            return routineRepository.routines.first
        }
    }
    
    // MARK: - Recent Activity
    
    private func getRecentActivity() async -> [RecentActivityItem] {
        do {
            let recentSessions = try await fetchRecentWorkoutSessions(limit: 5)
            let recentAchievements = await getRecentAchievements(limit: 3)
            
            var activityItems: [RecentActivityItem] = []
            
            // Add workout sessions
            for session in recentSessions {
                if let routine = session.routine {
                    activityItems.append(RecentActivityItem(
                        id: session.id ?? UUID(),
                        type: .workoutCompleted,
                        title: "Completed \(routine.safeName)",
                        subtitle: formatWorkoutDuration(session.totalDuration),
                        timestamp: session.endTime ?? session.startTime ?? Date(),
                        routine: routine,
                        achievement: nil
                    ))
                }
            }
            
            // Add achievements
            for achievement in recentAchievements {
                activityItems.append(RecentActivityItem(
                    id: UUID(),
                    type: .achievementEarned,
                    title: "🏆 \(achievement.title)",
                    subtitle: achievement.description,
                    timestamp: achievement.earnedDate ?? Date(),
                    routine: nil,
                    achievement: achievement
                ))
            }
            
            // Sort by timestamp descending
            return activityItems.sorted { $0.timestamp > $1.timestamp }
        } catch {
            print("Error getting recent activity: \(error)")
            return []
        }
    }
    
    private func fetchRecentWorkoutSessions(limit: Int) async throws -> [WorkoutSession] {
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
                request.predicate = NSPredicate(format: "isCompleted == YES")
                request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.endTime, ascending: false)]
                request.fetchLimit = limit
                
                do {
                    let sessions = try self.context.fetch(request)
                    continuation.resume(returning: sessions)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func getRecentAchievements(limit: Int) async -> [Achievement] {
        await achievementSystem.updateProgress()
        let recentAchievements = achievementSystem.recentlyEarned
        return Array(recentAchievements.suffix(limit))
    }
    
    // MARK: - Progress Summary
    
    private func getProgressSummary() async -> DashboardProgressSummary {
        do {
            let progressSummary = try await progressAnalyticsService.generateProgressSummary(timeRange: .week)
            
            return DashboardProgressSummary(
                weeklyWorkouts: progressSummary.currentWeekWorkouts,
                weeklyTarget: progressSummary.targetWeeklyWorkouts,
                consistencyScore: Int(progressSummary.consistencyScore),
                totalWorkouts: progressSummary.totalWorkouts,
                strongestExercise: progressSummary.strongestExercises.first?.exerciseName,
                improvementPercentage: progressSummary.mostImprovedExercises.first?.progressPercentage ?? 0
            )
        } catch {
            print("Error getting progress summary: \(error)")
            return DashboardProgressSummary(
                weeklyWorkouts: 0,
                weeklyTarget: 3,
                consistencyScore: 0,
                totalWorkouts: 0,
                strongestExercise: nil,
                improvementPercentage: 0
            )
        }
    }
    
    // MARK: - Quick Start Options
    
    private func getQuickStartOptions() async -> [QuickStartOption] {
        let routines = routineRepository.routines
        var options: [QuickStartOption] = []
        
        // Add favorite/recent routines
        do {
            let recentSessions = try await fetchRecentWorkoutSessions(limit: 10)
            let routineUsageCount = Dictionary(grouping: recentSessions.compactMap { $0.routine }, by: { $0.id })
                .mapValues { $0.count }
            
            let favoriteRoutines = routines
                .sorted { (routineUsageCount[$0.id] ?? 0) > (routineUsageCount[$1.id] ?? 0) }
                .prefix(3)
            
            for routine in favoriteRoutines {
                options.append(QuickStartOption(
                    id: routine.id ?? UUID(),
                    title: routine.safeName,
                    subtitle: "\(routine.exerciseCount) exercises • \(routine.estimatedDuration) min",
                    estimatedDuration: Int(routine.estimatedDuration),
                    routine: routine,
                    type: .routine
                ))
            }
        } catch {
            // Fallback to first few routines
            for routine in routines.prefix(3) {
                options.append(QuickStartOption(
                    id: routine.id ?? UUID(),
                    title: routine.safeName,
                    subtitle: "\(routine.exerciseCount) exercises • \(routine.estimatedDuration) min",
                    estimatedDuration: Int(routine.estimatedDuration),
                    routine: routine,
                    type: .routine
                ))
            }
        }
        
        // Add quick workout options
        options.append(QuickStartOption(
            id: UUID(),
            title: "Quick 15-min Workout",
            subtitle: "AI-generated based on your preferences",
            estimatedDuration: 15,
            routine: nil,
            type: .quickWorkout
        ))
        
        return Array(options.prefix(4))
    }
    
    // MARK: - Helper Methods
    
    private func calculateSessionProgress(_ session: WorkoutSession) -> Double {
        guard let exercises = session.exercises?.allObjects as? [SessionExercise],
              !exercises.isEmpty else { return 0.0 }
        
        let completedExercises = exercises.filter { exercise in
            guard let performance = exercise.actualPerformance as? [SetPerformance] else { return false }
            return !performance.isEmpty
        }
        
        return Double(completedExercises.count) / Double(exercises.count)
    }
    
    private func getRecentMuscleGroups(from sessions: [WorkoutSession]) -> [String] {
        var muscleGroups: [String] = []
        
        for session in sessions {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { continue }
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let primaryMuscles = exercise.primaryMuscleGroups as? [String] else { continue }
                muscleGroups.append(contentsOf: primaryMuscles)
            }
        }
        
        return Array(Set(muscleGroups))
    }
    
    private func getRoutineMuscleGroups(_ routine: Routine) -> [String] {
        var muscleGroups: [String] = []
        
        for routineExercise in routine.orderedExercises {
            guard let exercise = routineExercise.exercise,
                  let primaryMuscles = exercise.primaryMuscleGroups as? [String] else { continue }
            muscleGroups.append(contentsOf: primaryMuscles)
        }
        
        return Array(Set(muscleGroups))
    }
    
    private func formatWorkoutDuration(_ duration: Int32) -> String {
        let hours = duration / 3600
        let minutes = (duration % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes) min"
        }
    }
}

// MARK: - Data Models

struct DashboardData {
    let todaysWorkout: TodaysWorkout?
    let recentActivity: [RecentActivityItem]
    let progressSummary: DashboardProgressSummary
    let quickStartOptions: [QuickStartOption]
    let lastUpdated: Date
}

struct TodaysWorkout {
    let type: TodaysWorkoutType
    let routine: Routine?
    let estimatedDuration: Int
    let progress: Double
    let startedAt: Date?
}

enum TodaysWorkoutType {
    case scheduled
    case suggested
    case inProgress
    case completed
    
    var displayName: String {
        switch self {
        case .scheduled: return "Scheduled"
        case .suggested: return "Suggested"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        }
    }
    
    var systemImage: String {
        switch self {
        case .scheduled: return "calendar"
        case .suggested: return "lightbulb"
        case .inProgress: return "play.circle.fill"
        case .completed: return "checkmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .scheduled: return .blue
        case .suggested: return .orange
        case .inProgress: return .green
        case .completed: return .purple
        }
    }
}

struct RecentActivityItem: Identifiable {
    let id: UUID
    let type: RecentActivityType
    let title: String
    let subtitle: String
    let timestamp: Date
    let routine: Routine?
    let achievement: Achievement?
}

enum RecentActivityType {
    case workoutCompleted
    case achievementEarned
    case routineCreated
    case personalRecord
    
    var systemImage: String {
        switch self {
        case .workoutCompleted: return "figure.strengthtraining.traditional"
        case .achievementEarned: return "trophy.fill"
        case .routineCreated: return "plus.circle.fill"
        case .personalRecord: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .workoutCompleted: return .blue
        case .achievementEarned: return .yellow
        case .routineCreated: return .green
        case .personalRecord: return .purple
        }
    }
}

struct DashboardProgressSummary {
    let weeklyWorkouts: Int
    let weeklyTarget: Int
    let consistencyScore: Int
    let totalWorkouts: Int
    let strongestExercise: String?
    let improvementPercentage: Double
    
    var weeklyProgress: Double {
        guard weeklyTarget > 0 else { return 0 }
        return min(1.0, Double(weeklyWorkouts) / Double(weeklyTarget))
    }
}

struct QuickStartOption: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let estimatedDuration: Int
    let routine: Routine?
    let type: QuickStartType
}

enum QuickStartType {
    case routine
    case quickWorkout
    case lastWorkout
    
    var systemImage: String {
        switch self {
        case .routine: return "list.bullet"
        case .quickWorkout: return "bolt.circle.fill"
        case .lastWorkout: return "clock.arrow.circlepath"
        }
    }
}
