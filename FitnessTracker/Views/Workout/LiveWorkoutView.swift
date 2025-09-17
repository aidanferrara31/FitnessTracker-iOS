import SwiftUI
import CoreData

/// Main live workout interface with timer, exercise tracking, and performance logging
struct LiveWorkoutView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let routine: Routine
    @State private var sessionManager: LiveWorkoutSessionManager?
    @State private var showingSetLog = false
    @State private var showingPauseAlert = false
    @State private var showingCompleteAlert = false
    @State private var showingAbandonAlert = false
    @State private var workoutNotes = ""
    
    // AI Coach Integration
    @State private var showingMotivationalMessage = false
    @State private var currentMotivationalMessage = ""
    @State private var messageType: MotivationalMessageType = .exerciseEncouragement
    @State private var userPersonality: AICoachPersonality = .supportive
    
    private let aiCoachService = AICoachService.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [.blue.opacity(0.1), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                if let manager = sessionManager {
                    workoutContent(manager: manager)
                } else {
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                        Text("Initializing workout...")
                            .foregroundColor(.secondary)
                    }
                }
                
                // AI Coach Motivational Messages
                VStack {
                    FloatingMessageBanner(
                        message: currentMotivationalMessage,
                        personality: userPersonality,
                        messageType: messageType,
                        isShowing: $showingMotivationalMessage
                    )
                    
                    Spacer()
                }
            }
            .navigationTitle(routine.safeName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Exit") {
                        handleExitWorkout()
                    }
                    .foregroundColor(.red)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    if let manager = sessionManager {
                        workoutControlButton(manager: manager)
                    }
                }
            }
        }
        .onAppear {
            setupSessionManager()
            loadUserPersonality()
        }
        .alert("Pause Workout", isPresented: $showingPauseAlert) {
            Button("Resume", role: .cancel) {
                sessionManager?.resumeWorkout()
            }
            Button("Abandon", role: .destructive) {
                sessionManager?.abandonWorkout()
                dismiss()
            }
        } message: {
            Text("Would you like to resume or abandon this workout?")
        }
        .alert("Complete Workout", isPresented: $showingCompleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Complete") {
                sessionManager?.completeWorkout(notes: workoutNotes.isEmpty ? nil : workoutNotes)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to complete this workout?")
        }
        .alert("Abandon Workout", isPresented: $showingAbandonAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Abandon", role: .destructive) {
                sessionManager?.abandonWorkout()
                dismiss()
            }
        } message: {
            Text("This will lose all progress from this workout session.")
        }
        .sheet(isPresented: $showingSetLog) {
            if let manager = sessionManager,
               let currentExercise = manager.currentExercise,
               let currentSet = currentExercise.currentSet {
                
                SetPerformanceLogView(
                    exercise: currentExercise.exercise,
                    setNumber: currentSet.setNumber,
                    suggestedReps: Int(currentExercise.routineExercise.reps),
                    suggestedWeight: currentExercise.routineExercise.weight,
                    suggestedDuration: Int(currentExercise.routineExercise.duration),
                    onComplete: { reps, weight, duration, notes in
                        manager.completeCurrentSet(
                            reps: reps,
                            weight: weight,
                            duration: duration,
                            notes: notes
                        )
                        showingSetLog = false
                    },
                    onCancel: {
                        showingSetLog = false
                    }
                )
            }
        }
    }
    
    // MARK: - Main Content
    
    @ViewBuilder
    private func workoutContent(manager: LiveWorkoutSessionManager) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                // Workout Header
                workoutHeaderView(manager: manager)
                
                // Rest Timer (if active)
                if manager.isRestTimerActive {
                    restTimerSection(manager: manager)
                }
                
                // Current Exercise
                if let currentExercise = manager.currentExercise {
                    currentExerciseView(exercise: currentExercise, manager: manager)
                }
                
                // Exercise Progress
                exerciseProgressView(manager: manager)
                
                // Workout Controls
                workoutControlsView(manager: manager)
                
                // Notes Section
                notesSection()
            }
            .padding()
        }
    }
    
    // MARK: - View Components
    
    private func workoutHeaderView(manager: LiveWorkoutSessionManager) -> some View {
        VStack(spacing: 12) {
            // Status Badge
            HStack {
                Image(systemName: manager.currentState.systemImageName)
                    .foregroundColor(statusColor(for: manager.currentState))
                Text(manager.currentState.displayName)
                    .fontWeight(.semibold)
            }
            .font(.headline)
            .foregroundColor(statusColor(for: manager.currentState))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(statusColor(for: manager.currentState).opacity(0.1))
            )
            
            // Duration and Progress
            HStack(spacing: 30) {
                VStack(spacing: 4) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatDuration(manager.sessionDuration))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                VStack(spacing: 4) {
                    Text("Progress")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(manager.completedExercisesCount)/\(manager.totalExercisesCount)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.gray.opacity(0.2))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(.blue)
                        .frame(width: geometry.size.width * manager.overallProgress, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: manager.overallProgress)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func restTimerSection(manager: LiveWorkoutSessionManager) -> some View {
        RestTimerView(
            totalTime: 90, // You might want to calculate this from the actual rest time
            remainingTime: manager.restTimeRemaining,
            isActive: manager.isRestTimerActive,
            onSkip: {
                manager.skipRestTimer()
            }
        )
    }
    
    private func currentExerciseView(exercise: LiveWorkoutExercise, manager: LiveWorkoutSessionManager) -> some View {
        VStack(spacing: 16) {
            // Exercise Header
            VStack(spacing: 8) {
                Text(exercise.exercise.safeName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                HStack {
                    if let primaryMuscles = exercise.exercise.primaryMuscleGroups {
                        Text(primaryMuscles.joined(separator: ", "))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            // Set Progress
            HStack {
                Text("Set \(exercise.currentSetIndex + 1) of \(exercise.totalSetsCount)")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Spacer()
                
                // Set progress indicator
                HStack(spacing: 4) {
                    ForEach(0..<exercise.totalSetsCount, id: \.self) { index in
                        Circle()
                            .fill(index < exercise.completedSetsCount ? .green : 
                                  index == exercise.currentSetIndex ? .blue : .gray.opacity(0.3))
                            .frame(width: 12, height: 12)
                    }
                }
            }
            
            // Exercise Configuration
            exerciseConfigurationView(exercise: exercise)
            
            // Current Set Action Button
            if !exercise.isCompleted {
                Button(action: {
                    showingSetLog = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Log Set \(exercise.currentSetIndex + 1)")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
                .disabled(manager.isRestTimerActive)
            } else {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Exercise Completed")
                        .fontWeight(.semibold)
                }
                .font(.headline)
                .foregroundColor(.green)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.green.opacity(0.1))
                        .stroke(.green.opacity(0.3), lineWidth: 1)
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func exerciseConfigurationView(exercise: LiveWorkoutExercise) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Target Configuration")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            HStack(spacing: 20) {
                configItem(
                    title: "Sets",
                    value: "\(exercise.routineExercise.sets)",
                    icon: "number.circle"
                )
                
                configItem(
                    title: "Reps",
                    value: "\(exercise.routineExercise.reps)",
                    icon: "repeat.circle"
                )
                
                if exercise.routineExercise.weight > 0 {
                    configItem(
                        title: "Weight",
                        value: "\(String(format: "%.1f", exercise.routineExercise.weight)) lbs",
                        icon: "scalemass"
                    )
                }
                
                if exercise.routineExercise.duration > 0 {
                    configItem(
                        title: "Duration",
                        value: formatDuration(TimeInterval(exercise.routineExercise.duration)),
                        icon: "clock"
                    )
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.gray.opacity(0.1))
        )
    }
    
    private func configItem(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.blue)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    private func exerciseProgressView(manager: LiveWorkoutSessionManager) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Exercise List")
                    .font(.headline)
                
                Spacer()
                
                Text("\(manager.currentExerciseIndex + 1) of \(manager.exercises.count)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            LazyVStack(spacing: 8) {
                ForEach(Array(manager.exercises.enumerated()), id: \.offset) { index, exercise in
                    exerciseProgressRow(
                        exercise: exercise,
                        index: index,
                        isCurrent: index == manager.currentExerciseIndex
                    )
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func exerciseProgressRow(exercise: LiveWorkoutExercise, index: Int, isCurrent: Bool) -> some View {
        HStack(spacing: 12) {
            // Status Icon
            ZStack {
                Circle()
                    .fill(exercise.isCompleted ? .green : 
                          isCurrent ? .blue : .gray.opacity(0.3))
                    .frame(width: 24, height: 24)
                
                if exercise.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                } else if isCurrent {
                    Image(systemName: "play.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(index + 1)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                }
            }
            
            // Exercise Info
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.exercise.safeName)
                    .font(.subheadline)
                    .fontWeight(isCurrent ? .semibold : .regular)
                
                Text("\(exercise.completedSetsCount)/\(exercise.totalSetsCount) sets")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Progress Indicator
            if !exercise.isCompleted {
                ZStack {
                    Circle()
                        .stroke(.gray.opacity(0.3), lineWidth: 3)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: exercise.progress)
                        .stroke(isCurrent ? .blue : .gray, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 0.3), value: exercise.progress)
                    
                    Text("\(Int(exercise.progress * 100))%")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(isCurrent ? .blue : .gray)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isCurrent ? .blue.opacity(0.1) : .clear)
        )
    }
    
    private func workoutControlsView(manager: LiveWorkoutSessionManager) -> some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                // Previous Exercise
                Button(action: {
                    manager.moveToPreviousExercise()
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Previous")
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.blue, lineWidth: 1)
                    )
                }
                .disabled(manager.currentExerciseIndex == 0)
                
                // Next Exercise
                Button(action: {
                    manager.moveToNextExercise()
                }) {
                    HStack {
                        Text("Next")
                        Image(systemName: "chevron.right")
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.blue, lineWidth: 1)
                    )
                }
                .disabled(manager.currentExerciseIndex >= manager.exercises.count - 1)
            }
        }
    }
    
    private func notesSection() -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Workout Notes")
                    .font(.headline)
                
                Spacer()
            }
            
            TextField("How was your workout? Any observations...", text: $workoutNotes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(3...6)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    @ViewBuilder
    private func workoutControlButton(manager: LiveWorkoutSessionManager) -> some View {
        switch manager.currentState {
        case .notStarted:
            Button("Start") {
                manager.startWorkout(with: routine)
            }
            .fontWeight(.semibold)
            .foregroundColor(.green)
            
        case .active, .resting:
            Button("Pause") {
                manager.pauseWorkout()
                showingPauseAlert = true
            }
            .fontWeight(.semibold)
            .foregroundColor(.orange)
            
        case .paused:
            Button("Resume") {
                manager.resumeWorkout()
            }
            .fontWeight(.semibold)
            .foregroundColor(.blue)
            
        case .completed:
            Button("Done") {
                dismiss()
            }
            .fontWeight(.semibold)
            .foregroundColor(.green)
        }
    }
    
    // MARK: - Helper Methods
    
    private func setupSessionManager() {
        sessionManager = LiveWorkoutSessionManager(context: viewContext)
        
        // Start workout and show motivational message
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            sessionManager?.startWorkout(with: routine)
            showWorkoutStartMessage()
        }
    }
    
    private func loadUserPersonality() {
        userPersonality = aiCoachService.loadUserCoachPersonality(context: viewContext)
    }
    
    private func showWorkoutStartMessage() {
        let context = MotivationalContext(
            exerciseCount: routine.orderedExercises.count,
            completionRate: 0,
            workoutDuration: 0,
            difficultyLevel: routine.difficulty,
            userExperienceLevel: fetchUserExperienceLevel()
        )
        
        currentMotivationalMessage = aiCoachService.generateMotivationalMessage(
            for: context,
            type: .workoutStart
        )
        messageType = .workoutStart
        
        withAnimation {
            showingMotivationalMessage = true
        }
        
        // Hide message after 5 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            withAnimation {
                showingMotivationalMessage = false
            }
        }
    }
    
    private func showEncouragementMessage() {
        guard let manager = sessionManager,
              let currentExercise = manager.currentExercise else { return }
        
        let context = MotivationalContext(
            exerciseCount: routine.orderedExercises.count,
            completionRate: manager.overallProgress,
            workoutDuration: manager.sessionDuration,
            difficultyLevel: routine.difficulty,
            userExperienceLevel: fetchUserExperienceLevel(),
            currentExercise: currentExercise.exercise.safeName,
            setNumber: currentExercise.currentSetIndex + 1,
            muscleGroupsTargeted: currentExercise.exercise.primaryMuscles
        )
        
        currentMotivationalMessage = aiCoachService.generateMotivationalMessage(
            for: context,
            type: .exerciseEncouragement
        )
        messageType = .exerciseEncouragement
        
        withAnimation {
            showingMotivationalMessage = true
        }
        
        // Hide message after 4 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation {
                showingMotivationalMessage = false
            }
        }
    }
    
    private func showRestPeriodMessage() {
        guard let manager = sessionManager else { return }
        
        let context = MotivationalContext(
            exerciseCount: routine.orderedExercises.count,
            completionRate: manager.overallProgress,
            workoutDuration: manager.sessionDuration,
            difficultyLevel: routine.difficulty,
            userExperienceLevel: fetchUserExperienceLevel()
        )
        
        currentMotivationalMessage = aiCoachService.generateMotivationalMessage(
            for: context,
            type: .restPeriod
        )
        messageType = .restPeriod
        
        withAnimation {
            showingMotivationalMessage = true
        }
        
        // Hide message after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation {
                showingMotivationalMessage = false
            }
        }
    }
    
    @MainActor
    private func fetchUserExperienceLevel() -> String {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.fetchLimit = 1
        
        do {
            let users = try viewContext.fetch(request)
            return users.first?.experienceLevel ?? DifficultyLevel.beginner.rawValue
        } catch {
            return DifficultyLevel.beginner.rawValue
        }
    }
    
    private func handleExitWorkout() {
        guard let manager = sessionManager else {
            dismiss()
            return
        }
        
        if manager.isSessionActive {
            showingAbandonAlert = true
        } else {
            dismiss()
        }
    }
    
    private func statusColor(for state: WorkoutSessionState) -> Color {
        switch state {
        case .notStarted:
            return .gray
        case .active:
            return .green
        case .resting:
            return .orange
        case .paused:
            return .yellow
        case .completed:
            return .blue
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create a sample routine for preview
    let routine = Routine(context: context)
    routine.name = "Upper Body Strength"
    routine.primaryFocus = "Upper Body"
    routine.estimatedDuration = 45
    
    return LiveWorkoutView(routine: routine)
        .environment(\.managedObjectContext, context)
}
