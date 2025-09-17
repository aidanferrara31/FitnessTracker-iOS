import SwiftUI
import CoreData

struct RoutinesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var routineRepository: RoutineRepository?
    
    // Search and filter state
    @State private var searchText = ""
    @State private var selectedDifficulty: DifficultyLevel?
    @State private var showCustomOnly = false
    @State private var showFilters = false
    
    // Navigation state
    @State private var selectedRoutine: Routine?
    @State private var showCreateRoutine = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar (reusing existing component)
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // Filter chips
                if showFilters {
                    RoutineFilterBar(
                        selectedDifficulty: $selectedDifficulty,
                        showCustomOnly: $showCustomOnly
                    )
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                
                // Routine list
                if let repository = routineRepository {
                    RoutineListContainer(
                        repository: repository,
                        searchText: searchText,
                        selectedDifficulty: selectedDifficulty,
                        showCustomOnly: showCustomOnly,
                        onRoutineSelected: { routine in
                            selectedRoutine = routine
                        }
                    )
                } else {
                    VStack {
                        ProgressView()
                        Text("Loading routines...")
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Routines")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showFilters.toggle()
                        }
                    }) {
                        Image(systemName: showFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .foregroundColor(.blue)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateRoutine = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .onAppear {
                if routineRepository == nil {
                    routineRepository = RoutineRepository(context: viewContext)
                }
            }
            .sheet(item: $selectedRoutine) { routine in
                RoutineDetailSheet(routine: routine)
            }
            .sheet(isPresented: $showCreateRoutine) {
                SimpleRoutineBuilder()
            }
        }
    }
}

/// Routine filter bar (using existing FilterChip component)
struct RoutineFilterBar: View {
    @Binding var selectedDifficulty: DifficultyLevel?
    @Binding var showCustomOnly: Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Difficulty filter (reusing existing FilterChip)
                FilterChip(
                    title: selectedDifficulty?.displayName ?? "All Levels",
                    isSelected: selectedDifficulty != nil,
                    action: {
                        selectedDifficulty = selectedDifficulty == nil ? .beginner : nil
                    }
                )
                
                // Custom routines filter
                FilterChip(
                    title: "Custom",
                    isSelected: showCustomOnly,
                    action: {
                        showCustomOnly.toggle()
                    }
                )
                
                Spacer()
            }
            .padding(.horizontal)
        }
    }
}

/// Routine list container
struct RoutineListContainer: View {
    @Bindable var repository: RoutineRepository
    let searchText: String
    let selectedDifficulty: DifficultyLevel?
    let showCustomOnly: Bool
    let onRoutineSelected: (Routine) -> Void
    
    private var filteredRoutines: [Routine] {
        var routines = repository.routines
        
        // Apply search filter
        if !searchText.isEmpty {
            routines = repository.searchRoutines(query: searchText)
        }
        
        // Apply other filters
        routines = repository.filterRoutines(
            difficulty: selectedDifficulty,
            customOnly: showCustomOnly
        ).filter { routine in
            if !searchText.isEmpty {
                return repository.searchRoutines(query: searchText).contains(routine)
            }
            return true
        }
        
        return routines
    }
    
    var body: some View {
        if filteredRoutines.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                
                Text("No routines found")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("Create your first routine to get started")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filteredRoutines, id: \.objectID) { routine in
                        RoutineListCard(
                            routine: routine,
                            onTap: {
                                onRoutineSelected(routine)
                            }
                        )
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
        }
    }
}

/// Individual routine card for list display
struct RoutineListCard: View {
    let routine: Routine
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(routine.safeName)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Text(routine.safePrimaryFocus)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        // Reusing existing DifficultyBadge
                        DifficultyBadge(difficulty: routine.difficulty)
                        
                        if routine.isCustom {
                            Text("Custom")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // Stats
                HStack(spacing: 16) {
                    RoutineStatDisplay(
                        icon: "figure.strengthtraining.traditional",
                        value: "\(routine.exerciseCount)",
                        label: "Exercises"
                    )
                    
                    RoutineStatDisplay(
                        icon: "clock",
                        value: "\(routine.estimatedDuration)",
                        label: "Minutes"
                    )
                    
                    RoutineStatDisplay(
                        icon: "flame",
                        value: "\(routine.estimatedCalories)",
                        label: "Cal"
                    )
                    
                    Spacer()
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

/// Stat display component for routines
struct RoutineStatDisplay: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

/// Routine detail sheet with workout start capability
struct RoutineDetailSheet: View {
    let routine: Routine
    @Environment(\.dismiss) private var dismiss
    @State private var showingLiveWorkout = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Routine Header
                    routineHeaderView
                    
                    // Exercise List
                    exerciseListView
                    
                    // Start Workout Button
                    startWorkoutButton
                }
                .padding()
            }
            .navigationTitle(routine.safeName)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showingLiveWorkout) {
            LiveWorkoutView(routine: routine)
        }
    }
    
    private var routineHeaderView: some View {
        VStack(spacing: 16) {
            // Routine Stats
            HStack(spacing: 30) {
                VStack(spacing: 4) {
                    Text("Duration")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(routine.estimatedDuration) min")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                VStack(spacing: 4) {
                    Text("Exercises")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(routine.exerciseCount)")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                VStack(spacing: 4) {
                    Text("Difficulty")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(routine.difficulty.displayName)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(routine.difficulty.color)
                }
            }
            
            if let focus = routine.primaryFocus, !focus.isEmpty {
                Text("Focus: \(focus)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(.blue.opacity(0.1))
                    )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var exerciseListView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Exercises")
                    .font(.headline)
                
                Spacer()
            }
            
            LazyVStack(spacing: 8) {
                ForEach(routine.orderedExercises, id: \.objectID) { routineExercise in
                    exerciseRow(routineExercise: routineExercise)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func exerciseRow(routineExercise: RoutineExercise) -> some View {
        HStack(spacing: 12) {
            // Exercise Icon
            ZStack {
                Circle()
                    .fill(.blue.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 18))
                    .foregroundColor(.blue)
            }
            
            // Exercise Details
            VStack(alignment: .leading, spacing: 2) {
                Text(routineExercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                HStack(spacing: 8) {
                    Text("\(routineExercise.sets) sets")
                    Text("•")
                    Text("\(routineExercise.reps) reps")
                    
                    if routineExercise.weight > 0 {
                        Text("•")
                        Text("\(routineExercise.weight, specifier: "%.1f") lbs")
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Rest Time
            Text("\(routineExercise.restTime)s rest")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(.gray.opacity(0.1))
                )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }
    
    private var startWorkoutButton: some View {
        Button(action: {
            showingLiveWorkout = true
        }) {
            HStack(spacing: 12) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Start Workout")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("Begin live tracking session")
                        .font(.subheadline)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding()
            .background(
                LinearGradient(
                    colors: [.green, .green.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
    }
}


#Preview {
    RoutinesView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
