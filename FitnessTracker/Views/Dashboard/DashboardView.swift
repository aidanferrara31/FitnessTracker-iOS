import SwiftUI

struct DashboardView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingQuickWorkoutSheet = false
    @State private var showingActivityDetail: RecentActivityItem?
    @State private var showingRoutines = false
    @State private var showingProgress = false
    @State private var showingLiveWorkout = false
    
    // Create services lazily using the environment context
    @State private var dashboardService: DashboardService?
    @State private var liveWorkoutManager: LiveWorkoutSessionManager?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                if let service = dashboardService {
                    if service.isLoading {
                        LoadingView()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 20) {
                                // Header
                                DashboardHeader()
                                
                                // Today's Workout
                                if let dashboardData = service.dashboardData {
                                    TodaysWorkoutCard(
                                        todaysWorkout: dashboardData.todaysWorkout,
                                        onStartWorkout: startWorkout,
                                        onContinueWorkout: continueWorkout
                                    )
                                    
                                    // Quick Start Section
                                    QuickStartSection(
                                        quickStartOptions: dashboardData.quickStartOptions,
                                        onStartRoutine: startWorkout,
                                        onCreateQuickWorkout: { showingQuickWorkoutSheet = true },
                                        onBrowseRoutines: { showingRoutines = true }
                                    )
                                    
                                    // Progress Summary
                                    DashboardProgressSummaryView(
                                        progressSummary: dashboardData.progressSummary,
                                        onViewFullProgress: { showingProgress = true }
                                    )
                                    
                                    // Recent Activity
                                    RecentActivityFeed(
                                        activities: dashboardData.recentActivity,
                                        onActivityTap: { activity in
                                            showingActivityDetail = activity
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 100) // Account for tab bar
                        }
                        .refreshable {
                            await service.loadDashboardData()
                        }
                    }
                } else {
                    LoadingView()
                }
            }
            .navigationBarHidden(true)
        }
        .task {
            // Initialize services
            if dashboardService == nil {
                dashboardService = DashboardService(context: viewContext)
                liveWorkoutManager = LiveWorkoutSessionManager(context: viewContext)
            }
            
            // Load dashboard data
            await dashboardService?.loadDashboardData()
        }
        .sheet(isPresented: $showingQuickWorkoutSheet) {
            QuickWorkoutCreationSheet { duration, focus, difficulty in
                createQuickWorkout(duration: duration, focus: focus, difficulty: difficulty)
            }
        }
        .sheet(item: $showingActivityDetail) { activity in
            ActivityDetailSheet(activity: activity)
        }
        .sheet(isPresented: $showingRoutines) {
            NavigationView {
                VStack {
                    HStack {
                        Text("Routines")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Button("Done") {
                            showingRoutines = false
                        }
                        .fontWeight(.semibold)
                    }
                    .padding()
                    
                    RoutinesView()
                        .navigationBarHidden(true)
                }
            }
        }
        .sheet(isPresented: $showingProgress) {
            NavigationView {
                VStack {
                    HStack {
                        Text("Progress")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Spacer()
                        
                        Button("Done") {
                            showingProgress = false
                        }
                        .fontWeight(.semibold)
                    }
                    .padding()
                    
                    ProgressView()
                        .navigationBarHidden(true)
                }
            }
        }
        .sheet(isPresented: $showingLiveWorkout) {
            if let manager = liveWorkoutManager,
               let routine = manager.currentRoutine {
                NavigationView {
                    VStack {
                        HStack {
                            Text("Live Workout")
                                .font(.title)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Button("Done") {
                                showingLiveWorkout = false
                            }
                            .fontWeight(.semibold)
                        }
                        .padding()
                        
                        LiveWorkoutView(routine: routine)
                            .navigationBarHidden(true)
                    }
                }
            }
        }
        .onAppear {
            // Refresh data when dashboard appears
            Task {
                await dashboardService?.loadDashboardData()
            }
        }
    }
    
    // MARK: - Actions
    
    private func startWorkout(_ routine: Routine) {
        liveWorkoutManager?.startWorkout(with: routine)
        showingLiveWorkout = true
    }
    
    private func continueWorkout(_ routine: Routine) {
        liveWorkoutManager?.resumeWorkout()
        showingLiveWorkout = true
    }
    
    private func createQuickWorkout(duration: Int, focus: MuscleGroup?, difficulty: DifficultyLevel) {
        // TODO: Implement AI-generated quick workout creation
        // For now, navigate to routines to select manually
        showingRoutines = true
    }
}

// MARK: - Dashboard Header

private struct DashboardHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greeting)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Ready for your next workout?")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Profile or settings button
                Button(action: {
                    // TODO: Navigate to profile/settings
                }) {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 8)
    }
    
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        case 17..<22:
            return "Good Evening"
        default:
            return "Hello"
        }
    }
}

// MARK: - Loading View

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            
            Text("Loading your dashboard...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Error View

private struct ErrorView: View {
    let error: Error
    let onRetry: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            
            Text("Something went wrong")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(error.localizedDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Try Again") {
                onRetry()
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.blue)
            .cornerRadius(12)
        }
        .padding()
    }
}

#Preview {
    DashboardView()
}
