import SwiftUI
import CoreData

/// Displays workout completion summary with performance statistics
struct WorkoutSummaryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    let workoutSession: WorkoutSession
    @State private var showingShareSheet = false
    @State private var shareText = ""
    @State private var aiSummary: AIWorkoutSummary?
    @State private var isGeneratingAISummary = false
    @State private var userPersonality: AICoachPersonality = .supportive
    
    private let aiCoachService = AICoachService.shared
    private let socialSharingService = SocialSharingService.shared
    
    private var sessionDuration: String {
        let duration = TimeInterval(workoutSession.totalDuration)
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    private var completedExercises: [SessionExercise] {
        (workoutSession.exercises?.allObjects as? [SessionExercise] ?? [])
            .sorted { $0.orderIndex < $1.orderIndex }
    }
    
    private var totalSetsCompleted: Int {
        completedExercises.reduce(0) { total, exercise in
            total + exercise.completedSetsCount
        }
    }
    
    private var totalRepsCompleted: Int {
        completedExercises.reduce(0) { total, exercise in
            total + exercise.totalReps
        }
    }
    
    private var totalWeightLifted: Double {
        completedExercises.reduce(0.0) { total, exercise in
            total + exercise.totalWeightLifted
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Celebration Header
                    celebrationHeader
                    
                    // AI Coach Summary (if available)
                    if let summary = aiSummary {
                        aiCoachSummarySection(summary)
                    } else if isGeneratingAISummary {
                        aiGeneratingSection
                    }
                    
                    // Key Statistics
                    keyStatistics
                    
                    // Exercise Breakdown
                    exerciseBreakdown
                    
                    // Performance Insights
                    performanceInsights
                    
                    // Action Buttons
                    actionButtons
                }
                .padding()
            }
            .navigationTitle("Workout Complete!")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            generateShareText()
            loadUserPersonality()
            generateAISummary()
        }
        .sheet(isPresented: $showingShareSheet) {
            ActivityViewController(activityItems: [shareText])
        }
    }
    
    // MARK: - View Components
    
    private var celebrationHeader: some View {
        VStack(spacing: 16) {
            // Success Animation
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green, .green.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8) {
                Text("Workout Complete!")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(workoutSession.routine?.safeName ?? "Workout")
                    .font(.title2)
                    .foregroundColor(.secondary)
                
                Text("Completed in \(sessionDuration)")
                    .font(.subheadline)
                    .foregroundColor(.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(.green.opacity(0.1))
                    )
            }
        }
    }
    
    private var keyStatistics: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            statisticCard(
                title: "Duration",
                value: sessionDuration,
                icon: "clock.fill",
                color: .blue
            )
            
            statisticCard(
                title: "Exercises",
                value: "\(completedExercises.count)",
                icon: "figure.strengthtraining.traditional",
                color: .purple
            )
            
            statisticCard(
                title: "Sets",
                value: "\(totalSetsCompleted)",
                icon: "number.circle.fill",
                color: .orange
            )
            
            statisticCard(
                title: "Total Reps",
                value: "\(totalRepsCompleted)",
                icon: "repeat.circle.fill",
                color: .red
            )
        }
    }
    
    private func statisticCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var exerciseBreakdown: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Exercise Breakdown")
                    .font(.headline)
                
                Spacer()
            }
            
            LazyVStack(spacing: 12) {
                ForEach(completedExercises, id: \.objectID) { sessionExercise in
                    exerciseBreakdownRow(sessionExercise: sessionExercise)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func exerciseBreakdownRow(sessionExercise: SessionExercise) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(sessionExercise.exercise?.safeName ?? "Unknown Exercise")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(sessionExercise.completedSetsCount) sets")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if !sessionExercise.setPerformanceArray.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(Array(sessionExercise.setPerformanceArray.enumerated()), id: \.offset) { index, set in
                        setPerformanceChip(setNumber: index + 1, setPerformance: set)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.gray.opacity(0.1))
        )
    }
    
    private func setPerformanceChip(setNumber: Int, setPerformance: SetPerformance) -> some View {
        VStack(spacing: 2) {
            Text("Set \(setNumber)")
                .font(.caption2)
                .foregroundColor(.secondary)
            
            if let weight = setPerformance.weight, weight > 0 {
                Text("\(setPerformance.reps) × \(String(format: "%.1f", weight)) lbs")
                    .font(.caption)
                    .fontWeight(.medium)
            } else if let duration = setPerformance.duration, duration > 0 {
                Text("\(formatDuration(duration))")
                    .font(.caption)
                    .fontWeight(.medium)
            } else {
                Text("\(setPerformance.reps) reps")
                    .font(.caption)
                    .fontWeight(.medium)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(.blue.opacity(0.1))
                .stroke(.blue.opacity(0.3), lineWidth: 1)
        )
    }
    
    private var performanceInsights: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Performance Insights")
                    .font(.headline)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                if totalWeightLifted > 0 {
                    insightRow(
                        icon: "scalemass.fill",
                        title: "Total Weight Lifted",
                        value: "\(String(format: "%.0f", totalWeightLifted)) lbs",
                        color: .purple
                    )
                }
                
                insightRow(
                    icon: "flame.fill",
                    title: "Estimated Calories",
                    value: "\(estimatedCaloriesBurned()) cal",
                    color: .orange
                )
                
                insightRow(
                    icon: "heart.fill",
                    title: "Workout Intensity",
                    value: workoutIntensity(),
                    color: .red
                )
                
                if let notes = workoutSession.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "note.text")
                                .foregroundColor(.blue)
                            Text("Your Notes")
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        
                        Text(notes)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(.gray.opacity(0.1))
                            )
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func insightRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 20)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Enhanced Share Workout Button
            ShareButton(action: {
                Task {
                    await shareWorkout()
                }
            }, style: .primary)
            .frame(maxWidth: .infinity)
            
            // Start Another Workout Button
            Button(action: {
                // This would navigate to routine selection
                dismiss()
            }) {
                HStack {
                    Image(systemName: "plus.circle")
                    Text("Start Another Workout")
                }
                .font(.headline)
                .foregroundColor(.blue)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.blue, lineWidth: 2)
                )
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private func estimatedCaloriesBurned() -> Int {
        // Simple estimation based on duration and activity
        let durationMinutes = Double(workoutSession.totalDuration) / 60.0
        let baseCaloriesPerMinute = 8.0 // Average for strength training
        return Int(durationMinutes * baseCaloriesPerMinute)
    }
    
    private func workoutIntensity() -> String {
        let duration = Double(workoutSession.totalDuration) / 60.0
        let exerciseCount = completedExercises.count
        
        if duration < 20 {
            return "Light"
        } else if duration < 40 || exerciseCount < 4 {
            return "Moderate"
        } else {
            return "Intense"
        }
    }
    
    // MARK: - AI Coach Integration
    
    private func aiCoachSummarySection(_ summary: AIWorkoutSummary) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                CoachAvatarView(personality: userPersonality, size: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Coach Analysis")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text("by \(userPersonality.displayName)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            
            AIMotivationalMessageView(
                message: summary.motivationalMessage,
                personality: userPersonality,
                messageType: .workoutCompletion
            )
            
            if !summary.nextWorkoutRecommendations.isEmpty {
                CompactRecommendationsView(
                    recommendations: summary.nextWorkoutRecommendations.enumerated().map { index, rec in
                        ProgressRecommendation(
                            type: .variety,
                            title: "Recommendation \(index + 1)",
                            description: rec,
                            priority: 2,
                            personalityMessage: "Keep up the great work!"
                        )
                    },
                    personality: userPersonality
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private var aiGeneratingSection: some View {
        VStack(spacing: 16) {
            HStack {
                CoachAvatarView(personality: userPersonality, size: 40)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Generating Analysis...")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Text("Your coach is reviewing your workout")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private func loadUserPersonality() {
        userPersonality = aiCoachService.loadUserCoachPersonality(context: viewContext)
    }
    
    private func generateAISummary() {
        // Check if AI summary already exists
        if let existingSummary = workoutSession.aiSummary,
           let decodedSummary = decodeAISummary(from: existingSummary) {
            aiSummary = decodedSummary
            return
        }
        
        // Generate new AI summary
        isGeneratingAISummary = true
        
        Task {
            let summary = await aiCoachService.generateWorkoutSummary(
                for: workoutSession,
                context: viewContext
            )
            
            await MainActor.run {
                aiSummary = summary
                isGeneratingAISummary = false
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
    
    private func generateShareText() {
        let routineName = workoutSession.routine?.safeName ?? "Workout"
        
        shareText = """
        💪 Just completed my \(routineName) workout!
        
        📊 Stats:
        ⏱️ Duration: \(sessionDuration)
        🏋️ Exercises: \(completedExercises.count)
        🔢 Sets: \(totalSetsCompleted)
        🔁 Total Reps: \(totalRepsCompleted)
        """
        
        if totalWeightLifted > 0 {
            shareText += "\n⚖️ Total Weight: \(String(format: "%.0f", totalWeightLifted)) lbs"
        }
        
        shareText += "\n\n#FitnessTracker #WorkoutComplete"
    }
    
    @MainActor
    private func shareWorkout() async {
        let result = await socialSharingService.shareWorkout(
            workoutSession,
            options: ShareOptions(includeImage: true, includeStats: true)
        )
        
        if result.success {
            print("Workout shared successfully!")
        } else if let error = result.error {
            print("Failed to share workout: \(error.localizedDescription)")
        }
    }
}

/// UIKit wrapper for sharing content
struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create a sample workout session for preview
    let session = WorkoutSession(context: context)
    session.totalDuration = 2700 // 45 minutes
    session.notes = "Great workout! Felt strong today and pushed through all the sets."
    
    // Create sample routine
    let routine = Routine(context: context)
    routine.name = "Upper Body Strength"
    session.routine = routine
    
    return WorkoutSummaryView(workoutSession: session)
}
