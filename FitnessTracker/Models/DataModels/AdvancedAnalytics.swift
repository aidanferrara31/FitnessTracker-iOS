import Foundation
import SwiftUI

// MARK: - Advanced Analytics Types

enum AnalyticsTimeFrame: String, CaseIterable {
    case week = "week"
    case month = "month"
    case quarter = "quarter"
    case sixMonths = "sixMonths"
    case year = "year"
    case allTime = "allTime"
    
    var displayName: String {
        switch self {
        case .week: return "This Week"
        case .month: return "This Month"
        case .quarter: return "Last 3 Months"
        case .sixMonths: return "Last 6 Months"
        case .year: return "This Year"
        case .allTime: return "All Time"
        }
    }
    
    var shortName: String {
        switch self {
        case .week: return "7D"
        case .month: return "30D"
        case .quarter: return "3M"
        case .sixMonths: return "6M"
        case .year: return "1Y"
        case .allTime: return "All"
        }
    }
    
    var dateRange: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        
        switch self {
        case .week:
            let weekAgo = calendar.date(byAdding: .weekOfYear, value: -1, to: now)!
            return DateInterval(start: weekAgo, end: now)
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: now)!
            return DateInterval(start: monthAgo, end: now)
        case .quarter:
            let quarterAgo = calendar.date(byAdding: .month, value: -3, to: now)!
            return DateInterval(start: quarterAgo, end: now)
        case .sixMonths:
            let sixMonthsAgo = calendar.date(byAdding: .month, value: -6, to: now)!
            return DateInterval(start: sixMonthsAgo, end: now)
        case .year:
            let yearAgo = calendar.date(byAdding: .year, value: -1, to: now)!
            return DateInterval(start: yearAgo, end: now)
        case .allTime:
            return DateInterval(start: Date.distantPast, end: now)
        }
    }
}

// MARK: - Workout Performance Metrics

struct WorkoutPerformanceMetrics {
    let totalWorkouts: Int
    let totalWorkoutTime: TimeInterval
    let averageWorkoutDuration: TimeInterval
    let workoutFrequency: Double // workouts per week
    let consistencyScore: Double // 0-1 scale
    let completionRate: Double // percentage of workouts completed
    let averageIntensity: Double
    let caloriesBurned: Int
    let personalRecords: Int
    let improvementRate: Double // percentage improvement over time
    
    var formattedTotalTime: String {
        let hours = Int(totalWorkoutTime) / 3600
        let minutes = (Int(totalWorkoutTime) % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
    
    var formattedAverageDuration: String {
        let minutes = Int(averageWorkoutDuration) / 60
        return "\(minutes) min"
    }
    
    var formattedFrequency: String {
        return String(format: "%.1f per week", workoutFrequency)
    }
    
    var consistencyGrade: String {
        switch consistencyScore {
        case 0.9...1.0: return "A+"
        case 0.8..<0.9: return "A"
        case 0.7..<0.8: return "B+"
        case 0.6..<0.7: return "B"
        case 0.5..<0.6: return "C+"
        case 0.4..<0.5: return "C"
        default: return "D"
        }
    }
}

// MARK: - Strength Progression Analytics

struct StrengthProgressionAnalytics {
    let exerciseProgressions: [ExerciseProgression]
    let overallStrengthGain: Double
    let strongestMuscleGroups: [MuscleGroupStrength]
    let weekestMuscleGroups: [MuscleGroupStrength]
    let plateauExercises: [ExerciseProgression]
    let improvingExercises: [ExerciseProgression]
    let recommendedProgression: [ProgressionRecommendation]
    
    struct ExerciseProgression {
        let exerciseId: UUID
        let exerciseName: String
        let startingWeight: Double
        var currentWeight: Double
        let progressionRate: Double // percentage per week
        var totalSessions: Int
        let lastImprovement: Date?
        let plateau: Bool
        let projectedMax: Double
        
        var totalGain: Double {
            currentWeight - startingWeight
        }
        
        var gainPercentage: Double {
            guard startingWeight > 0 else { return 0 }
            return ((currentWeight - startingWeight) / startingWeight) * 100
        }
    }
    
    struct MuscleGroupStrength {
        let muscleGroup: MuscleGroup
        let totalVolume: Double
        let averageIntensity: Double
        let progressionRate: Double
        let lastWorked: Date?
        let strengthRating: StrengthRating
        
        enum StrengthRating: String, CaseIterable {
            case excellent = "excellent"
            case good = "good"
            case average = "average"
            case needsWork = "needsWork"
            
            var displayName: String {
                switch self {
                case .excellent: return "Excellent"
                case .good: return "Good"
                case .average: return "Average"
                case .needsWork: return "Needs Work"
                }
            }
            
            var color: Color {
                switch self {
                case .excellent: return .green
                case .good: return .blue
                case .average: return .orange
                case .needsWork: return .red
                }
            }
        }
    }
    
    struct ProgressionRecommendation {
        let exerciseId: UUID
        let exerciseName: String
        let currentWeight: Double
        let recommendedWeight: Double
        let recommendedSets: Int
        let recommendedReps: Int
        let reason: String
        let confidence: Double
    }
}

// MARK: - Volume Analytics

struct VolumeAnalytics {
    let totalVolume: Double // weight x reps
    let volumeByMuscleGroup: [MuscleGroup: Double]
    let volumeTrend: VolumeTrend
    let weeklyVolumeAverage: Double
    let monthlyVolumeAverage: Double
    let volumeDistribution: VolumeDistribution
    let optimalVolumeRecommendation: Double
    
    enum VolumeTrend: String {
        case increasing = "increasing"
        case stable = "stable"
        case decreasing = "decreasing"
        case fluctuating = "fluctuating"
        
        var displayName: String {
            switch self {
            case .increasing: return "Increasing"
            case .stable: return "Stable"
            case .decreasing: return "Decreasing"
            case .fluctuating: return "Fluctuating"
            }
        }
        
        var color: Color {
            switch self {
            case .increasing: return .green
            case .stable: return .blue
            case .decreasing: return .red
            case .fluctuating: return .orange
            }
        }
        
        var icon: String {
            switch self {
            case .increasing: return "arrow.up.right"
            case .stable: return "arrow.right"
            case .decreasing: return "arrow.down.right"
            case .fluctuating: return "arrow.up.and.down"
            }
        }
    }
    
    struct VolumeDistribution {
        let upperBody: Double
        let lowerBody: Double
        let core: Double
        let cardio: Double
        
        var isBalanced: Bool {
            let total = upperBody + lowerBody + core
            guard total > 0 else { return false }
            
            let upperPercent = upperBody / total
            let lowerPercent = lowerBody / total
            
            // Balanced if within 20% of each other
            return abs(upperPercent - lowerPercent) < 0.2
        }
    }
}

// MARK: - Recovery Analytics

struct RecoveryAnalytics {
    let averageRestBetweenWorkouts: TimeInterval
    let optimalRestTime: TimeInterval
    let recoveryScore: Double // 0-1 scale
    let overtrainingRisk: OvertrainingRisk
    let muscleGroupRecovery: [MuscleGroup: RecoveryStatus]
    let restDayRecommendations: [RestDayRecommendation]
    
    enum OvertrainingRisk: String, CaseIterable {
        case low = "low"
        case moderate = "moderate"
        case high = "high"
        case extreme = "extreme"
        
        var displayName: String {
            switch self {
            case .low: return "Low Risk"
            case .moderate: return "Moderate Risk"
            case .high: return "High Risk"
            case .extreme: return "Extreme Risk"
            }
        }
        
        var color: Color {
            switch self {
            case .low: return .green
            case .moderate: return .yellow
            case .high: return .orange
            case .extreme: return .red
            }
        }
        
        var recommendation: String {
            switch self {
            case .low: return "Keep up the great work! Your recovery looks optimal."
            case .moderate: return "Consider adding more rest days between intense sessions."
            case .high: return "You may be overtraining. Take a rest day and reduce intensity."
            case .extreme: return "Strong signs of overtraining. Take several rest days and consider deloading."
            }
        }
    }
    
    enum RecoveryStatus: String, CaseIterable {
        case fullyRecovered = "fullyRecovered"
        case partiallyRecovered = "partiallyRecovered"
        case needsRest = "needsRest"
        case overworked = "overworked"
        
        var displayName: String {
            switch self {
            case .fullyRecovered: return "Fully Recovered"
            case .partiallyRecovered: return "Partially Recovered"
            case .needsRest: return "Needs Rest"
            case .overworked: return "Overworked"
            }
        }
        
        var color: Color {
            switch self {
            case .fullyRecovered: return .green
            case .partiallyRecovered: return .yellow
            case .needsRest: return .orange
            case .overworked: return .red
            }
        }
    }
    
    struct RestDayRecommendation {
        let muscleGroup: MuscleGroup
        let daysUntilReady: Int
        let reason: String
        let severity: RecoveryStatus
    }
}

// MARK: - Personal Records Analytics

struct PersonalRecordsAnalytics {
    let totalPRs: Int
    let recentPRs: [PersonalRecord]
    let prsByMuscleGroup: [MuscleGroup: Int]
    let prFrequency: Double // PRs per month
    let strengthGainVelocity: Double
    let plateauBreakthroughs: [PlateauBreakthrough]
    let upcomingPROpportunities: [PROpportunity]
    
    struct PersonalRecord {
        let exerciseId: UUID
        let exerciseName: String
        let previousBest: Double
        let newRecord: Double
        let improvementPercentage: Double
        let achievedAt: Date
        let sessionId: UUID
        
        var improvement: Double {
            newRecord - previousBest
        }
    }
    
    struct PlateauBreakthrough {
        let exerciseId: UUID
        let exerciseName: String
        let plateauDuration: TimeInterval
        let breakthrough: PersonalRecord
        let methodology: String
    }
    
    struct PROpportunity {
        let exerciseId: UUID
        let exerciseName: String
        let currentBest: Double
        let projectedPR: Double
        let confidence: Double
        let recommendedStrategy: String
        let estimatedTimeframe: TimeInterval
    }
}

// MARK: - Comprehensive Analytics Dashboard

struct AdvancedAnalyticsDashboard {
    let timeFrame: AnalyticsTimeFrame
    let workoutMetrics: WorkoutPerformanceMetrics
    let strengthAnalytics: StrengthProgressionAnalytics
    let volumeAnalytics: VolumeAnalytics
    let recoveryAnalytics: RecoveryAnalytics
    let personalRecords: PersonalRecordsAnalytics
    let generatedAt: Date
    
    var overallFitnessScore: Double {
        let weights: [Double] = [0.25, 0.25, 0.20, 0.20, 0.10]
        let scores = [
            workoutMetrics.consistencyScore,
            strengthAnalytics.overallStrengthGain / 100.0, // Normalize to 0-1
            min(volumeAnalytics.volumeTrend == .increasing ? 1.0 : 0.5, 1.0),
            recoveryAnalytics.recoveryScore,
            min(Double(personalRecords.totalPRs) / 10.0, 1.0) // Normalize PRs
        ]
        
        return zip(scores, weights).reduce(0) { $0 + ($1.0 * $1.1) }
    }
    
    var fitnessGrade: String {
        switch overallFitnessScore {
        case 0.9...1.0: return "A+"
        case 0.8..<0.9: return "A"
        case 0.7..<0.8: return "B+"
        case 0.6..<0.7: return "B"
        case 0.5..<0.6: return "C+"
        case 0.4..<0.5: return "C"
        default: return "D"
        }
    }
    
    var keyInsights: [String] {
        var insights: [String] = []
        
        // Consistency insights
        if workoutMetrics.consistencyScore > 0.8 {
            insights.append("Excellent workout consistency! Keep it up.")
        } else if workoutMetrics.consistencyScore < 0.5 {
            insights.append("Consider improving workout consistency for better results.")
        }
        
        // Volume insights
        if !volumeAnalytics.volumeDistribution.isBalanced {
            insights.append("Your training volume could be more balanced between upper and lower body.")
        }
        
        // Recovery insights
        if recoveryAnalytics.overtrainingRisk == .high || recoveryAnalytics.overtrainingRisk == .extreme {
            insights.append("⚠️ Signs of overtraining detected. Consider taking rest days.")
        }
        
        // Progress insights
        if personalRecords.prFrequency > 2 {
            insights.append("🎉 You're setting personal records frequently - great progress!")
        }
        
        return insights
    }
}

// MARK: - Analytics Export

struct AnalyticsExport {
    let dashboard: AdvancedAnalyticsDashboard
    let format: ExportFormat
    let includeCharts: Bool
    let includeRecommendations: Bool
    
    enum ExportFormat: String, CaseIterable {
        case pdf = "pdf"
        case csv = "csv"
        case json = "json"
        case markdown = "markdown"
        
        var displayName: String {
            switch self {
            case .pdf: return "PDF Report"
            case .csv: return "CSV Data"
            case .json: return "JSON Data"
            case .markdown: return "Markdown Report"
            }
        }
        
        var fileExtension: String {
            return rawValue
        }
    }
}

// MARK: - Goal Tracking Analytics

struct GoalTrackingAnalytics {
    let activeGoals: [WorkoutGoal]
    let completedGoals: [WorkoutGoal]
    let goalCompletionRate: Double
    let averageGoalDuration: TimeInterval
    let goalCategoryPerformance: [String: Double]
    let upcomingMilestones: [GoalMilestone]
    
    struct GoalMilestone {
        let goalId: UUID
        let goalTitle: String
        let currentProgress: Double
        let targetValue: Double
        let projectedCompletion: Date?
        let onTrack: Bool
        
        var progressPercentage: Double {
            guard targetValue > 0 else { return 0 }
            return (currentProgress / targetValue) * 100
        }
    }
}
