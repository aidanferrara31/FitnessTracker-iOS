import SwiftUI
import Charts

struct AdvancedAnalyticsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var analyticsService: AdvancedAnalyticsService?
    @State private var selectedTimeFrame: AnalyticsTimeFrame = .month
    @State private var analyticsDashboard: AdvancedAnalyticsDashboard?
    @State private var isLoading = false
    @State private var selectedTab: AnalyticsTab = .overview
    @State private var showingExportSheet = false
    @State private var exportFormat: AnalyticsExport.ExportFormat = .pdf
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if isLoading {
                    AnalyticsLoadingView()
                } else if let dashboard = analyticsDashboard {
                    analyticsContent(dashboard)
                } else {
                    EmptyAnalyticsView {
                        loadAnalytics()
                    }
                }
            }
            .navigationTitle("Advanced Analytics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    timeFramePicker
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingExportSheet = true }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .disabled(analyticsDashboard == nil)
                }
            }
            .onAppear {
                setupService()
                loadAnalytics()
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportAnalyticsSheet(
                    dashboard: analyticsDashboard,
                    selectedFormat: $exportFormat
                )
            }
        }
    }
    
    private var timeFramePicker: some View {
        Menu {
            ForEach(AnalyticsTimeFrame.allCases, id: \.self) { timeFrame in
                Button(timeFrame.displayName) {
                    selectedTimeFrame = timeFrame
                    loadAnalytics()
                }
            }
        } label: {
            HStack {
                Text(selectedTimeFrame.shortName)
                Image(systemName: "chevron.down")
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.blue)
        }
    }
    
    @ViewBuilder
    private func analyticsContent(_ dashboard: AdvancedAnalyticsDashboard) -> some View {
        VStack(spacing: 0) {
            // Tab Picker
            analyticsTabPicker
            
            // Tab Content
            TabView(selection: $selectedTab) {
                OverviewAnalyticsView(dashboard: dashboard)
                    .tag(AnalyticsTab.overview)
                
                StrengthAnalyticsView(analytics: dashboard.strengthAnalytics)
                    .tag(AnalyticsTab.strength)
                
                VolumeAnalyticsView(analytics: dashboard.volumeAnalytics)
                    .tag(AnalyticsTab.volume)
                
                RecoveryAnalyticsView(analytics: dashboard.recoveryAnalytics)
                    .tag(AnalyticsTab.recovery)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
    }
    
    private var analyticsTabPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                ForEach(AnalyticsTab.allCases, id: \.self) { tab in
                    AnalyticsTabButton(
                        tab: tab,
                        isSelected: selectedTab == tab,
                        action: { selectedTab = tab }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
    
    private func setupService() {
        if analyticsService == nil {
            analyticsService = AdvancedAnalyticsService(context: viewContext)
        }
    }
    
    private func loadAnalytics() {
        guard let service = analyticsService else { return }
        
        isLoading = true
        
        Task {
            do {
                let dashboard = try await service.generateAdvancedAnalytics(timeFrame: selectedTimeFrame)
                
                await MainActor.run {
                    self.analyticsDashboard = dashboard
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.isLoading = false
                    print("Error loading analytics: \(error)")
                }
            }
        }
    }
}

// MARK: - Analytics Tabs

enum AnalyticsTab: String, CaseIterable {
    case overview = "Overview"
    case strength = "Strength"
    case volume = "Volume"
    case recovery = "Recovery"
    
    var icon: String {
        switch self {
        case .overview: return "chart.bar.fill"
        case .strength: return "dumbbell.fill"
        case .volume: return "chart.line.uptrend.xyaxis"
        case .recovery: return "bed.double.fill"
        }
    }
}

struct AnalyticsTabButton: View {
    let tab: AnalyticsTab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.title3)
                
                Text(tab.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .blue : .secondary)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Overview Analytics View

struct OverviewAnalyticsView: View {
    let dashboard: AdvancedAnalyticsDashboard
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Fitness Score Card
                fitnessScoreCard
                
                // Key Metrics Grid
                keyMetricsGrid
                
                // Insights Section
                insightsSection
                
                // Quick Charts
                quickChartsSection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
    
    private var fitnessScoreCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Overall Fitness Score")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text(dashboard.timeFrame.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color(.systemGray5), lineWidth: 8)
                        .frame(width: 120, height: 120)
                    
                    Circle()
                        .trim(from: 0, to: dashboard.overallFitnessScore)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .green],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.0), value: dashboard.overallFitnessScore)
                    
                    VStack {
                        Text(dashboard.fitnessGrade)
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(String(format: "%.0f%%", dashboard.overallFitnessScore * 100))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text("Your overall fitness performance")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var keyMetricsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
            AnalyticsMetricCard(
                title: "Total Workouts",
                value: "\(dashboard.workoutMetrics.totalWorkouts)",
                subtitle: dashboard.workoutMetrics.formattedFrequency,
                icon: "figure.strengthtraining.traditional",
                color: .blue
            )
            
            AnalyticsMetricCard(
                title: "Consistency",
                value: dashboard.workoutMetrics.consistencyGrade,
                subtitle: String(format: "%.0f%% score", dashboard.workoutMetrics.consistencyScore * 100),
                icon: "calendar",
                color: .green
            )
            
            AnalyticsMetricCard(
                title: "Strength Gain",
                value: String(format: "%.1f%%", dashboard.strengthAnalytics.overallStrengthGain),
                subtitle: "Average improvement",
                icon: "dumbbell.fill",
                color: .red
            )
            
            AnalyticsMetricCard(
                title: "Recovery Score",
                value: String(format: "%.0f%%", dashboard.recoveryAnalytics.recoveryScore * 100),
                subtitle: dashboard.recoveryAnalytics.overtrainingRisk.displayName,
                icon: "bed.double.fill",
                color: dashboard.recoveryAnalytics.overtrainingRisk.color
            )
        }
    }
    
    private var insightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Key Insights")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                ForEach(dashboard.keyInsights, id: \.self) { insight in
                    InsightRow(insight: insight)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var quickChartsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Quick Charts")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 16) {
                // Volume Trend Chart
                volumeTrendChart
                
                // Muscle Group Distribution
                muscleGroupChart
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var volumeTrendChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Volume Trend")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: dashboard.volumeAnalytics.volumeTrend.icon)
                    Text(dashboard.volumeAnalytics.volumeTrend.displayName)
                }
                .font(.caption)
                .foregroundColor(dashboard.volumeAnalytics.volumeTrend.color)
            }
            
            // Placeholder chart - would use real data
            RoundedRectangle(cornerRadius: 8)
                .fill(LinearGradient(
                    colors: [.blue.opacity(0.3), .blue.opacity(0.1)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(height: 80)
                .overlay(
                    Text("Volume Chart")
                        .font(.caption)
                        .foregroundColor(.secondary)
                )
        }
    }
    
    private var muscleGroupChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Volume Distribution")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 8) {
                VolumeBar(
                    title: "Upper",
                    value: dashboard.volumeAnalytics.volumeDistribution.upperBody,
                    total: dashboard.volumeAnalytics.totalVolume,
                    color: .blue
                )
                
                VolumeBar(
                    title: "Lower",
                    value: dashboard.volumeAnalytics.volumeDistribution.lowerBody,
                    total: dashboard.volumeAnalytics.totalVolume,
                    color: .green
                )
                
                VolumeBar(
                    title: "Core",
                    value: dashboard.volumeAnalytics.volumeDistribution.core,
                    total: dashboard.volumeAnalytics.totalVolume,
                    color: .orange
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct AnalyticsMetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

struct InsightRow: View {
    let insight: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.hasPrefix("⚠️") ? "exclamationmark.triangle.fill" : "lightbulb.fill")
                .font(.caption)
                .foregroundColor(insight.hasPrefix("⚠️") ? .orange : .blue)
                .frame(width: 16)
            
            Text(insight)
                .font(.subheadline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

struct VolumeBar: View {
    let title: String
    let value: Double
    let total: Double
    let color: Color
    
    private var percentage: Double {
        guard total > 0 else { return 0 }
        return value / total
    }
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            VStack(spacing: 2) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(color)
                    .frame(height: max(4, 40 * percentage))
                
                if 40 * percentage < 4 {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.systemGray5))
                        .frame(height: 40 - 4)
                } else {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.systemGray5))
                        .frame(height: 40 * (1 - percentage))
                }
            }
            .frame(width: 20, height: 40)
            
            Text(String(format: "%.0f%%", percentage * 100))
                .font(.caption2)
                .fontWeight(.medium)
        }
        .frame(maxWidth: .infinity)
    }
}

struct EmptyAnalyticsView: View {
    let onRefresh: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text("No Analytics Data")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Complete some workouts to see your analytics")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Refresh", action: onRefresh)
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(8)
        }
        .padding(40)
    }
}

struct AnalyticsLoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Analyzing your fitness data...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    AdvancedAnalyticsView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
