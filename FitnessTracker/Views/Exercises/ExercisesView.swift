import SwiftUI
import CoreData

struct ExercisesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var exerciseRepository: ExerciseRepository?
    
    // Search and filter state
    @State private var searchText = ""
    @State private var selectedMuscleGroup: MuscleGroup?
    @State private var selectedExerciseType: ExerciseType?
    @State private var selectedDifficulty: DifficultyLevel?
    @State private var showCustomOnly = false
    @State private var showFilters = false
    
    // Navigation state
    @State private var selectedExercise: Exercise?
    @State private var showAddExercise = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // Filter chips
                if showFilters {
                    FilterChipsView(
                        selectedMuscleGroup: $selectedMuscleGroup,
                        selectedExerciseType: $selectedExerciseType,
                        selectedDifficulty: $selectedDifficulty,
                        showCustomOnly: $showCustomOnly
                    )
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                
                // Exercise list
                if let repository = exerciseRepository {
                    ExerciseListView(
                        repository: repository,
                        searchText: searchText,
                        selectedMuscleGroup: selectedMuscleGroup,
                        selectedExerciseType: selectedExerciseType,
                        selectedDifficulty: selectedDifficulty,
                        showCustomOnly: showCustomOnly,
                        onExerciseSelected: { exercise in
                            selectedExercise = exercise
                        }
                    )
                } else {
                    VStack {
                        ProgressView()
                        Text("Loading exercises...")
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Exercises")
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
                        showAddExercise = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .onAppear {
                if exerciseRepository == nil {
                    exerciseRepository = ExerciseRepository(context: viewContext)
                }
            }
            .sheet(item: $selectedExercise) { exercise in
                ExerciseDetailView(exercise: exercise)
            }
            .sheet(isPresented: $showAddExercise) {
                AddExerciseView()
            }
        }
    }
}

/// Search bar component
struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search exercises...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

/// Filter chips view
struct FilterChipsView: View {
    @Binding var selectedMuscleGroup: MuscleGroup?
    @Binding var selectedExerciseType: ExerciseType?
    @Binding var selectedDifficulty: DifficultyLevel?
    @Binding var showCustomOnly: Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Muscle group filter
                FilterChip(
                    title: selectedMuscleGroup?.displayName ?? "All Muscles",
                    isSelected: selectedMuscleGroup != nil,
                    action: {
                        selectedMuscleGroup = selectedMuscleGroup == nil ? .chest : nil
                    }
                )
                
                // Exercise type filter
                FilterChip(
                    title: selectedExerciseType?.displayName ?? "All Types",
                    isSelected: selectedExerciseType != nil,
                    action: {
                        selectedExerciseType = selectedExerciseType == nil ? .strength : nil
                    }
                )
                
                // Difficulty filter
                FilterChip(
                    title: selectedDifficulty?.displayName ?? "All Levels",
                    isSelected: selectedDifficulty != nil,
                    action: {
                        selectedDifficulty = selectedDifficulty == nil ? .beginner : nil
                    }
                )
                
                // Custom exercises filter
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

/// Individual filter chip
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(16)
        }
    }
}

/// Exercise list view with filtering
struct ExerciseListView: View {
    @Bindable var repository: ExerciseRepository
    let searchText: String
    let selectedMuscleGroup: MuscleGroup?
    let selectedExerciseType: ExerciseType?
    let selectedDifficulty: DifficultyLevel?
    let showCustomOnly: Bool
    let onExerciseSelected: (Exercise) -> Void
    
    private var filteredExercises: [Exercise] {
        var exercises = repository.exercises
        
        // Apply search filter
        if !searchText.isEmpty {
            exercises = repository.searchExercises(query: searchText)
        }
        
        // Apply other filters
        exercises = repository.filterExercises(
            muscleGroup: selectedMuscleGroup,
            exerciseType: selectedExerciseType,
            difficultyLevel: selectedDifficulty,
            customOnly: showCustomOnly
        ).filter { exercise in
            if !searchText.isEmpty {
                return repository.searchExercises(query: searchText).contains(exercise)
            }
            return true
        }
        
        return exercises
    }
    
    var body: some View {
        if filteredExercises.isEmpty {
            VStack(spacing: 16) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                
                Text("No exercises found")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Text("Try adjusting your search or filters")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(filteredExercises, id: \.objectID) { exercise in
                        ExerciseCard(
                            exercise: exercise,
                            showDetails: true,
                            onTap: {
                                onExerciseSelected(exercise)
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

#Preview {
    ExercisesView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
