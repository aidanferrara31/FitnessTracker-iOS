import SwiftUI
import CoreData

struct ProgressView: View {
    @Environment(\.managedObjectContext) private var context
    @State private var analyticsService: ProgressAnalyticsService
    @State private var achievementSystem: AchievementSystem
    
    @State private var selectedTimeRange: TimeRange = .month
    @State private var progressSummary: ProgressSummary?
    @State private var strengthProgressionData: [StrengthProgressionData] = []
    @State private var frequencyChart: ChartData?
    @State private var muscleGroupProgress: [MuscleGroupProgress] = []
    @State private var isLoading = false
    @State private var showingAchievements = false
    
    init() {
        let context = PersistenceController.shared.container.viewContext
        self._analyticsService = State(wrappedValue: ProgressAnalyticsService(context: context))
        self._achievementSystem = State(wrappedValue: AchievementSystem(context: context))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // Time Range Selector
                    timeRangeSelector
                    
                    // Progress Summary
                    if let summary = progressSummary {
                        progressSummarySection(summary)
                    }
                    
                    // Charts Section
                    chartsSection
                    
                    // Achievements Section
                    achievementsSection
                    
                    // Muscle Group Progress
                    muscleGroupSection
                    
                    // Strength Progression
                    strengthProgressionSection
                }
                .padding()
            }
            .navigationTitle("Progress Analytics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: AdvancedAnalyticsView()) {
                        HStack(spacing: 4) {
                            Image(systemName: "chart.bar.doc.horizontal")
                            Text("Advanced")
                        }
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAchievements = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.orange)
                    }
                }
            }
            .sheet(isPresented: $showingAchievements) {
                AchievementsView()
                    .environmentObject(achievementSystem)
            }
            .refreshable {
                await loadProgressData()
            }
            .task {
                await loadProgressData()
            }
            .onChange(of: selectedTimeRange) { _, _ in
                Task {
                    await loadProgressData()
                }
            }
        }
    }
    
    // MARK: - Time Range Selector
    
    private var timeRangeSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(TimeRange.allCases, id: \.self) { timeRange in
                    Button {
                        selectedTimeRange = timeRange
                    } label: {
                        Text(timeRange.displayName)
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                selectedTimeRange == timeRange ?
                                    AnyView(Color.blue) :
                                    AnyView(Color(.systemGray6))
                            )
                            .foregroundColor(
                                selectedTimeRange == timeRange ? .white : .primary
                            )
                            .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Progress Summary Section
    
    private func progressSummarySection(_ summary: ProgressSummary) -> some View {
        VStack(spacing: 16) {
            // Quick Stats Cards
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                statCard(
                    title: "Total Workouts",
                    value: "\(summary.totalWorkouts)",
                    subtitle: selectedTimeRange.displayName,
                    icon: "figure.strengthtraining.traditional",
                    color: .blue
                )
                
                statCard(
                    title: "Avg Duration",
                    value: formatDuration(summary.averageWorkoutDuration),
                    subtitle: "per workout",
                    icon: "clock.fill",
                    color: .green
                )
                
                statCard(
                    title: "This Week",
                    value: "\(summary.currentWeekWorkouts)/\(summary.targetWeeklyWorkouts)",
                    subtitle: "workouts",
                    icon: "calendar.badge.checkmark",
                    color: .orange
                )
                
                statCard(
                    title: "Consistency",
                    value: "\(Int(summary.consistencyScore))%",
                    subtitle: "score",
                    icon: "chart.line.uptrend.xyaxis",
                    color: .purple
                )
            }
        }
    }
    
    private func statCard(title: String, value: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Charts Section
    
    private var chartsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Analytics")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            if let chart = frequencyChart {
                ProgressChart(chartData: chart)
            } else if isLoading {
                chartPlaceholder
            }
        }
    }
    
    private var chartPlaceholder: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Loading analytics...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
        .background(.regularMaterial)
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    // MARK: - Achievements Section
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Achievements")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    showingAchievements = true
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
            
            if achievementSystem.recentlyEarned.isEmpty {
                noAchievementsView
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(achievementSystem.recentlyEarned.prefix(3)) { achievement in
                            AchievementCard(achievement: achievement)
                                .frame(width: 280)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
    
    private var noAchievementsView: some View {
        VStack(spacing: 12) {
            Image(systemName: "trophy")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Achievements Yet")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text("Complete workouts to start earning achievements")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    // MARK: - Muscle Group Section
    
    private var muscleGroupSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Muscle Group Progress")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            if muscleGroupProgress.isEmpty {
                noDataPlaceholder("No muscle group data available")
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                    ForEach(muscleGroupProgress.prefix(6), id: \.muscleGroup) { progress in
                        muscleGroupCard(progress)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func muscleGroupCard(_ progress: MuscleGroupProgress) -> some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: progress.muscleGroup.systemImageName)
                    .font(.title3)
                    .foregroundColor(Color(hex: progress.progressTrend.color))
                
                Spacer()
                
                Image(systemName: progress.progressTrend.systemImageName)
                    .font(.caption)
                    .foregroundColor(Color(hex: progress.progressTrend.color))
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(progress.muscleGroup.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text("\(progress.workoutFrequency) sessions")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                if let lastWorked = progress.lastWorkedOut {
                    Text("Last: \(lastWorked.formatted(.dateTime.month().day()))")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(8)
    }
    
    // MARK: - Strength Progression Section
    
    private var strengthProgressionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Strength Progressions")
                .font(.headline)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            if strengthProgressionData.isEmpty {
                noDataPlaceholder("No strength progression data available")
            } else {
                ForEach(strengthProgressionData.prefix(3), id: \.exerciseId) { progression in
                    strengthProgressionCard(progression)
                }
                .padding(.horizontal)
            }
        }
    }
    
    private func strengthProgressionCard(_ progression: StrengthProgressionData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(progression.exerciseName)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if let currentMax = progression.currentMaxWeight {
                        Text("Current Max: \(Int(currentMax)) lbs")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if progression.hasImprovement {
                    VStack(alignment: .trailing, spacing: 2) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.right")
                                .font(.caption2)
                                .foregroundColor(.green)
                            
                            Text("+\(String(format: "%.1f", progression.progressPercentage))%")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.green)
                        }
                        
                        Text("\(progression.totalSessions) sessions")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Mini progress chart placeholder
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.blue.opacity(0.1))
                .frame(height: 8)
                .overlay(
                    GeometryReader { geometry in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.blue)
                            .frame(width: geometry.size.width * 0.7) // Simulated progress
                    },
                    alignment: .leading
                )
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
    }
    
    // MARK: - Helper Views
    
    private func noDataPlaceholder(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 30))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    // MARK: - Helper Methods
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration / 60)
        if minutes >= 60 {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            return "\(hours)h \(remainingMinutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    @MainActor
    private func loadProgressData() async {
        isLoading = true
        
        do {
            // Load progress summary
            progressSummary = try await analyticsService.generateProgressSummary(timeRange: selectedTimeRange)
            
            // Load strength progression data
            strengthProgressionData = try await analyticsService.generateStrengthProgressionData(timeRange: selectedTimeRange)
            
            // Load frequency chart
            frequencyChart = try await analyticsService.generateWorkoutFrequencyChart(timeRange: selectedTimeRange)
            
            // Load muscle group progress
            muscleGroupProgress = try await analyticsService.generateMuscleGroupProgress(timeRange: selectedTimeRange)
            
            // Update achievements
            await achievementSystem.updateProgress()
            
        } catch {
            print("Error loading progress data: \(error)")
        }
        
        isLoading = false
    }
}

// MARK: - Achievements View

struct AchievementsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var achievementSystem: AchievementSystem
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Achievement Stats
                    achievementStatsSection
                    
                    // Recent Achievements
                    if !achievementSystem.recentlyEarned.isEmpty {
                        achievementSection("Recently Earned", achievements: achievementSystem.recentlyEarned)
                    }
                    
                    // Near Completion
                    let nearCompletion = achievementSystem.allAchievements.filter { !$0.isEarned && $0.progress > 0.5 }
                    if !nearCompletion.isEmpty {
                        achievementSection("Almost There", achievements: Array(nearCompletion.prefix(5)))
                    }
                    
                    // All Achievements
                    achievementSection("All Achievements", achievements: achievementSystem.allAchievements)
                }
                .padding()
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var achievementStatsSection: some View {
        VStack(spacing: 16) {
            // Level and Experience
            VStack(spacing: 8) {
                Text("Level \(achievementSystem.userStats.level)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("\(achievementSystem.userStats.totalPoints) XP")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Experience Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                            .cornerRadius(4)
                        
                        Rectangle()
                            .fill(LinearGradient(gradient: Gradient(colors: [.blue, .purple]), startPoint: .leading, endPoint: .trailing))
                            .frame(
                                width: geometry.size.width * (Double(achievementSystem.userStats.experienceThisLevel) / Double(achievementSystem.userStats.experienceForCurrentLevel)),
                                height: 8
                            )
                            .cornerRadius(4)
                    }
                }
                .frame(height: 8)
                
                Text("\(achievementSystem.userStats.experienceThisLevel) / \(achievementSystem.userStats.experienceForCurrentLevel) XP to next level")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(.regularMaterial)
            .cornerRadius(12)
            
            // Achievement Categories
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                categoryCard("Common", count: achievementSystem.userStats.commonAchievements, color: .gray)
                categoryCard("Rare", count: achievementSystem.userStats.rareAchievements, color: .blue)
                categoryCard("Epic", count: achievementSystem.userStats.epicAchievements, color: .purple)
            }
        }
    }
    
    private func categoryCard(_ title: String, count: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial)
        .cornerRadius(8)
    }
    
    private func achievementSection(_ title: String, achievements: [Achievement]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(achievements) { achievement in
                    AchievementCard(achievement: achievement)
                }
            }
        }
    }
}

#Preview {
    ProgressView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
