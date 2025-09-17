import Foundation

// MARK: - Progress Analytics Data Models

/// Represents a data point for progress tracking charts
struct ProgressDataPoint {
    let date: Date
    let value: Double
    let metadata: [String: Any]?
    
    init(date: Date, value: Double, metadata: [String: Any]? = nil) {
        self.date = date
        self.value = value
        self.metadata = metadata
    }
}

/// Represents strength progression data for a specific exercise
struct StrengthProgressionData {
    let exerciseName: String
    let exerciseId: UUID
    let muscleGroups: [MuscleGroup]
    let dataPoints: [ProgressDataPoint]
    let currentMaxWeight: Double?
    let previousMaxWeight: Double?
    let progressPercentage: Double
    let totalSessions: Int
    
    var hasImprovement: Bool {
        guard let current = currentMaxWeight, let previous = previousMaxWeight else {
            return false
        }
        return current > previous
    }
}

/// Represents workout frequency analytics data
struct WorkoutFrequencyData {
    let timeRange: TimeRange
    let totalWorkouts: Int
    let averageWorkoutsPerWeek: Double
    let consistencyScore: Double // 0-100 scale
    let longestStreak: Int
    let currentStreak: Int
    let weeklyDistribution: [WeeklyFrequencyData]
    let monthlyDistribution: [MonthlyFrequencyData]
}

/// Represents weekly workout frequency data
struct WeeklyFrequencyData {
    let weekStartDate: Date
    let workoutCount: Int
    let targetWorkouts: Int
    let completionPercentage: Double
}

/// Represents monthly workout frequency data
struct MonthlyFrequencyData {
    let monthDate: Date
    let workoutCount: Int
    let averagePerWeek: Double
    let totalDuration: TimeInterval
}

/// Represents performance chart configuration
struct PerformanceChartConfig {
    let title: String
    let subtitle: String?
    let yAxisLabel: String
    let chartType: ChartType
    let timeRange: TimeRange
    let showTrendLine: Bool
    let color: ChartColor
}

/// Chart type enumeration
enum ChartType {
    case line
    case bar
    case area
}

/// Chart color themes
enum ChartColor {
    case primary
    case secondary
    case success
    case warning
    case accent
    
    var gradientColors: [String] {
        switch self {
        case .primary:
            return ["#007AFF", "#34AADC"]
        case .secondary:
            return ["#8E8E93", "#AEAEB2"]
        case .success:
            return ["#34C759", "#30D158"]
        case .warning:
            return ["#FF9500", "#FF9F0A"]
        case .accent:
            return ["#FF3B30", "#FF2D92"]
        }
    }
}

/// Time range for analytics
enum TimeRange: String, CaseIterable {
    case week = "week"
    case month = "month"
    case threeMonths = "three_months"
    case sixMonths = "six_months"
    case year = "year"
    case allTime = "all_time"
    
    var displayName: String {
        switch self {
        case .week:
            return "Week"
        case .month:
            return "Month"
        case .threeMonths:
            return "3 Months"
        case .sixMonths:
            return "6 Months"
        case .year:
            return "Year"
        case .allTime:
            return "All Time"
        }
    }
    
    var dateRange: DateInterval {
        let calendar = Calendar.current
        let now = Date()
        let startDate: Date
        
        switch self {
        case .week:
            startDate = calendar.date(byAdding: .weekOfYear, value: -1, to: now) ?? now
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .threeMonths:
            startDate = calendar.date(byAdding: .month, value: -3, to: now) ?? now
        case .sixMonths:
            startDate = calendar.date(byAdding: .month, value: -6, to: now) ?? now
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        case .allTime:
            startDate = calendar.date(byAdding: .year, value: -10, to: now) ?? now
        }
        
        return DateInterval(start: startDate, end: now)
    }
}

/// Overall progress summary data
struct ProgressSummary {
    let totalWorkouts: Int
    let totalWorkoutTime: TimeInterval
    let averageWorkoutDuration: TimeInterval
    let strongestExercises: [StrengthProgressionData]
    let mostImprovedExercises: [StrengthProgressionData]
    let consistencyScore: Double
    let currentWeekWorkouts: Int
    let targetWeeklyWorkouts: Int
    let achievementsEarned: [Achievement]
    let nextMilestones: [Achievement]
}

/// Muscle group progress tracking
struct MuscleGroupProgress {
    let muscleGroup: MuscleGroup
    let totalVolume: Double // Total weight × reps
    let averageIntensity: Double
    let workoutFrequency: Int
    let strengthGains: Double
    let lastWorkedOut: Date?
    let progressTrend: ProgressTrend
}

/// Progress trend indicators
enum ProgressTrend {
    case improving
    case stable
    case declining
    case noData
    
    var displayName: String {
        switch self {
        case .improving:
            return "Improving"
        case .stable:
            return "Stable"
        case .declining:
            return "Declining"
        case .noData:
            return "No Data"
        }
    }
    
    var color: String {
        switch self {
        case .improving:
            return "#34C759"
        case .stable:
            return "#007AFF"
        case .declining:
            return "#FF3B30"
        case .noData:
            return "#8E8E93"
        }
    }
    
    var systemImageName: String {
        switch self {
        case .improving:
            return "arrow.up.right.circle.fill"
        case .stable:
            return "minus.circle.fill"
        case .declining:
            return "arrow.down.right.circle.fill"
        case .noData:
            return "questionmark.circle.fill"
        }
    }
}
