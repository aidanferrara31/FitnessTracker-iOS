import SwiftUI
import CoreData

struct AICoachView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var selectedPersonality: AICoachPersonality = .supportive
    @State private var currentTab: AICoachTab = .overview
    @State private var progressRecommendations: [ProgressRecommendation] = []
    @State private var recentWorkoutSummary: AIWorkoutSummary?
    @State private var showingPersonalitySelector = false
    @State private var isLoadingRecommendations = false
    
    private let aiCoachService = AICoachService.shared
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Custom Tab Picker
                AICoachTabPicker(selectedTab: $currentTab)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                
                // Tab Content
                TabView(selection: $currentTab) {
                    // Overview Tab
                    OverviewTabView(
                        personality: selectedPersonality,
                        recentSummary: recentWorkoutSummary,
                        recommendations: progressRecommendations,
                        onPersonalityTap: { showingPersonalitySelector = true }
                    )
                    .tag(AICoachTab.overview)
                    
                    // Progress Tab
                    ProgressTabView(
                        personality: selectedPersonality,
                        recommendations: progressRecommendations
                    )
                    .tag(AICoachTab.progress)
                    
                    // History Tab
                    HistoryTabView(personality: selectedPersonality)
                        .tag(AICoachTab.history)
                    
                    // Settings Tab
                    SettingsTabView(
                        selectedPersonality: $selectedPersonality,
                        onPersonalityChanged: handlePersonalityChange
                    )
                    .tag(AICoachTab.settings)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationTitle("AI Coach")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingPersonalitySelector = true }) {
                        CoachAvatarView(personality: selectedPersonality, size: 32)
                    }
                }
            }
            .sheet(isPresented: $showingPersonalitySelector) {
                PersonalitySelectionSheet(
                    selectedPersonality: $selectedPersonality,
                    onPersonalityChanged: handlePersonalityChange
                )
            }
            .task {
                await loadInitialData()
            }
        }
    }
    
    private func handlePersonalityChange(_ personality: AICoachPersonality) {
        selectedPersonality = personality
        aiCoachService.setCoachPersonality(personality, context: viewContext)
        
        // Refresh recommendations with new personality
        Task {
            await loadProgressRecommendations()
        }
    }
    
    @MainActor
    private func loadInitialData() async {
        // Load user's saved personality
        selectedPersonality = aiCoachService.loadUserCoachPersonality(context: viewContext)
        
        // Load progress recommendations
        await loadProgressRecommendations()
        
        // Load recent workout summary
        loadRecentWorkoutSummary()
    }
    
    @MainActor
    private func loadProgressRecommendations() async {
        isLoadingRecommendations = true
        
        // Fetch recent workout sessions
        let recentSessions = fetchRecentWorkoutSessions(limit: 10)
        
        // Generate recommendations
        progressRecommendations = await aiCoachService.generateProgressRecommendations(
            basedOn: recentSessions,
            context: viewContext
        )
        
        isLoadingRecommendations = false
    }
    
    private func loadRecentWorkoutSummary() {
        if let recentSession = fetchRecentWorkoutSessions(limit: 1).first,
           let summaryData = recentSession.aiSummary,
           let summary = decodeAISummary(from: summaryData) {
            recentWorkoutSummary = summary
        }
    }
    
    private func fetchRecentWorkoutSessions(limit: Int) -> [WorkoutSession] {
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == YES")
        request.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try viewContext.fetch(request)
        } catch {
            print("Error fetching workout sessions: \(error)")
            return []
        }
    }
    
    private func decodeAISummary(from jsonString: String) -> AIWorkoutSummary? {
        guard let data = jsonString.data(using: .utf8) else { return nil }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(AIWorkoutSummary.self, from: data)
        } catch {
            print("Error decoding AI summary: \(error)")
            return nil
        }
    }
}

// MARK: - AI Coach Tab Picker

private struct AICoachTabPicker: View {
    @Binding var selectedTab: AICoachTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AICoachTab.allCases, id: \.self) { tab in
                Button(action: { selectedTab = tab }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: .medium))
                        
                        Text(tab.title)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(selectedTab == tab ? .blue : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .background(
            HStack {
                ForEach(AICoachTab.allCases, id: \.self) { tab in
                    if selectedTab == tab {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.blue.opacity(0.1))
                            .frame(maxWidth: .infinity)
                    } else {
                        Color.clear
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.8), value: selectedTab)
        )
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

// MARK: - Overview Tab View

private struct OverviewTabView: View {
    let personality: AICoachPersonality
    let recentSummary: AIWorkoutSummary?
    let recommendations: [ProgressRecommendation]
    let onPersonalityTap: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Welcome Section
                WelcomeSection(
                    personality: personality,
                    onPersonalityTap: onPersonalityTap
                )
                
                // Recent Workout Summary (if available)
                if let summary = recentSummary {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Workout Summary")
                            .font(.headline)
                            .fontWeight(.bold)
                            .padding(.horizontal, 20)
                        
                        AIWorkoutSummaryView(summary: summary)
                    }
                }
                
                // Quick Recommendations
                if !recommendations.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Recommendations")
                            .font(.headline)
                            .fontWeight(.bold)
                            .padding(.horizontal, 20)
                        
                        CompactRecommendationsView(
                            recommendations: recommendations,
                            personality: personality
                        )
                        .padding(.horizontal, 20)
                    }
                }
                
                // Daily Motivation
                DailyMotivationSection(personality: personality)
            }
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Welcome Section

private struct WelcomeSection: View {
    let personality: AICoachPersonality
    let onPersonalityTap: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Button(action: onPersonalityTap) {
                CoachAvatarView(personality: personality, size: 80)
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(spacing: 8) {
                Text("Welcome back!")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Your \(personality.displayName) is here to help")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Text(getWelcomeMessage())
                .font(.body)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(personalityColor.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(personalityColor.opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
        }
    }
    
    private func getWelcomeMessage() -> String {
        let context = MotivationalContext(
            exerciseCount: 0,
            completionRate: 0,
            workoutDuration: 0,
            difficultyLevel: .beginner,
            userExperienceLevel: "beginner"
        )
        
        return aiCoachService.generateMotivationalMessage(for: context, type: .progressCelebration)
    }
    
    private var personalityColor: Color {
        switch personality {
        case .supportive: .green
        case .drillSergeant: .red
        case .dataAnalyst: .blue
        case .zenMaster: .purple
        }
    }
    
    private let aiCoachService = AICoachService.shared
}

// MARK: - Daily Motivation Section

private struct DailyMotivationSection: View {
    let personality: AICoachPersonality
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily Motivation")
                .font(.headline)
                .fontWeight(.bold)
                .padding(.horizontal, 20)
            
            AIMotivationalMessageView(
                message: getDailyMessage(),
                personality: personality,
                messageType: .motivationalPush
            )
            .padding(.horizontal, 20)
        }
    }
    
    private func getDailyMessage() -> String {
        let context = MotivationalContext(
            exerciseCount: 5,
            completionRate: 0.8,
            workoutDuration: 2700,
            difficultyLevel: .intermediate,
            userExperienceLevel: "intermediate"
        )
        
        return aiCoachService.generateMotivationalMessage(for: context, type: .motivationalPush)
    }
    
    private let aiCoachService = AICoachService.shared
}

// MARK: - Progress Tab View

private struct ProgressTabView: View {
    let personality: AICoachPersonality
    let recommendations: [ProgressRecommendation]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if recommendations.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 50))
                            .foregroundColor(.blue)
                        
                        Text("Building Your Progress Profile")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Complete a few more workouts to receive personalized recommendations.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    ProgressRecommendationsView(
                        recommendations: recommendations,
                        personality: personality
                    )
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - History Tab View

private struct HistoryTabView: View {
    let personality: AICoachPersonality
    @Environment(\.managedObjectContext) private var viewContext
    @State private var workoutSessions: [WorkoutSession] = []
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if workoutSessions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        
                        Text("No Workout History")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text("Your completed workouts with AI analysis will appear here.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(workoutSessions, id: \.objectID) { session in
                            WorkoutHistoryCard(session: session, personality: personality)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
        .onAppear {
            loadWorkoutHistory()
        }
    }
    
    private func loadWorkoutHistory() {
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == YES AND aiSummary != nil")
        request.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]
        request.fetchLimit = 20
        
        do {
            workoutSessions = try viewContext.fetch(request)
        } catch {
            print("Error fetching workout history: \(error)")
            workoutSessions = []
        }
    }
}

// MARK: - Workout History Card

private struct WorkoutHistoryCard: View {
    let session: WorkoutSession
    let personality: AICoachPersonality
    @State private var showingSummary = false
    
    var body: some View {
        Button(action: { showingSummary = true }) {
            HStack(spacing: 12) {
                // Date Circle
                VStack(spacing: 2) {
                    Text(session.startTime?.formatted(.dateTime.day()) ?? "")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text(session.startTime?.formatted(.dateTime.month(.abbreviated)) ?? "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(width: 50, height: 50)
                .background(Circle().fill(.blue.opacity(0.1)))
                
                // Workout Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.routine?.safeName ?? "Workout")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("\(session.totalDuration / 60) min • \(session.exerciseArray.count) exercises")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if session.aiSummary != nil {
                        HStack(spacing: 4) {
                            Image(systemName: "brain.head.profile")
                                .foregroundColor(.blue)
                            
                            Text("AI Analysis Available")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $showingSummary) {
            if let summaryData = session.aiSummary,
               let summary = decodeAISummary(from: summaryData) {
                AIWorkoutSummaryView(summary: summary)
            }
        }
    }
    
    private func decodeAISummary(from jsonString: String) -> AIWorkoutSummary? {
        guard let data = jsonString.data(using: .utf8) else { return nil }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(AIWorkoutSummary.self, from: data)
        } catch {
            print("Error decoding AI summary: \(error)")
            return nil
        }
    }
}

// MARK: - Settings Tab View

private struct SettingsTabView: View {
    @Binding var selectedPersonality: AICoachPersonality
    let onPersonalityChanged: (AICoachPersonality) -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                AICoachPersonalitySelector(
                    selectedPersonality: $selectedPersonality,
                    onPersonalityChanged: onPersonalityChanged
                )
            }
            .padding(.top, 20)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Personality Selection Sheet

private struct PersonalitySelectionSheet: View {
    @Binding var selectedPersonality: AICoachPersonality
    let onPersonalityChanged: (AICoachPersonality) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            AICoachPersonalitySelector(
                selectedPersonality: $selectedPersonality,
                onPersonalityChanged: { personality in
                    onPersonalityChanged(personality)
                    dismiss()
                }
            )
            .padding()
            .navigationTitle("Choose Coach")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Types

private enum AICoachTab: String, CaseIterable {
    case overview = "Overview"
    case progress = "Progress"
    case history = "History"
    case settings = "Settings"
    
    var title: String {
        return rawValue
    }
    
    var icon: String {
        switch self {
        case .overview:
            return "house.fill"
        case .progress:
            return "chart.line.uptrend.xyaxis"
        case .history:
            return "clock.arrow.circlepath"
        case .settings:
            return "gearshape.fill"
        }
    }
}

#Preview {
    AICoachView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
