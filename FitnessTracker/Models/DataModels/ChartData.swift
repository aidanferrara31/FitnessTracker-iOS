import Foundation
import SwiftUI

// MARK: - Chart Data Models

/// Represents data for charts and graphs
struct ChartData: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let dataPoints: [ChartDataPoint]
    let config: ChartConfiguration
    let summary: ChartSummary?
    
    var hasData: Bool {
        !dataPoints.isEmpty
    }
    
    var dateRange: DateInterval? {
        guard let first = dataPoints.first?.date,
              let last = dataPoints.last?.date else {
            return nil
        }
        return DateInterval(start: first, end: last)
    }
}

/// Individual data point in a chart
struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
    let label: String?
    let metadata: ChartDataMetadata?
    
    init(date: Date, value: Double, label: String? = nil, metadata: ChartDataMetadata? = nil) {
        self.date = date
        self.value = value
        self.label = label
        self.metadata = metadata
    }
}

/// Additional metadata for chart data points
struct ChartDataMetadata {
    let exerciseName: String?
    let setNumber: Int?
    let reps: Int?
    let duration: TimeInterval?
    let workoutId: UUID?
    let notes: String?
    
    init(exerciseName: String? = nil, setNumber: Int? = nil, reps: Int? = nil, duration: TimeInterval? = nil, workoutId: UUID? = nil, notes: String? = nil) {
        self.exerciseName = exerciseName
        self.setNumber = setNumber
        self.reps = reps
        self.duration = duration
        self.workoutId = workoutId
        self.notes = notes
    }
}

/// Chart configuration settings
struct ChartConfiguration {
    let type: ChartDisplayType
    let style: ChartStyle
    let xAxisLabel: String
    let yAxisLabel: String
    let showGrid: Bool
    let showTrendLine: Bool
    let showDataPoints: Bool
    let showLegend: Bool
    let colors: ChartColorScheme
    let animation: ChartAnimation
    
    init(type: ChartDisplayType = .line, style: ChartStyle = .modern, xAxisLabel: String = "Date", yAxisLabel: String = "Value", showGrid: Bool = true, showTrendLine: Bool = false, showDataPoints: Bool = true, showLegend: Bool = false, colors: ChartColorScheme = .primary, animation: ChartAnimation = .easeInOut) {
        self.type = type
        self.style = style
        self.xAxisLabel = xAxisLabel
        self.yAxisLabel = yAxisLabel
        self.showGrid = showGrid
        self.showTrendLine = showTrendLine
        self.showDataPoints = showDataPoints
        self.showLegend = showLegend
        self.colors = colors
        self.animation = animation
    }
}

/// Chart display types
enum ChartDisplayType {
    case line
    case bar
    case area
    case scatter
    case heatmap
    case donut
}

/// Chart visual styles
enum ChartStyle {
    case minimal
    case modern
    case classic
    case bold
    
    var cornerRadius: CGFloat {
        switch self {
        case .minimal:
            return 8
        case .modern:
            return 12
        case .classic:
            return 6
        case .bold:
            return 16
        }
    }
    
    var lineWidth: CGFloat {
        switch self {
        case .minimal:
            return 1.5
        case .modern:
            return 2.0
        case .classic:
            return 1.0
        case .bold:
            return 3.0
        }
    }
}

/// Chart color schemes
enum ChartColorScheme {
    case primary
    case secondary
    case accent
    case success
    case warning
    case multicolor
    
    var mainColor: Color {
        switch self {
        case .primary:
            return .blue
        case .secondary:
            return .gray
        case .accent:
            return .purple
        case .success:
            return .green
        case .warning:
            return .orange
        case .multicolor:
            return .blue
        }
    }
    
    var gradientColors: [Color] {
        switch self {
        case .primary:
            return [.blue, .cyan]
        case .secondary:
            return [.gray, .secondary]
        case .accent:
            return [.purple, .pink]
        case .success:
            return [.green, .mint]
        case .warning:
            return [.orange, .yellow]
        case .multicolor:
            return [.blue, .purple, .pink, .orange]
        }
    }
}

/// Chart animation types
enum ChartAnimation {
    case none
    case easeInOut
    case spring
    case linear
    
    var animation: Animation? {
        switch self {
        case .none:
            return nil
        case .easeInOut:
            return .easeInOut(duration: 0.8)
        case .spring:
            return .spring(response: 0.8, dampingFraction: 0.8)
        case .linear:
            return .linear(duration: 0.6)
        }
    }
}

/// Chart summary information
struct ChartSummary {
    let totalValue: Double
    let averageValue: Double
    let minValue: Double
    let maxValue: Double
    let changeFromPrevious: Double
    let changePercentage: Double
    let trend: TrendDirection
    let keyInsights: [String]
    
    var hasPositiveChange: Bool {
        changeFromPrevious > 0
    }
    
    var changeDescription: String {
        let percentage = abs(changePercentage)
        let direction = changeFromPrevious >= 0 ? "increase" : "decrease"
        return String(format: "%.1f%% %@", percentage, direction)
    }
}

/// Trend direction for charts
enum TrendDirection {
    case up
    case down
    case stable
    case noData
    
    var systemImageName: String {
        switch self {
        case .up:
            return "arrow.up.right"
        case .down:
            return "arrow.down.right"
        case .stable:
            return "minus"
        case .noData:
            return "questionmark"
        }
    }
    
    var color: Color {
        switch self {
        case .up:
            return .green
        case .down:
            return .red
        case .stable:
            return .blue
        case .noData:
            return .gray
        }
    }
}

/// Predefined chart templates for common fitness metrics
struct FitnessChartTemplates {
    static func strengthProgression(exerciseName: String) -> ChartConfiguration {
        ChartConfiguration(
            type: .line,
            style: .modern,
            xAxisLabel: "Date",
            yAxisLabel: "Weight (lbs)",
            showTrendLine: true,
            colors: .primary,
            animation: .spring
        )
    }
    
    static func workoutFrequency() -> ChartConfiguration {
        ChartConfiguration(
            type: .bar,
            style: .modern,
            xAxisLabel: "Week",
            yAxisLabel: "Workouts",
            showGrid: true,
            colors: .success,
            animation: .easeInOut
        )
    }
    
    static func muscleGroupDistribution() -> ChartConfiguration {
        ChartConfiguration(
            type: .donut,
            style: .modern,
            xAxisLabel: "",
            yAxisLabel: "",
            showLegend: true,
            colors: .multicolor,
            animation: .spring
        )
    }
    
    static func workoutDuration() -> ChartConfiguration {
        ChartConfiguration(
            type: .area,
            style: .modern,
            xAxisLabel: "Date",
            yAxisLabel: "Duration (min)",
            showTrendLine: true,
            colors: .accent,
            animation: .easeInOut
        )
    }
    
    static func caloriesBurned() -> ChartConfiguration {
        ChartConfiguration(
            type: .line,
            style: .bold,
            xAxisLabel: "Date", 
            yAxisLabel: "Calories",
            showTrendLine: true,
            showDataPoints: true,
            colors: .warning,
            animation: .spring
        )
    }
}
