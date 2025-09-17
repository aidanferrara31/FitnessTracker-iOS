import SwiftUI

/// Component displaying key progress metrics and trends on the dashboard
struct DashboardProgressSummaryView: View {
    let progressSummary: DashboardProgressSummary
    let onViewFullProgress: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title2)
                    .foregroundColor(.green)
                
                Text("Progress Summary")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    onViewFullProgress()
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            // Progress metrics
            VStack(spacing: 16) {
                // Weekly progress
                WeeklyProgressView(progressSummary: progressSummary)
                
                // Key metrics
                HStack(spacing: 16) {
                    MetricCard(
                        title: "Consistency",
                        value: "\(progressSummary.consistencyScore)%",
                        icon: "target",
                        color: consistencyColor(progressSummary.consistencyScore),
                        trend: consistencyTrend(progressSummary.consistencyScore)
                    )
                    
                MetricCard(
                    title: "Total Workouts",
                    value: "\(progressSummary.totalWorkouts)",
                    icon: "figure.strengthtraining.traditional",
                    color: .blue,
                    trend: .stable
                )
                }
                
                // Additional insights
                if let strongestExercise = progressSummary.strongestExercise {
                    InsightCard(
                        title: "Strongest Exercise",
                        value: strongestExercise,
                        icon: "trophy.fill",
                        color: .yellow
                    )
                }
                
                if progressSummary.improvementPercentage > 0 {
                    InsightCard(
                        title: "Best Improvement",
                        value: "\(Int(progressSummary.improvementPercentage))% increase",
                        icon: "arrow.up.circle.fill",
                        color: .green
                    )
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func consistencyColor(_ score: Int) -> Color {
        switch score {
        case 80...: return .green
        case 60..<80: return .orange
        default: return .red
        }
    }
    
    private func consistencyTrend(_ score: Int) -> TrendDirection {
        switch score {
        case 80...: return .up
        case 60..<80: return .stable
        default: return .down
        }
    }
}

// MARK: - Weekly Progress View

private struct WeeklyProgressView: View {
    let progressSummary: DashboardProgressSummary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("This Week")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(progressSummary.weeklyWorkouts)/\(progressSummary.weeklyTarget) workouts")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.systemGray5))
                        .frame(height: 8)
                    
                    // Progress
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(
                            colors: [.blue, .green],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * progressSummary.weeklyProgress, height: 8)
                        .animation(.easeInOut(duration: 0.5), value: progressSummary.weeklyProgress)
                }
            }
            .frame(height: 8)
            
            // Progress description
            HStack {
                if progressSummary.weeklyWorkouts >= progressSummary.weeklyTarget {
                    Label("Goal achieved!", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    let remaining = progressSummary.weeklyTarget - progressSummary.weeklyWorkouts
                    Text("\(remaining) more workout\(remaining == 1 ? "" : "s") to reach your goal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Metric Card

private struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: TrendDirection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
                
                Spacer()
                
                if trend != .stable {
                    Image(systemName: trend.systemImageName)
                        .font(.caption)
                        .foregroundColor(trend.color)
                }
            }
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}

// MARK: - Insight Card

private struct InsightCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 32, height: 32)
                
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(10)
    }
}


// MARK: - Progress Statistics View

struct ProgressStatisticsView: View {
    let progressSummary: DashboardProgressSummary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Statistics")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                StatisticItem(
                    title: "Weekly Goal",
                    value: "\(progressSummary.weeklyWorkouts)/\(progressSummary.weeklyTarget)",
                    subtitle: "workouts completed",
                    color: .blue
                )
                
                StatisticItem(
                    title: "Consistency",
                    value: "\(progressSummary.consistencyScore)%",
                    subtitle: "weekly average",
                    color: consistencyColor(progressSummary.consistencyScore)
                )
                
                StatisticItem(
                    title: "Total Sessions",
                    value: "\(progressSummary.totalWorkouts)",
                    subtitle: "workouts completed",
                    color: .purple
                )
                
                if progressSummary.improvementPercentage > 0 {
                    StatisticItem(
                        title: "Best Progress",
                        value: "+\(Int(progressSummary.improvementPercentage))%",
                        subtitle: "strength gain",
                        color: .green
                    )
                }
            }
        }
    }
    
    private func consistencyColor(_ score: Int) -> Color {
        switch score {
        case 80...: return .green
        case 60..<80: return .orange
        default: return .red
        }
    }
}

// MARK: - Statistic Item

private struct StatisticItem: View {
    let title: String
    let value: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    VStack(spacing: 20) {
        DashboardProgressSummaryView(
            progressSummary: DashboardProgressSummary(
                weeklyWorkouts: 2,
                weeklyTarget: 3,
                consistencyScore: 75,
                totalWorkouts: 24,
                strongestExercise: "Bench Press",
                improvementPercentage: 15.5
            ),
            onViewFullProgress: { }
        )
        
        DashboardProgressSummaryView(
            progressSummary: DashboardProgressSummary(
                weeklyWorkouts: 4,
                weeklyTarget: 3,
                consistencyScore: 95,
                totalWorkouts: 67,
                strongestExercise: "Deadlift",
                improvementPercentage: 25.0
            ),
            onViewFullProgress: { }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
