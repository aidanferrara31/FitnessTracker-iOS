import Foundation
import CoreData

/// Service for managing achievements and tracking user progress
class AchievementSystem: ObservableObject {
    private let context: NSManagedObjectContext
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Published Properties
    @Published private(set) var userStats: UserAchievementStats
    @Published private(set) var allAchievements: [Achievement] = []
    @Published private(set) var recentlyEarned: [Achievement] = []
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext) {
        self.context = context
        self.userStats = UserAchievementStats(
            totalPoints: 0,
            level: 1,
            experienceToNextLevel: 1000,
            totalAchievements: 0,
            earnedAchievements: 0,
            commonAchievements: 0,
            uncommonAchievements: 0,
            rareAchievements: 0,
            epicAchievements: 0,
            legendaryAchievements: 0,
            recentlyEarned: [],
            nearCompletion: []
        )
        
        setupAchievements()
        loadUserProgress()
    }
    
    // MARK: - Achievement Management
    
    /// Updates achievement progress based on user activity
    func updateProgress() async {
        do {
            let workoutSessions = try await fetchAllWorkoutSessions()
            await evaluateAchievements(sessions: workoutSessions)
            saveUserProgress()
        } catch {
            print("Error updating achievement progress: \(error)")
        }
    }
    
    /// Checks if an achievement should be unlocked
    func checkAchievement(_ achievement: Achievement, sessions: [WorkoutSession]) -> Achievement {
        let progress = calculateProgress(for: achievement, sessions: sessions)
        let isEarned = progress >= 1.0 && !achievement.isEarned
        
        var updatedAchievement = achievement
        
        if isEarned {
            updatedAchievement = Achievement(
                id: achievement.id,
                title: achievement.title,
                description: achievement.description,
                category: achievement.category,
                type: achievement.type,
                requirement: achievement.requirement,
                badge: achievement.badge,
                points: achievement.points,
                rarity: achievement.rarity,
                isEarned: true,
                earnedDate: Date(),
                progress: 1.0
            )
            
            // Add to recently earned
            recentlyEarned.append(updatedAchievement)
            
            // Send notification (you could use NotificationCenter here)
            scheduleAchievementNotification(updatedAchievement)
        } else {
            updatedAchievement = Achievement(
                id: achievement.id,
                title: achievement.title,
                description: achievement.description,
                category: achievement.category,
                type: achievement.type,
                requirement: achievement.requirement,
                badge: achievement.badge,
                points: achievement.points,
                rarity: achievement.rarity,
                isEarned: false,
                earnedDate: nil,
                progress: progress
            )
        }
        
        return updatedAchievement
    }
    
    // MARK: - Private Methods
    
    private func setupAchievements() {
        allAchievements = [
            // Consistency Achievements
            Achievement(
                title: "First Steps",
                description: "Complete your first workout",
                category: .milestones,
                type: .milestone,
                requirement: AchievementRequirement(targetValue: 1),
                badge: AchievementBadge(iconName: "figure.walk", backgroundColor: "#34C759", borderColor: "#30D158"),
                points: 50,
                rarity: .common
            ),
            
            Achievement(
                title: "Week Warrior",
                description: "Complete 7 consecutive days of workouts",
                category: .consistency,
                type: .streak,
                requirement: AchievementRequirement(targetValue: 7, consecutiveRequired: true),
                badge: AchievementBadge(iconName: "calendar.badge.checkmark", backgroundColor: "#007AFF", borderColor: "#34AADC"),
                points: 200,
                rarity: .uncommon
            ),
            
            Achievement(
                title: "Iron Will",
                description: "Complete 30 consecutive days of workouts",
                category: .consistency,
                type: .streak,
                requirement: AchievementRequirement(targetValue: 30, consecutiveRequired: true),
                badge: AchievementBadge(iconName: "flame.fill", backgroundColor: "#FF3B30", borderColor: "#FF2D92", glowEffect: true),
                points: 1000,
                rarity: .epic
            ),
            
            // Volume Achievements
            Achievement(
                title: "Century Club",
                description: "Complete 100 total workouts",
                category: .milestones,
                type: .count,
                requirement: AchievementRequirement(targetValue: 100, timeframe: .allTime),
                badge: AchievementBadge(iconName: "100.square.fill", backgroundColor: "#AF52DE", borderColor: "#FF2D92"),
                points: 500,
                rarity: .rare
            ),
            
            Achievement(
                title: "Dedication Master",
                description: "Complete 365 total workouts",
                category: .dedication,
                type: .count,
                requirement: AchievementRequirement(targetValue: 365, timeframe: .allTime),
                badge: AchievementBadge(iconName: "star.fill", backgroundColor: "#FFD60A", borderColor: "#FFCC00", glowEffect: true, animation: .sparkle),
                points: 2000,
                rarity: .legendary
            ),
            
            // Strength Achievements
            Achievement(
                title: "Getting Stronger",
                description: "Increase weight on any exercise by 25%",
                category: .strength,
                type: .performance,
                requirement: AchievementRequirement(targetValue: 25, metadata: ["type": "weight_increase_percentage"]),
                badge: AchievementBadge(iconName: "dumbbell.fill", backgroundColor: "#FF9500", borderColor: "#FF9F0A"),
                points: 150,
                rarity: .uncommon
            ),
            
            Achievement(
                title: "Powerhouse",
                description: "Lift over 1000 lbs total weight in a single workout",
                category: .strength,
                type: .performance,
                requirement: AchievementRequirement(targetValue: 1000, metadata: ["type": "total_weight_single_workout"]),
                badge: AchievementBadge(iconName: "bolt.fill", backgroundColor: "#FF3B30", borderColor: "#FF2D92", glowEffect: true),
                points: 400,
                rarity: .rare
            ),
            
            // Variety Achievements
            Achievement(
                title: "Well Rounded",
                description: "Work out all major muscle groups in a week",
                category: .variety,
                type: .frequency,
                requirement: AchievementRequirement(targetValue: 6, timeframe: .week, metadata: ["type": "muscle_groups"]),
                badge: AchievementBadge(iconName: "circle.hexagongrid.fill", backgroundColor: "#34C759", borderColor: "#30D158"),
                points: 300,
                rarity: .rare
            ),
            
            Achievement(
                title: "Exercise Explorer",
                description: "Complete workouts using 25 different exercises",
                category: .variety,
                type: .count,
                requirement: AchievementRequirement(targetValue: 25, metadata: ["type": "unique_exercises"]),
                badge: AchievementBadge(iconName: "map.fill", backgroundColor: "#007AFF", borderColor: "#34AADC"),
                points: 250,
                rarity: .uncommon
            ),
            
            // Endurance Achievements
            Achievement(
                title: "Marathon Session",
                description: "Complete a workout longer than 90 minutes",
                category: .endurance,
                type: .performance,
                requirement: AchievementRequirement(targetValue: 90, metadata: ["type": "workout_duration_minutes"]),
                badge: AchievementBadge(iconName: "clock.fill", backgroundColor: "#AF52DE", borderColor: "#FF2D92"),
                points: 200,
                rarity: .uncommon
            ),
            
            Achievement(
                title: "Endurance Beast",
                description: "Complete 10 hours of workouts in a single week",
                category: .endurance,
                type: .cumulative,
                requirement: AchievementRequirement(targetValue: 600, timeframe: .week, metadata: ["type": "total_workout_minutes"]),
                badge: AchievementBadge(iconName: "timer", backgroundColor: "#FF9500", borderColor: "#FF9F0A", glowEffect: true),
                points: 600,
                rarity: .epic
            )
        ]
        
        userStats = UserAchievementStats(
            totalPoints: calculateTotalPoints(),
            level: calculateUserLevel(),
            experienceToNextLevel: calculateExperienceToNextLevel(),
            totalAchievements: allAchievements.count,
            earnedAchievements: allAchievements.filter { $0.isEarned }.count,
            commonAchievements: allAchievements.filter { $0.rarity == .common && $0.isEarned }.count,
            uncommonAchievements: allAchievements.filter { $0.rarity == .uncommon && $0.isEarned }.count,
            rareAchievements: allAchievements.filter { $0.rarity == .rare && $0.isEarned }.count,
            epicAchievements: allAchievements.filter { $0.rarity == .epic && $0.isEarned }.count,
            legendaryAchievements: allAchievements.filter { $0.rarity == .legendary && $0.isEarned }.count,
            recentlyEarned: recentlyEarned,
            nearCompletion: allAchievements.filter { !$0.isEarned && $0.progress > 0.7 }
        )
    }
    
    private func evaluateAchievements(sessions: [WorkoutSession]) async {
        var updatedAchievements: [Achievement] = []
        
        for achievement in allAchievements {
            let updatedAchievement = checkAchievement(achievement, sessions: sessions)
            updatedAchievements.append(updatedAchievement)
        }
        
        allAchievements = updatedAchievements
        
        // Update user stats
        userStats = UserAchievementStats(
            totalPoints: calculateTotalPoints(),
            level: calculateUserLevel(),
            experienceToNextLevel: calculateExperienceToNextLevel(),
            totalAchievements: allAchievements.count,
            earnedAchievements: allAchievements.filter { $0.isEarned }.count,
            commonAchievements: allAchievements.filter { $0.rarity == .common && $0.isEarned }.count,
            uncommonAchievements: allAchievements.filter { $0.rarity == .uncommon && $0.isEarned }.count,
            rareAchievements: allAchievements.filter { $0.rarity == .rare && $0.isEarned }.count,
            epicAchievements: allAchievements.filter { $0.rarity == .epic && $0.isEarned }.count,
            legendaryAchievements: allAchievements.filter { $0.rarity == .legendary && $0.isEarned }.count,
            recentlyEarned: recentlyEarned,
            nearCompletion: allAchievements.filter { !$0.isEarned && $0.progress > 0.7 }
        )
    }
    
    private func calculateProgress(for achievement: Achievement, sessions: [WorkoutSession]) -> Double {
        let requirement = achievement.requirement
        
        switch achievement.type {
        case .milestone:
            return sessions.isEmpty ? 0.0 : 1.0
            
        case .count:
            let relevantSessions = filterSessions(sessions, for: requirement)
            return min(1.0, Double(relevantSessions.count) / requirement.targetValue)
            
        case .streak:
            let streaks = calculateStreaks(sessions: sessions, requirement: requirement)
            return min(1.0, Double(streaks.current) / requirement.targetValue)
            
        case .cumulative:
            let total = calculateCumulativeValue(sessions: sessions, requirement: requirement)
            return min(1.0, total / requirement.targetValue)
            
        case .frequency:
            let frequencyScore = calculateFrequencyScore(sessions: sessions, requirement: requirement)
            return min(1.0, frequencyScore / requirement.targetValue)
            
        case .performance:
            let performanceValue = calculatePerformanceValue(sessions: sessions, requirement: requirement)
            return min(1.0, performanceValue / requirement.targetValue)
        }
    }
    
    private func filterSessions(_ sessions: [WorkoutSession], for requirement: AchievementRequirement) -> [WorkoutSession] {
        var filtered = sessions
        
        // Filter by timeframe
        if let timeframe = requirement.timeframe {
            let cutoffDate = Calendar.current.date(byAdding: timeframeToDateComponent(timeframe), value: -1, to: Date()) ?? Date.distantPast
            filtered = filtered.filter { ($0.startTime ?? Date.distantPast) >= cutoffDate }
        }
        
        // Filter by exercise types
        if let exerciseTypes = requirement.exerciseTypes {
            // TODO: Implement exercise type filtering
        }
        
        // Filter by muscle groups
        if let muscleGroups = requirement.muscleGroups {
            // TODO: Implement muscle group filtering
        }
        
        return filtered
    }
    
    private func calculateStreaks(sessions: [WorkoutSession], requirement: AchievementRequirement) -> (longest: Int, current: Int) {
        guard !sessions.isEmpty else { return (0, 0) }
        
        let calendar = Calendar.current
        let sortedSessions = sessions.sorted { ($0.startTime ?? Date.distantPast) < ($1.startTime ?? Date.distantPast) }
        
        var longestStreak = 0
        var currentStreak = 0
        var streakCount = 0
        var lastWorkoutDate: Date?
        
        for session in sortedSessions {
            guard let workoutDate = session.startTime else { continue }
            let workoutDay = calendar.startOfDay(for: workoutDate)
            
            if let lastDate = lastWorkoutDate {
                let daysBetween = calendar.dateComponents([.day], from: lastDate, to: workoutDay).day ?? 0
                
                if daysBetween == 1 {
                    streakCount += 1
                } else if daysBetween > 1 {
                    longestStreak = max(longestStreak, streakCount)
                    streakCount = 1
                }
            } else {
                streakCount = 1
            }
            
            lastWorkoutDate = workoutDay
        }
        
        longestStreak = max(longestStreak, streakCount)
        
        // Calculate current streak
        if let lastDate = lastWorkoutDate {
            let daysSinceLastWorkout = calendar.dateComponents([.day], from: lastDate, to: calendar.startOfDay(for: Date())).day ?? 0
            currentStreak = daysSinceLastWorkout <= 1 ? streakCount : 0
        }
        
        return (longestStreak, currentStreak)
    }
    
    private func calculateCumulativeValue(sessions: [WorkoutSession], requirement: AchievementRequirement) -> Double {
        guard let metadata = requirement.metadata,
              let type = metadata["type"] else { return 0.0 }
        
        switch type {
        case "total_workout_minutes":
            return sessions.reduce(0) { total, session in
                total + Double(session.totalDuration) / 60.0
            }
        case "total_weight_lifted":
            // TODO: Implement total weight calculation
            return 0.0
        default:
            return 0.0
        }
    }
    
    private func calculateFrequencyScore(sessions: [WorkoutSession], requirement: AchievementRequirement) -> Double {
        // TODO: Implement frequency-based achievements
        return 0.0
    }
    
    private func calculatePerformanceValue(sessions: [WorkoutSession], requirement: AchievementRequirement) -> Double {
        guard let metadata = requirement.metadata,
              let type = metadata["type"] else { return 0.0 }
        
        switch type {
        case "workout_duration_minutes":
            let maxDuration = sessions.compactMap { $0.totalDuration }.max() ?? 0
            return Double(maxDuration) / 60.0
        case "total_weight_single_workout":
            // TODO: Implement single workout weight calculation
            return 0.0
        case "weight_increase_percentage":
            // TODO: Implement weight increase calculation
            return 0.0
        default:
            return 0.0
        }
    }
    
    private func timeframeToDateComponent(_ timeframe: TimeFrame) -> Calendar.Component {
        switch timeframe {
        case .day:
            return .day
        case .week:
            return .weekOfYear
        case .month:
            return .month
        case .quarter:
            return .quarter
        case .year:
            return .year
        case .allTime:
            return .year
        }
    }
    
    private func calculateTotalPoints() -> Int {
        return allAchievements.filter { $0.isEarned }.reduce(0) { $0 + $1.points }
    }
    
    private func calculateUserLevel() -> Int {
        return max(1, calculateTotalPoints() / 1000 + 1)
    }
    
    private func calculateExperienceToNextLevel() -> Int {
        let currentLevel = calculateUserLevel()
        let pointsForNextLevel = currentLevel * 1000
        return pointsForNextLevel - calculateTotalPoints()
    }
    
    private func fetchAllWorkoutSessions() async throws -> [WorkoutSession] {
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
                request.predicate = NSPredicate(format: "isCompleted == YES")
                request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.startTime, ascending: true)]
                
                do {
                    let sessions = try self.context.fetch(request)
                    continuation.resume(returning: sessions)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func scheduleAchievementNotification(_ achievement: Achievement) {
        // TODO: Implement local notification for achievement unlock
        print("🏆 Achievement Unlocked: \(achievement.title)")
    }
    
    private func saveUserProgress() {
        // Save achievement progress to UserDefaults
        if let encoded = try? JSONEncoder().encode(allAchievements) {
            userDefaults.set(encoded, forKey: "user_achievements")
        }
        
        if let statsEncoded = try? JSONEncoder().encode(userStats) {
            userDefaults.set(statsEncoded, forKey: "user_achievement_stats")
        }
    }
    
    private func loadUserProgress() {
        // Load achievement progress from UserDefaults
        if let data = userDefaults.data(forKey: "user_achievements"),
           let loaded = try? JSONDecoder().decode([Achievement].self, from: data) {
            allAchievements = loaded
        }
        
        if let statsData = userDefaults.data(forKey: "user_achievement_stats"),
           let loadedStats = try? JSONDecoder().decode(UserAchievementStats.self, from: statsData) {
            userStats = loadedStats
        }
    }
}

// MARK: - Static Achievement Definitions

extension AchievementSystem {
    static let allAchievements: [Achievement] = [
        Achievement(
            title: "First Steps",
            description: "Complete your first workout",
            category: .milestones,
            type: .milestone,
            requirement: AchievementRequirement(targetValue: 1),
            badge: AchievementBadge(iconName: "figure.walk", backgroundColor: "#34C759", borderColor: "#30D158"),
            points: 50,
            rarity: .common
        )
        // Add other achievements as needed
    ]
}
