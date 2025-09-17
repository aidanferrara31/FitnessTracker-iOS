import SwiftUI
import Charts

/// Generic progress chart component for displaying fitness analytics
struct ProgressChart: View {
    let chartData: ChartData
    @State private var animateChart = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Chart Header
            chartHeader
            
            // Chart Content
            chartContent
                .frame(height: 200)
                .animation(chartData.config.animation.animation, value: animateChart)
            
            // Chart Summary
            if let summary = chartData.summary {
                chartSummary(summary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(chartData.config.style.cornerRadius)
        .shadow(color: .gray.opacity(0.1), radius: 4, x: 0, y: 2)
        .onAppear {
            animateChart = true
        }
    }
    
    // MARK: - Chart Header
    
    private var chartHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(chartData.title)
                .font(.headline)
                .fontWeight(.semibold)
            
            if let subtitle = chartData.subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    // MARK: - Chart Content
    
    @ViewBuilder
    private var chartContent: some View {
        if !chartData.hasData {
            noDataView
        } else {
            switch chartData.config.type {
            case .line:
                lineChart
            case .bar:
                barChart
            case .area:
                areaChart
            case .scatter:
                scatterChart
            case .heatmap:
                heatmapChart
            case .donut:
                donutChart
            }
        }
    }
    
    // MARK: - Chart Types
    
    private var lineChart: some View {
        Chart(chartData.dataPoints) { point in
            LineMark(
                x: .value("Date", point.date),
                y: .value("Value", animateChart ? point.value : 0)
            )
            .foregroundStyle(chartData.config.colors.mainColor)
            .lineStyle(StrokeStyle(lineWidth: chartData.config.style.lineWidth))
            
            if chartData.config.showDataPoints {
                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Value", animateChart ? point.value : 0)
                )
                .foregroundStyle(chartData.config.colors.mainColor)
                .symbolSize(50)
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
    }
    
    private var barChart: some View {
        Chart(chartData.dataPoints) { point in
            BarMark(
                x: .value("Date", point.date),
                y: .value("Value", animateChart ? point.value : 0)
            )
            .foregroundStyle(chartData.config.colors.mainColor)
            .cornerRadius(4)
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
    }
    
    private var areaChart: some View {
        Chart(chartData.dataPoints) { point in
            AreaMark(
                x: .value("Date", point.date),
                y: .value("Value", animateChart ? point.value : 0)
            )
            .foregroundStyle(
                LinearGradient(
                    gradient: Gradient(colors: chartData.config.colors.gradientColors),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .opacity(0.6)
            )
            
            LineMark(
                x: .value("Date", point.date),
                y: .value("Value", animateChart ? point.value : 0)
            )
            .foregroundStyle(chartData.config.colors.mainColor)
            .lineStyle(StrokeStyle(lineWidth: chartData.config.style.lineWidth))
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
    }
    
    private var scatterChart: some View {
        Chart(chartData.dataPoints) { point in
            PointMark(
                x: .value("Date", point.date),
                y: .value("Value", animateChart ? point.value : 0)
            )
            .foregroundStyle(chartData.config.colors.mainColor)
            .symbolSize(60)
        }
        .chartXAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
        .chartYAxis {
            AxisMarks(values: .automatic) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: chartData.config.showGrid ? 0.5 : 0))
                    .foregroundStyle(.gray.opacity(0.3))
                AxisValueLabel()
                    .font(.caption2)
            }
        }
    }
    
    private var heatmapChart: some View {
        // Simplified heatmap implementation
        VStack {
            Text("Heatmap visualization")
                .foregroundColor(.secondary)
            Text("Coming in future update")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var donutChart: some View {
        // Simplified donut chart implementation
        VStack {
            Text("Donut chart visualization")
                .foregroundColor(.secondary)
            Text("Coming in future update")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Chart Summary
    
    private func chartSummary(_ summary: ChartSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Divider()
            
            HStack {
                // Trend Indicator
                HStack(spacing: 4) {
                    Image(systemName: summary.trend.systemImageName)
                        .foregroundColor(summary.trend.color)
                    Text(summary.changeDescription)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(summary.trend.color)
                }
                
                Spacer()
                
                // Key Stats
                HStack(spacing: 16) {
                    statItem("Avg", value: formatValue(summary.averageValue))
                    statItem("Max", value: formatValue(summary.maxValue))
                    statItem("Min", value: formatValue(summary.minValue))
                }
            }
            
            // Key Insights
            if !summary.keyInsights.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(summary.keyInsights.prefix(2), id: \.self) { insight in
                        Text(insight)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
    
    private func statItem(_ label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    // MARK: - No Data View
    
    private var noDataView: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Data Available")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Complete more workouts to see your progress")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helper Methods
    
    private func formatValue(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.1fK", value / 1000)
        } else if value >= 100 {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.1f", value)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        ProgressChart(
            chartData: ChartData(
                title: "Bench Press Progress",
                subtitle: "Last 3 Months",
                dataPoints: [
                    ChartDataPoint(date: Calendar.current.date(byAdding: .day, value: -60, to: Date()) ?? Date(), value: 135),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .day, value: -45, to: Date()) ?? Date(), value: 140),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(), value: 145),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .day, value: -15, to: Date()) ?? Date(), value: 150),
                    ChartDataPoint(date: Date(), value: 155)
                ],
                config: FitnessChartTemplates.strengthProgression(exerciseName: "Bench Press"),
                summary: ChartSummary(
                    totalValue: 725,
                    averageValue: 145,
                    minValue: 135,
                    maxValue: 155,
                    changeFromPrevious: 20,
                    changePercentage: 14.8,
                    trend: .up,
                    keyInsights: ["💪 Great progress! Your max weight has increased", "🔥 Consistent training with 5 sessions"]
                )
            )
        )
        
        ProgressChart(
            chartData: ChartData(
                title: "Weekly Workout Frequency",
                subtitle: "Last Month",
                dataPoints: [
                    ChartDataPoint(date: Calendar.current.date(byAdding: .weekOfYear, value: -4, to: Date()) ?? Date(), value: 3),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .weekOfYear, value: -3, to: Date()) ?? Date(), value: 4),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .weekOfYear, value: -2, to: Date()) ?? Date(), value: 2),
                    ChartDataPoint(date: Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date(), value: 5),
                    ChartDataPoint(date: Date(), value: 3)
                ],
                config: FitnessChartTemplates.workoutFrequency(),
                summary: ChartSummary(
                    totalValue: 17,
                    averageValue: 3.4,
                    minValue: 2,
                    maxValue: 5,
                    changeFromPrevious: 0,
                    changePercentage: 0,
                    trend: .stable,
                    keyInsights: ["👍 Good consistency, aim for more regular workouts"]
                )
            )
        )
        
        Spacer()
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
