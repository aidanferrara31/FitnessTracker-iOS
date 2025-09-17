import SwiftUI

struct VolumeAnalyticsView: View {
    let analytics: VolumeAnalytics
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Volume Overview Card
                volumeOverviewCard
                
                // Volume Trend Card
                volumeTrendCard
                
                // Volume Distribution
                volumeDistributionCard
                
                // Muscle Group Breakdown
                muscleGroupBreakdownCard
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private var volumeOverviewCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Volume Overview")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack(spacing: 20) {
                VolumeMetric(
                    title: "Total Volume",
                    value: String(format: "%.0f lbs", analytics.totalVolume),
                    subtitle: "All time",
                    color: .blue
                )
                
                VolumeMetric(
                    title: "Weekly Average",
                    value: String(format: "%.0f lbs", analytics.weeklyVolumeAverage),
                    subtitle: "Per week",
                    color: .green
                )
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var volumeTrendCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Volume Trend")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                HStack(spacing: 6) {
                    Image(systemName: analytics.volumeTrend.icon)
                        .font(.caption)
                    Text(analytics.volumeTrend.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(analytics.volumeTrend.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(analytics.volumeTrend.color.opacity(0.1))
                .cornerRadius(12)
            }
            
            // Trend visualization
            volumeTrendVisualization
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Analysis")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(getTrendAnalysis())
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var volumeTrendVisualization: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(0..<12, id: \.self) { index in
                VStack {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(analytics.volumeTrend.color.opacity(0.7))
                        .frame(width: 16, height: CGFloat.random(in: 20...60))
                    
                    Text("W\(index + 1)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(height: 80)
    }
    
    private var volumeDistributionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Volume Distribution")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 16) {
                // Distribution Bars
                distributionBars
                
                // Balance Assessment
                balanceAssessment
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var distributionBars: some View {
        VStack(spacing: 12) {
            DistributionBar(
                title: "Upper Body",
                value: analytics.volumeDistribution.upperBody,
                total: analytics.totalVolume,
                color: .blue
            )
            
            DistributionBar(
                title: "Lower Body",
                value: analytics.volumeDistribution.lowerBody,
                total: analytics.totalVolume,
                color: .green
            )
            
            DistributionBar(
                title: "Core",
                value: analytics.volumeDistribution.core,
                total: analytics.totalVolume,
                color: .orange
            )
            
            if analytics.volumeDistribution.cardio > 0 {
                DistributionBar(
                    title: "Cardio",
                    value: analytics.volumeDistribution.cardio,
                    total: analytics.totalVolume,
                    color: .red
                )
            }
        }
    }
    
    private var balanceAssessment: some View {
        HStack {
            Image(systemName: analytics.volumeDistribution.isBalanced ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundColor(analytics.volumeDistribution.isBalanced ? .green : .orange)
            
            Text(analytics.volumeDistribution.isBalanced ? "Well balanced training" : "Consider balancing upper and lower body volume")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
        }
    }
    
    private var muscleGroupBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Muscle Group Breakdown")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(sortedMuscleGroups, id: \.key) { muscleGroup, volume in
                    MuscleGroupVolumeRow(
                        muscleGroup: muscleGroup,
                        volume: volume,
                        totalVolume: analytics.totalVolume
                    )
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var sortedMuscleGroups: [(key: MuscleGroup, value: Double)] {
        analytics.volumeByMuscleGroup.sorted { $0.value > $1.value }
    }
    
    private func getTrendAnalysis() -> String {
        switch analytics.volumeTrend {
        case .increasing:
            return "Your training volume is trending upward. Great progress! Continue with progressive overload while monitoring recovery."
        case .stable:
            return "Your training volume has been consistent. This is good for maintaining current strength levels."
        case .decreasing:
            return "Your training volume has decreased recently. Consider gradually increasing intensity or frequency."
        case .fluctuating:
            return "Your training volume varies significantly. Try to maintain more consistent training loads for better progress."
        }
    }
}

// MARK: - Supporting Views

struct VolumeMetric: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct DistributionBar: View {
    let title: String
    let value: Double
    let total: Double
    let color: Color
    
    private var percentage: Double {
        guard total > 0 else { return 0 }
        return value / total
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(String(format: "%.0f%%", percentage * 100))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(color)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * percentage, height: 8)
                        .cornerRadius(4)
                        .animation(.easeInOut(duration: 0.5), value: percentage)
                }
            }
            .frame(height: 8)
        }
    }
}

struct MuscleGroupVolumeRow: View {
    let muscleGroup: MuscleGroup
    let volume: Double
    let totalVolume: Double
    
    private var percentage: Double {
        guard totalVolume > 0 else { return 0 }
        return volume / totalVolume
    }
    
    var body: some View {
        HStack {
            Text(muscleGroup.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.0f lbs", volume))
                    .font(.caption)
                    .fontWeight(.bold)
                
                Text(String(format: "%.1f%%", percentage * 100))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct RecoveryAnalyticsView: View {
    let analytics: RecoveryAnalytics
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Recovery Score Card
                recoveryScoreCard
                
                // Rest Periods Analysis
                restPeriodsCard
                
                // Muscle Group Recovery
                muscleGroupRecoveryCard
                
                // Recommendations
                recommendationsCard
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private var recoveryScoreCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recovery Score")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            HStack(spacing: 20) {
                VStack {
                    ZStack {
                        Circle()
                            .stroke(Color(.systemGray5), lineWidth: 8)
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .trim(from: 0, to: analytics.recoveryScore)
                            .stroke(
                                getRecoveryColor(analytics.recoveryScore),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: 80, height: 80)
                            .rotationEffect(.degrees(-90))
                        
                        Text(String(format: "%.0f%%", analytics.recoveryScore * 100))
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(getRecoveryColor(analytics.recoveryScore))
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(analytics.overtrainingRisk.color)
                        Text("Overtraining Risk: \(analytics.overtrainingRisk.displayName)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    Text(analytics.overtrainingRisk.recommendation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var restPeriodsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Rest Analysis")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                RestMetric(
                    title: "Average Rest",
                    value: formatDuration(analytics.averageRestBetweenWorkouts),
                    optimal: formatDuration(analytics.optimalRestTime),
                    isOptimal: analytics.averageRestBetweenWorkouts >= analytics.optimalRestTime * 0.8
                )
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var muscleGroupRecoveryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Muscle Group Recovery")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(sortedMuscleRecovery, id: \.key) { muscleGroup, status in
                    MuscleRecoveryRow(muscleGroup: muscleGroup, status: status)
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var recommendationsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recovery Recommendations")
                .font(.headline)
                .fontWeight(.semibold)
            
            if analytics.restDayRecommendations.isEmpty {
                Text("No specific rest recommendations at this time. Keep up the good work!")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                VStack(spacing: 12) {
                    ForEach(analytics.restDayRecommendations, id: \.muscleGroup) { recommendation in
                        RestRecommendationRow(recommendation: recommendation)
                    }
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var sortedMuscleRecovery: [(key: MuscleGroup, value: RecoveryAnalytics.RecoveryStatus)] {
        analytics.muscleGroupRecovery.sorted { $0.value.rawValue < $1.value.rawValue }
    }
    
    private func getRecoveryColor(_ score: Double) -> Color {
        if score >= 0.8 {
            return .green
        } else if score >= 0.6 {
            return .yellow
        } else {
            return .red
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// MARK: - Recovery Supporting Views

struct RestMetric: View {
    let title: String
    let value: String
    let optimal: String
    let isOptimal: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(isOptimal ? .green : .orange)
            
            Text("Optimal: \(optimal)")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct MuscleRecoveryRow: View {
    let muscleGroup: MuscleGroup
    let status: RecoveryAnalytics.RecoveryStatus
    
    var body: some View {
        HStack {
            Text(muscleGroup.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            HStack(spacing: 6) {
                Circle()
                    .fill(status.color)
                    .frame(width: 8, height: 8)
                
                Text(status.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(status.color)
            }
        }
        .padding(.vertical, 8)
    }
}

struct RestRecommendationRow: View {
    let recommendation: RecoveryAnalytics.RestDayRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(recommendation.muscleGroup.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(recommendation.daysUntilReady) days")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(recommendation.severity.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(recommendation.severity.color.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Text(recommendation.reason)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

struct ExportAnalyticsSheet: View {
    @Environment(\.dismiss) private var dismiss
    let dashboard: AdvancedAnalyticsDashboard?
    @Binding var selectedFormat: AnalyticsExport.ExportFormat
    @State private var isExporting = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Export Analytics")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Choose a format to export your analytics data")
                        .foregroundColor(.secondary)
                }
                
                VStack(spacing: 12) {
                    ForEach(AnalyticsExport.ExportFormat.allCases, id: \.self) { format in
                        ExportFormatRow(
                            format: format,
                            isSelected: selectedFormat == format,
                            action: { selectedFormat = format }
                        )
                    }
                }
                
                Spacer()
                
                Button(action: exportAnalytics) {
                    if isExporting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Export")
                    }
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(dashboard == nil ? Color.gray : Color.blue)
                .cornerRadius(12)
                .disabled(dashboard == nil || isExporting)
            }
            .padding(20)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func exportAnalytics() {
        guard let dashboard = dashboard else { return }
        
        isExporting = true
        
        // Simulate export process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isExporting = false
            dismiss()
        }
    }
}

struct ExportFormatRow: View {
    let format: AnalyticsExport.ExportFormat
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(format.displayName)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
            .background(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}

#Preview {
    VolumeAnalyticsView(analytics: VolumeAnalytics(
        totalVolume: 50000,
        volumeByMuscleGroup: [:],
        volumeTrend: .increasing,
        weeklyVolumeAverage: 2500,
        monthlyVolumeAverage: 10000,
        volumeDistribution: VolumeAnalytics.VolumeDistribution(
            upperBody: 25000,
            lowerBody: 20000,
            core: 5000,
            cardio: 0
        ),
        optimalVolumeRecommendation: 2750
    ))
}
