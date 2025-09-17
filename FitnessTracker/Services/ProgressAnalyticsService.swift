import Foundation
import CoreData
import SwiftUI

/// Service for generating progress analytics and chart data
class ProgressAnalyticsService: ObservableObject {
    private let context: NSManagedObjectContext
    private let calendar = Calendar.current
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    // MARK: - Progress Summary
    
    /// Generates overall progress summary for the user
    func generateProgressSummary(timeRange: TimeRange = .month) async throws -> ProgressSummary {
        let dateInterval = timeRange.dateRange
        
        let workoutSessions = try await fetchWorkoutSessions(in: dateInterval)
        let achievements = try await fetchUserAchievements()
        
        let totalWorkouts = workoutSessions.count
        let totalWorkoutTime = workoutSessions.reduce(0) { $0 + TimeInterval($1.totalDuration) }
        let averageWorkoutDuration = totalWorkouts > 0 ? totalWorkoutTime / Double(totalWorkouts) : 0
        
        let strengthData = try await generateStrengthProgressionData(timeRange: timeRange)
        let strongestExercises = Array(strengthData.prefix(5))
        let mostImproved = strengthData.filter { $0.hasImprovement }.prefix(5)
        
        let frequencyData = try await generateWorkoutFrequencyData(timeRange: timeRange)
        let consistencyScore = frequencyData.consistencyScore
        
        let currentWeek = calendar.dateInterval(of: .weekOfYear, for: Date())!
        let currentWeekWorkouts = try await fetchWorkoutSessions(in: currentWeek).count
        
        let earnedAchievements = achievements.filter { $0.isEarned }
        let nextMilestones = achievements.filter { !$0.isEarned && $0.progress > 0.5 }.prefix(3)
        
        return ProgressSummary(
            totalWorkouts: totalWorkouts,
            totalWorkoutTime: totalWorkoutTime,
            averageWorkoutDuration: averageWorkoutDuration,
            strongestExercises: strongestExercises,
            mostImprovedExercises: Array(mostImproved),
            consistencyScore: consistencyScore,
            currentWeekWorkouts: currentWeekWorkouts,
            targetWeeklyWorkouts: 3, // TODO: Make this user configurable
            achievementsEarned: earnedAchievements,
            nextMilestones: Array(nextMilestones)
        )
    }
    
    // MARK: - Strength Progression Analytics
    
    /// Generates strength progression data for all exercises
    func generateStrengthProgressionData(timeRange: TimeRange = .threeMonths) async throws -> [StrengthProgressionData] {
        let dateInterval = timeRange.dateRange
        let workoutSessions = try await fetchWorkoutSessions(in: dateInterval)
        
        var exerciseProgressMap: [UUID: StrengthProgressionData] = [:]
        
        for session in workoutSessions {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { continue }
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let exerciseId = exercise.id,
                      let performance = sessionExercise.actualPerformance as? [SetPerformance] else { continue }
                
                let exerciseName = exercise.name ?? "Unknown Exercise"
                let muscleGroups = (exercise.primaryMuscleGroups as? [String])?.compactMap { MuscleGroup(rawValue: $0) } ?? []
                
                // Calculate max weight for this session
                let maxWeight = performance.compactMap { $0.weight }.max() ?? 0
                
                if var existingData = exerciseProgressMap[exerciseId] {
                    // Add new data point
                    let dataPoint = ProgressDataPoint(
                        date: session.startTime ?? Date(),
                        value: maxWeight,
                        metadata: [
                            "sessionId": session.id?.uuidString ?? "",
                            "totalSets": performance.count,
                            "totalReps": performance.reduce(0) { $0 + $1.reps }
                        ]
                    )
                    
                    var updatedDataPoints = existingData.dataPoints
                    updatedDataPoints.append(dataPoint)
                    updatedDataPoints.sort { $0.date < $1.date }
                    
                    let currentMax = updatedDataPoints.compactMap { $0.value }.max() ?? 0
                    let previousMax = existingData.currentMaxWeight ?? 0
                    let progressPercentage = previousMax > 0 ? ((currentMax - previousMax) / previousMax) * 100 : 0
                    
                    exerciseProgressMap[exerciseId] = StrengthProgressionData(
                        exerciseName: exerciseName,
                        exerciseId: exerciseId,
                        muscleGroups: muscleGroups,
                        dataPoints: updatedDataPoints,
                        currentMaxWeight: currentMax,
                        previousMaxWeight: previousMax,
                        progressPercentage: progressPercentage,
                        totalSessions: updatedDataPoints.count
                    )
                } else {
                    // Create new entry
                    let dataPoint = ProgressDataPoint(
                        date: session.startTime ?? Date(),
                        value: maxWeight,
                        metadata: [
                            "sessionId": session.id?.uuidString ?? "",
                            "totalSets": performance.count,
                            "totalReps": performance.reduce(0) { $0 + $1.reps }
                        ]
                    )
                    
                    exerciseProgressMap[exerciseId] = StrengthProgressionData(
                        exerciseName: exerciseName,
                        exerciseId: exerciseId,
                        muscleGroups: muscleGroups,
                        dataPoints: [dataPoint],
                        currentMaxWeight: maxWeight,
                        previousMaxWeight: nil,
                        progressPercentage: 0,
                        totalSessions: 1
                    )
                }
            }
        }
        
        return Array(exerciseProgressMap.values).sorted { $0.progressPercentage > $1.progressPercentage }
    }
    
    /// Generates strength progression chart data for a specific exercise
    func generateExerciseProgressionChart(exerciseId: UUID, timeRange: TimeRange = .threeMonths) async throws -> ChartData {
        let strengthData = try await generateStrengthProgressionData(timeRange: timeRange)
        
        guard let exerciseData = strengthData.first(where: { $0.exerciseId == exerciseId }) else {
            throw AnalyticsError.exerciseNotFound
        }
        
        let chartDataPoints = exerciseData.dataPoints.map { point in
            ChartDataPoint(
                date: point.date,
                value: point.value,
                label: "\(Int(point.value)) lbs",
                metadata: ChartDataMetadata(
                    exerciseName: exerciseData.exerciseName,
                    workoutId: UUID(uuidString: point.metadata?["sessionId"] as? String ?? "") ?? UUID()
                )
            )
        }
        
        let summary = ChartSummary(
            totalValue: chartDataPoints.reduce(0) { $0 + $1.value },
            averageValue: chartDataPoints.isEmpty ? 0 : chartDataPoints.reduce(0) { $0 + $1.value } / Double(chartDataPoints.count),
            minValue: chartDataPoints.compactMap { $0.value }.min() ?? 0,
            maxValue: chartDataPoints.compactMap { $0.value }.max() ?? 0,
            changeFromPrevious: exerciseData.currentMaxWeight ?? 0 - (exerciseData.previousMaxWeight ?? 0),
            changePercentage: exerciseData.progressPercentage,
            trend: exerciseData.hasImprovement ? .up : .stable,
            keyInsights: generateStrengthInsights(data: exerciseData)
        )
        
        return ChartData(
            title: exerciseData.exerciseName,
            subtitle: "Strength Progression",
            dataPoints: chartDataPoints,
            config: FitnessChartTemplates.strengthProgression(exerciseName: exerciseData.exerciseName),
            summary: summary
        )
    }
    
    // MARK: - Workout Frequency Analytics
    
    /// Generates workout frequency data and analytics
    func generateWorkoutFrequencyData(timeRange: TimeRange = .month) async throws -> WorkoutFrequencyData {
        let dateInterval = timeRange.dateRange
        let workoutSessions = try await fetchWorkoutSessions(in: dateInterval)
        
        let totalWorkouts = workoutSessions.count
        let totalWeeks = calendar.dateComponents([.weekOfYear], from: dateInterval.start, to: dateInterval.end).weekOfYear ?? 1
        let averageWorkoutsPerWeek = Double(totalWorkouts) / Double(max(totalWeeks, 1))
        
        // Calculate consistency score (0-100)
        let targetWorkoutsPerWeek = 3.0
        let consistencyScore = min(100, (averageWorkoutsPerWeek / targetWorkoutsPerWeek) * 100)
        
        // Calculate streaks
        let (longestStreak, currentStreak) = calculateWorkoutStreaks(sessions: workoutSessions)
        
        // Generate weekly distribution
        let weeklyDistribution = generateWeeklyFrequencyDistribution(sessions: workoutSessions, dateInterval: dateInterval)
        
        // Generate monthly distribution
        let monthlyDistribution = generateMonthlyFrequencyDistribution(sessions: workoutSessions, dateInterval: dateInterval)
        
        return WorkoutFrequencyData(
            timeRange: timeRange,
            totalWorkouts: totalWorkouts,
            averageWorkoutsPerWeek: averageWorkoutsPerWeek,
            consistencyScore: consistencyScore,
            longestStreak: longestStreak,
            currentStreak: currentStreak,
            weeklyDistribution: weeklyDistribution,
            monthlyDistribution: monthlyDistribution
        )
    }
    
    /// Generates workout frequency chart data
    func generateWorkoutFrequencyChart(timeRange: TimeRange = .month) async throws -> ChartData {
        let frequencyData = try await generateWorkoutFrequencyData(timeRange: timeRange)
        
        let chartDataPoints = frequencyData.weeklyDistribution.map { weekData in
            ChartDataPoint(
                date: weekData.weekStartDate,
                value: Double(weekData.workoutCount),
                label: "\(weekData.workoutCount) workouts"
            )
        }
        
        let summary = ChartSummary(
            totalValue: Double(frequencyData.totalWorkouts),
            averageValue: frequencyData.averageWorkoutsPerWeek,
            minValue: Double(frequencyData.weeklyDistribution.map { $0.workoutCount }.min() ?? 0),
            maxValue: Double(frequencyData.weeklyDistribution.map { $0.workoutCount }.max() ?? 0),
            changeFromPrevious: 0, // TODO: Calculate change from previous period
            changePercentage: 0,
            trend: frequencyData.currentStreak > 0 ? .up : .stable,
            keyInsights: generateFrequencyInsights(data: frequencyData)
        )
        
        return ChartData(
            title: "Workout Frequency",
            subtitle: timeRange.displayName,
            dataPoints: chartDataPoints,
            config: FitnessChartTemplates.workoutFrequency(),
            summary: summary
        )
    }
    
    // MARK: - Muscle Group Analytics
    
    /// Generates muscle group progress data
    func generateMuscleGroupProgress(timeRange: TimeRange = .month) async throws -> [MuscleGroupProgress] {
        let dateInterval = timeRange.dateRange
        let workoutSessions = try await fetchWorkoutSessions(in: dateInterval)
        
        var muscleGroupStats: [MuscleGroup: (volume: Double, frequency: Int, lastWorked: Date?)] = [:]
        
        for session in workoutSessions {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { continue }
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let primaryMuscles = exercise.primaryMuscleGroups as? [String],
                      let performance = sessionExercise.actualPerformance as? [SetPerformance] else { continue }
                
                let sessionDate = session.startTime ?? Date()
                
                for muscleString in primaryMuscles {
                    guard let muscle = MuscleGroup(rawValue: muscleString) else { continue }
                    
                    let sessionVolume = performance.reduce(0) { total, set in
                        let weight = set.weight ?? 0
                        let reps = Double(set.reps)
                        return total + (weight * reps)
                    }
                    
                    if var existing = muscleGroupStats[muscle] {
                        existing.volume += sessionVolume
                        existing.frequency += 1
                        existing.lastWorked = max(existing.lastWorked ?? Date.distantPast, sessionDate)
                        muscleGroupStats[muscle] = existing
                    } else {
                        muscleGroupStats[muscle] = (volume: sessionVolume, frequency: 1, lastWorked: sessionDate)
                    }
                }
            }
        }
        
        return muscleGroupStats.map { muscle, stats in
            let averageIntensity = stats.frequency > 0 ? stats.volume / Double(stats.frequency) : 0
            let trend: ProgressTrend = stats.frequency > 2 ? .improving : stats.frequency > 0 ? .stable : .noData
            
            return MuscleGroupProgress(
                muscleGroup: muscle,
                totalVolume: stats.volume,
                averageIntensity: averageIntensity,
                workoutFrequency: stats.frequency,
                strengthGains: 0, // TODO: Calculate gains based on progression
                lastWorkedOut: stats.lastWorked,
                progressTrend: trend
            )
        }.sorted { $0.totalVolume > $1.totalVolume }
    }
    
    // MARK: - Private Helper Methods
    
    private func fetchWorkoutSessions(in dateInterval: DateInterval) async throws -> [WorkoutSession] {
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
                request.predicate = NSPredicate(
                    format: "startTime >= %@ AND startTime <= %@ AND isCompleted == YES",
                    dateInterval.start as NSDate,
                    dateInterval.end as NSDate
                )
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
    
    private func fetchUserAchievements() async throws -> [Achievement] {
        // TODO: Implement achievement fetching from Core Data or UserDefaults
        return AchievementSystem.allAchievements
    }
    
    private func calculateWorkoutStreaks(sessions: [WorkoutSession]) -> (longest: Int, current: Int) {
        guard !sessions.isEmpty else { return (0, 0) }
        
        let sortedSessions = sessions.sorted { ($0.startTime ?? Date.distantPast) < ($1.startTime ?? Date.distantPast) }
        let today = Date()
        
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
                    // Consecutive day
                    streakCount += 1
                } else if daysBetween > 1 {
                    // Streak broken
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
            let daysSinceLastWorkout = calendar.dateComponents([.day], from: lastDate, to: calendar.startOfDay(for: today)).day ?? 0
            currentStreak = daysSinceLastWorkout <= 1 ? streakCount : 0
        }
        
        return (longestStreak, currentStreak)
    }
    
    private func generateWeeklyFrequencyDistribution(sessions: [WorkoutSession], dateInterval: DateInterval) -> [WeeklyFrequencyData] {
        var weeklyData: [Date: Int] = [:]
        
        for session in sessions {
            guard let startTime = session.startTime else { continue }
            let weekStart = calendar.dateInterval(of: .weekOfYear, for: startTime)?.start ?? startTime
            weeklyData[weekStart, default: 0] += 1
        }
        
        return weeklyData.map { weekStart, count in
            WeeklyFrequencyData(
                weekStartDate: weekStart,
                workoutCount: count,
                targetWorkouts: 3,
                completionPercentage: Double(count) / 3.0 * 100
            )
        }.sorted { $0.weekStartDate < $1.weekStartDate }
    }
    
    private func generateMonthlyFrequencyDistribution(sessions: [WorkoutSession], dateInterval: DateInterval) -> [MonthlyFrequencyData] {
        var monthlyData: [Date: (count: Int, totalDuration: TimeInterval)] = [:]
        
        for session in sessions {
            guard let startTime = session.startTime else { continue }
            let monthStart = calendar.dateInterval(of: .month, for: startTime)?.start ?? startTime
            let duration = TimeInterval(session.totalDuration)
            
            if var existing = monthlyData[monthStart] {
                existing.count += 1
                existing.totalDuration += duration
                monthlyData[monthStart] = existing
            } else {
                monthlyData[monthStart] = (count: 1, totalDuration: duration)
            }
        }
        
        return monthlyData.map { monthStart, data in
            let weeksInMonth = calendar.range(of: .weekOfMonth, in: .month, for: monthStart)?.count ?? 4
            let averagePerWeek = Double(data.count) / Double(weeksInMonth)
            
            return MonthlyFrequencyData(
                monthDate: monthStart,
                workoutCount: data.count,
                averagePerWeek: averagePerWeek,
                totalDuration: data.totalDuration
            )
        }.sorted { $0.monthDate < $1.monthDate }
    }
    
    private func generateStrengthInsights(data: StrengthProgressionData) -> [String] {
        var insights: [String] = []
        
        if data.hasImprovement {
            insights.append("💪 Great progress! Your max weight has increased")
        }
        
        if data.totalSessions >= 10 {
            insights.append("🔥 Consistent training with \(data.totalSessions) sessions")
        }
        
        if data.progressPercentage > 20 {
            insights.append("🚀 Excellent \(Int(data.progressPercentage))% improvement!")
        }
        
        return insights
    }
    
    private func generateFrequencyInsights(data: WorkoutFrequencyData) -> [String] {
        var insights: [String] = []
        
        if data.consistencyScore >= 80 {
            insights.append("🎯 Excellent consistency! Keep it up!")
        } else if data.consistencyScore >= 60 {
            insights.append("👍 Good consistency, aim for more regular workouts")
        }
        
        if data.currentStreak > 7 {
            insights.append("🔥 Amazing streak! \(data.currentStreak) days in a row")
        }
        
        if data.averageWorkoutsPerWeek < 2 {
            insights.append("💡 Consider adding more weekly workouts for better results")
        }
        
        return insights
    }
}

// MARK: - Analytics Errors

enum AnalyticsError: LocalizedError {
    case exerciseNotFound
    case insufficientData
    case invalidTimeRange
    
    var errorDescription: String? {
        switch self {
        case .exerciseNotFound:
            return "Exercise not found in the specified time range"
        case .insufficientData:
            return "Insufficient data to generate analytics"
        case .invalidTimeRange:
            return "Invalid time range specified"
        }
    }
}
