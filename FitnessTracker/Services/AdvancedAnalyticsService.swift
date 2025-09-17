import Foundation
import CoreData
import SwiftUI

@Observable
class AdvancedAnalyticsService {
    private let context: NSManagedObjectContext
    private let calendar = Calendar.current
    private(set) var isGenerating = false
    private(set) var error: Error?
    
    static let shared = AdvancedAnalyticsService(context: PersistenceController.shared.container.viewContext)
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    // MARK: - Main Analytics Generation
    
    func generateAdvancedAnalytics(timeFrame: AnalyticsTimeFrame) async throws -> AdvancedAnalyticsDashboard {
        isGenerating = true
        error = nil
        
        do {
            let dateInterval = timeFrame.dateRange
            let workoutSessions = try await fetchWorkoutSessions(in: dateInterval)
            
            // Generate all analytics components
            let workoutMetrics = await generateWorkoutMetrics(sessions: workoutSessions, timeFrame: timeFrame)
            let strengthAnalytics = await generateStrengthAnalytics(sessions: workoutSessions, timeFrame: timeFrame)
            let volumeAnalytics = await generateVolumeAnalytics(sessions: workoutSessions, timeFrame: timeFrame)
            let recoveryAnalytics = await generateRecoveryAnalytics(sessions: workoutSessions, timeFrame: timeFrame)
            let personalRecords = await generatePersonalRecordsAnalytics(sessions: workoutSessions, timeFrame: timeFrame)
            
            let dashboard = AdvancedAnalyticsDashboard(
                timeFrame: timeFrame,
                workoutMetrics: workoutMetrics,
                strengthAnalytics: strengthAnalytics,
                volumeAnalytics: volumeAnalytics,
                recoveryAnalytics: recoveryAnalytics,
                personalRecords: personalRecords,
                generatedAt: Date()
            )
            
            isGenerating = false
            return dashboard
            
        } catch {
            self.error = error
            isGenerating = false
            throw error
        }
    }
    
    // MARK: - Workout Performance Metrics
    
    private func generateWorkoutMetrics(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> WorkoutPerformanceMetrics {
        let completedSessions = sessions.filter { $0.isCompleted }
        let totalWorkouts = completedSessions.count
        
        let totalWorkoutTime = completedSessions.reduce(0) { total, session in
            total + TimeInterval(session.totalDuration)
        }
        
        let averageWorkoutDuration = totalWorkouts > 0 ? totalWorkoutTime / Double(totalWorkouts) : 0
        
        // Calculate workout frequency (workouts per week)
        let timeFrameDays = timeFrame.dateRange.duration / (24 * 60 * 60)
        let weeks = max(timeFrameDays / 7, 1)
        let workoutFrequency = Double(totalWorkouts) / weeks
        
        // Calculate consistency score
        let consistencyScore = await calculateConsistencyScore(sessions: completedSessions, timeFrame: timeFrame)
        
        // Calculate completion rate
        let totalSessions = sessions.count
        let completionRate = totalSessions > 0 ? Double(totalWorkouts) / Double(totalSessions) : 0
        
        // Calculate average intensity (placeholder - would need heart rate data)
        let averageIntensity = 0.75 // Placeholder
        
        // Estimate calories burned
        let caloriesBurned = completedSessions.reduce(0) { total, session in
            total + estimateCaloriesBurned(for: session)
        }
        
        // Count personal records
        let personalRecords = await countPersonalRecords(sessions: completedSessions)
        
        // Calculate improvement rate
        let improvementRate = await calculateImprovementRate(sessions: completedSessions, timeFrame: timeFrame)
        
        return WorkoutPerformanceMetrics(
            totalWorkouts: totalWorkouts,
            totalWorkoutTime: totalWorkoutTime,
            averageWorkoutDuration: averageWorkoutDuration,
            workoutFrequency: workoutFrequency,
            consistencyScore: consistencyScore,
            completionRate: completionRate,
            averageIntensity: averageIntensity,
            caloriesBurned: caloriesBurned,
            personalRecords: personalRecords,
            improvementRate: improvementRate
        )
    }
    
    // MARK: - Strength Progression Analytics
    
    private func generateStrengthAnalytics(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> StrengthProgressionAnalytics {
        var exerciseProgressMap: [UUID: StrengthProgressionAnalytics.ExerciseProgression] = [:]
        var muscleGroupStats: [MuscleGroup: (volume: Double, sessions: Int, lastWorked: Date?)] = [:]
        
        for session in sessions.filter({ $0.isCompleted }) {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { continue }
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let exerciseId = exercise.id,
                      let performance = sessionExercise.actualPerformance as? [SetPerformance] else { continue }
                
                // Track exercise progression
                let maxWeight = performance.compactMap { $0.weight }.max() ?? 0
                if maxWeight > 0 {
                    if var existing = exerciseProgressMap[exerciseId] {
                        existing.currentWeight = max(existing.currentWeight, maxWeight)
                        existing.totalSessions += 1
                        exerciseProgressMap[exerciseId] = existing
                    } else {
                        exerciseProgressMap[exerciseId] = StrengthProgressionAnalytics.ExerciseProgression(
                            exerciseId: exerciseId,
                            exerciseName: exercise.safeName,
                            startingWeight: maxWeight,
                            currentWeight: maxWeight,
                            progressionRate: 0,
                            totalSessions: 1,
                            lastImprovement: session.startTime,
                            plateau: false,
                            projectedMax: maxWeight * 1.1
                        )
                    }
                }
                
                // Track muscle group stats
                if let primaryMuscles = exercise.primaryMuscleGroups as? [String] {
                    for muscleString in primaryMuscles {
                        guard let muscle = MuscleGroup(rawValue: muscleString) else { continue }
                        
                        let sessionVolume = performance.reduce(0) { total, set in
                            let weight = set.weight ?? 0
                            let reps = Double(set.reps)
                            return total + (weight * reps)
                        }
                        
                        if var existing = muscleGroupStats[muscle] {
                            existing.volume += sessionVolume
                            existing.sessions += 1
                            existing.lastWorked = max(existing.lastWorked ?? Date.distantPast, session.startTime ?? Date())
                            muscleGroupStats[muscle] = existing
                        } else {
                            muscleGroupStats[muscle] = (volume: sessionVolume, sessions: 1, lastWorked: session.startTime)
                        }
                    }
                }
            }
        }
        
        // Convert to final format
        let exerciseProgressions = Array(exerciseProgressMap.values)
        let overallStrengthGain = exerciseProgressions.reduce(0) { $0 + $1.gainPercentage } / max(Double(exerciseProgressions.count), 1)
        
        // Determine strongest and weakest muscle groups
        let muscleGroupStrengths = muscleGroupStats.map { muscle, stats in
            let averageIntensity = stats.volume / Double(stats.sessions)
            let progressionRate = 0.0 // Placeholder - would need historical data
            let strengthRating: StrengthProgressionAnalytics.MuscleGroupStrength.StrengthRating = 
                averageIntensity > 1000 ? .excellent :
                averageIntensity > 500 ? .good :
                averageIntensity > 250 ? .average : .needsWork
            
            return StrengthProgressionAnalytics.MuscleGroupStrength(
                muscleGroup: muscle,
                totalVolume: stats.volume,
                averageIntensity: averageIntensity,
                progressionRate: progressionRate,
                lastWorked: stats.lastWorked,
                strengthRating: strengthRating
            )
        }.sorted { $0.totalVolume > $1.totalVolume }
        
        let strongestMuscleGroups = Array(muscleGroupStrengths.prefix(3))
        let weakestMuscleGroups = Array(muscleGroupStrengths.suffix(3).reversed())
        
        // Identify plateaus and improving exercises
        let plateauExercises = exerciseProgressions.filter { $0.plateau }
        let improvingExercises = exerciseProgressions.filter { $0.gainPercentage > 5 }
        
        // Generate progression recommendations
        let recommendations = generateProgressionRecommendations(from: exerciseProgressions)
        
        return StrengthProgressionAnalytics(
            exerciseProgressions: exerciseProgressions,
            overallStrengthGain: overallStrengthGain,
            strongestMuscleGroups: strongestMuscleGroups,
            weekestMuscleGroups: weakestMuscleGroups,
            plateauExercises: plateauExercises,
            improvingExercises: improvingExercises,
            recommendedProgression: recommendations
        )
    }
    
    // MARK: - Volume Analytics
    
    private func generateVolumeAnalytics(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> VolumeAnalytics {
        let completedSessions = sessions.filter { $0.isCompleted }
        var totalVolume: Double = 0
        var volumeByMuscleGroup: [MuscleGroup: Double] = [:]
        var weeklyVolumes: [Double] = []
        
        // Calculate total volume and by muscle group
        for session in completedSessions {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { continue }
            
            var sessionVolume: Double = 0
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let performance = sessionExercise.actualPerformance as? [SetPerformance] else { continue }
                
                let exerciseVolume = performance.reduce(0) { total, set in
                    let weight = set.weight ?? 0
                    let reps = Double(set.reps)
                    return total + (weight * reps)
                }
                
                sessionVolume += exerciseVolume
                
                // Add to muscle group totals
                if let primaryMuscles = exercise.primaryMuscleGroups as? [String] {
                    for muscleString in primaryMuscles {
                        guard let muscle = MuscleGroup(rawValue: muscleString) else { continue }
                        volumeByMuscleGroup[muscle, default: 0] += exerciseVolume
                    }
                }
            }
            
            totalVolume += sessionVolume
        }
        
        // Calculate weekly averages
        let groupedByWeek = Dictionary(grouping: completedSessions) { session in
            guard let startTime = session.startTime else { return 0 }
            return calendar.component(.weekOfYear, from: startTime)
        }
        
        weeklyVolumes = groupedByWeek.values.map { weekSessions in
            weekSessions.reduce(0) { total, session in
                // Calculate session volume
                guard let exercises = session.exercises?.allObjects as? [SessionExercise] else { return total }
                let sessionVolume = exercises.reduce(0) { exerciseTotal, sessionExercise in
                    guard let performance = sessionExercise.actualPerformance as? [SetPerformance] else { return exerciseTotal }
                    return exerciseTotal + performance.reduce(0) { setTotal, set in
                        setTotal + ((set.weight ?? 0) * Double(set.reps))
                    }
                }
                return total + sessionVolume
            }
        }
        
        let weeklyVolumeAverage = weeklyVolumes.isEmpty ? 0 : weeklyVolumes.reduce(0, +) / Double(weeklyVolumes.count)
        let monthlyVolumeAverage = weeklyVolumeAverage * 4
        
        // Determine volume trend
        let volumeTrend: VolumeAnalytics.VolumeTrend
        if weeklyVolumes.count >= 3 {
            let recent = Array(weeklyVolumes.suffix(3))
            let earlier = Array(weeklyVolumes.prefix(max(3, weeklyVolumes.count - 3)))
            let recentAvg = recent.reduce(0, +) / Double(recent.count)
            let earlierAvg = earlier.reduce(0, +) / Double(earlier.count)
            
            if recentAvg > earlierAvg * 1.1 {
                volumeTrend = .increasing
            } else if recentAvg < earlierAvg * 0.9 {
                volumeTrend = .decreasing
            } else {
                volumeTrend = .stable
            }
        } else {
            volumeTrend = .stable
        }
        
        // Calculate volume distribution
        let upperBodyMuscles: [MuscleGroup] = [.chest, .upperBack, .shoulders, .biceps, .triceps, .forearms]
        let lowerBodyMuscles: [MuscleGroup] = [.quadriceps, .hamstrings, .glutes, .calves]
        let coreMuscles: [MuscleGroup] = [.abs, .obliques]
        
        let upperBodyVolume = upperBodyMuscles.reduce(0) { $0 + (volumeByMuscleGroup[$1] ?? 0) }
        let lowerBodyVolume = lowerBodyMuscles.reduce(0) { $0 + (volumeByMuscleGroup[$1] ?? 0) }
        let coreVolume = coreMuscles.reduce(0) { $0 + (volumeByMuscleGroup[$1] ?? 0) }
        let cardioVolume = 0.0 // Would need cardio tracking
        
        let volumeDistribution = VolumeAnalytics.VolumeDistribution(
            upperBody: upperBodyVolume,
            lowerBody: lowerBodyVolume,
            core: coreVolume,
            cardio: cardioVolume
        )
        
        return VolumeAnalytics(
            totalVolume: totalVolume,
            volumeByMuscleGroup: volumeByMuscleGroup,
            volumeTrend: volumeTrend,
            weeklyVolumeAverage: weeklyVolumeAverage,
            monthlyVolumeAverage: monthlyVolumeAverage,
            volumeDistribution: volumeDistribution,
            optimalVolumeRecommendation: weeklyVolumeAverage * 1.1
        )
    }
    
    // MARK: - Recovery Analytics
    
    private func generateRecoveryAnalytics(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> RecoveryAnalytics {
        let completedSessions = sessions.filter { $0.isCompleted }.sorted { 
            ($0.startTime ?? Date.distantPast) < ($1.startTime ?? Date.distantPast) 
        }
        
        var restPeriods: [TimeInterval] = []
        var muscleGroupLastWorked: [MuscleGroup: Date] = [:]
        
        // Calculate rest periods between workouts
        for i in 1..<completedSessions.count {
            if let previousEnd = completedSessions[i-1].endTime ?? completedSessions[i-1].startTime,
               let currentStart = completedSessions[i].startTime {
                restPeriods.append(currentStart.timeIntervalSince(previousEnd))
            }
        }
        
        let averageRestBetweenWorkouts = restPeriods.isEmpty ? 0 : restPeriods.reduce(0, +) / Double(restPeriods.count)
        let optimalRestTime: TimeInterval = 24 * 60 * 60 // 24 hours
        
        // Calculate recovery score based on rest periods
        let recoveryScore = min(averageRestBetweenWorkouts / optimalRestTime, 1.0)
        
        // Determine overtraining risk
        let overtrainingRisk: RecoveryAnalytics.OvertrainingRisk
        if averageRestBetweenWorkouts < 12 * 60 * 60 { // Less than 12 hours
            overtrainingRisk = .extreme
        } else if averageRestBetweenWorkouts < 18 * 60 * 60 { // Less than 18 hours
            overtrainingRisk = .high
        } else if averageRestBetweenWorkouts < 24 * 60 * 60 { // Less than 24 hours
            overtrainingRisk = .moderate
        } else {
            overtrainingRisk = .low
        }
        
        // Track muscle group recovery
        for session in completedSessions {
            guard let exercises = session.exercises?.allObjects as? [SessionExercise],
                  let sessionDate = session.startTime else { continue }
            
            for sessionExercise in exercises {
                guard let exercise = sessionExercise.exercise,
                      let primaryMuscles = exercise.primaryMuscleGroups as? [String] else { continue }
                
                for muscleString in primaryMuscles {
                    guard let muscle = MuscleGroup(rawValue: muscleString) else { continue }
                    muscleGroupLastWorked[muscle] = sessionDate
                }
            }
        }
        
        // Calculate muscle group recovery status
        let now = Date()
        let muscleGroupRecovery: [MuscleGroup: RecoveryAnalytics.RecoveryStatus] = muscleGroupLastWorked.mapValues { lastWorked in
            let hoursSinceWorked = now.timeIntervalSince(lastWorked) / 3600
            
            if hoursSinceWorked >= 72 {
                return .fullyRecovered
            } else if hoursSinceWorked >= 48 {
                return .partiallyRecovered
            } else if hoursSinceWorked >= 24 {
                return .needsRest
            } else {
                return .overworked
            }
        }
        
        // Generate rest day recommendations
        let restDayRecommendations: [RecoveryAnalytics.RestDayRecommendation] = muscleGroupRecovery.compactMap { muscle, status in
            guard status == .needsRest || status == .overworked else { return nil }
            
            let daysUntilReady = status == .overworked ? 2 : 1
            let reason = status == .overworked ? "Recently worked, needs more recovery time" : "Approaching optimal recovery window"
            
            return RecoveryAnalytics.RestDayRecommendation(
                muscleGroup: muscle,
                daysUntilReady: daysUntilReady,
                reason: reason,
                severity: status
            )
        }
        
        return RecoveryAnalytics(
            averageRestBetweenWorkouts: averageRestBetweenWorkouts,
            optimalRestTime: optimalRestTime,
            recoveryScore: recoveryScore,
            overtrainingRisk: overtrainingRisk,
            muscleGroupRecovery: muscleGroupRecovery,
            restDayRecommendations: restDayRecommendations
        )
    }
    
    // MARK: - Personal Records Analytics
    
    private func generatePersonalRecordsAnalytics(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> PersonalRecordsAnalytics {
        // This would require tracking historical personal records
        // For now, provide placeholder implementation
        
        let totalPRs = 0 // Would calculate from stored PR data
        let recentPRs: [PersonalRecordsAnalytics.PersonalRecord] = []
        let prsByMuscleGroup: [MuscleGroup: Int] = [:]
        let prFrequency = 0.0 // PRs per month
        let strengthGainVelocity = 0.0
        let plateauBreakthroughs: [PersonalRecordsAnalytics.PlateauBreakthrough] = []
        let upcomingPROpportunities: [PersonalRecordsAnalytics.PROpportunity] = []
        
        return PersonalRecordsAnalytics(
            totalPRs: totalPRs,
            recentPRs: recentPRs,
            prsByMuscleGroup: prsByMuscleGroup,
            prFrequency: prFrequency,
            strengthGainVelocity: strengthGainVelocity,
            plateauBreakthroughs: plateauBreakthroughs,
            upcomingPROpportunities: upcomingPROpportunities
        )
    }
    
    // MARK: - Helper Methods
    
    private func fetchWorkoutSessions(in dateInterval: DateInterval) async throws -> [WorkoutSession] {
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
                request.predicate = NSPredicate(
                    format: "startTime >= %@ AND startTime <= %@",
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
    
    private func calculateConsistencyScore(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> Double {
        let dateRange = timeFrame.dateRange
        let totalDays = Int(dateRange.duration / (24 * 60 * 60))
        let workoutDays = Set(sessions.compactMap { session -> Date? in
            guard let startTime = session.startTime else { return nil }
            return calendar.startOfDay(for: startTime)
        }).count
        
        return Double(workoutDays) / Double(totalDays)
    }
    
    private func estimateCaloriesBurned(for session: WorkoutSession) -> Int {
        let baseMET = 6.0 // METs for strength training
        let durationHours = Double(session.totalDuration) / 3600.0
        let weight = 70.0 // kg, would get from user profile
        return Int(baseMET * weight * durationHours)
    }
    
    private func countPersonalRecords(sessions: [WorkoutSession]) async -> Int {
        // Would implement PR detection logic
        return 0
    }
    
    private func calculateImprovementRate(sessions: [WorkoutSession], timeFrame: AnalyticsTimeFrame) async -> Double {
        // Would calculate improvement rate based on weight progression
        return 0.0
    }
    
    private func generateProgressionRecommendations(from progressions: [StrengthProgressionAnalytics.ExerciseProgression]) -> [StrengthProgressionAnalytics.ProgressionRecommendation] {
        return progressions.compactMap { progression in
            guard progression.totalSessions >= 3 else { return nil }
            
            let recommendedIncrease = progression.currentWeight * 0.025 // 2.5% increase
            let recommendedWeight = progression.currentWeight + recommendedIncrease
            
            return StrengthProgressionAnalytics.ProgressionRecommendation(
                exerciseId: progression.exerciseId,
                exerciseName: progression.exerciseName,
                currentWeight: progression.currentWeight,
                recommendedWeight: recommendedWeight,
                recommendedSets: 3,
                recommendedReps: 8,
                reason: "Progressive overload for continued strength gains",
                confidence: 0.8
            )
        }
    }
    
    // MARK: - Export Functionality
    
    func exportAnalytics(_ dashboard: AdvancedAnalyticsDashboard, format: AnalyticsExport.ExportFormat) async -> Data? {
        switch format {
        case .json:
            return try? JSONSerialization.data(withJSONObject: dashboard.shareData, options: .prettyPrinted)
        case .csv:
            return generateCSVData(from: dashboard)
        case .pdf:
            return await generatePDFData(from: dashboard)
        case .markdown:
            return generateMarkdownData(from: dashboard)
        }
    }
    
    private func generateCSVData(from dashboard: AdvancedAnalyticsDashboard) -> Data? {
        // Implementation for CSV export
        return nil
    }
    
    private func generatePDFData(from dashboard: AdvancedAnalyticsDashboard) async -> Data? {
        // Implementation for PDF export
        return nil
    }
    
    private func generateMarkdownData(from dashboard: AdvancedAnalyticsDashboard) -> Data? {
        // Implementation for Markdown export
        return nil
    }
}

// MARK: - Extensions for Shareable Data

extension AdvancedAnalyticsDashboard {
    var shareData: [String: Any] {
        return [
            "timeFrame": timeFrame.rawValue,
            "fitnessScore": overallFitnessScore,
            "fitnessGrade": fitnessGrade,
            "totalWorkouts": workoutMetrics.totalWorkouts,
            "consistencyScore": workoutMetrics.consistencyScore,
            "totalVolume": volumeAnalytics.totalVolume,
            "strengthGain": strengthAnalytics.overallStrengthGain,
            "recoveryScore": recoveryAnalytics.recoveryScore,
            "generatedAt": ISO8601DateFormatter().string(from: generatedAt)
        ]
    }
}
