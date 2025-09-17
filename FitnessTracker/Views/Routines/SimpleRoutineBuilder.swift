import SwiftUI
import CoreData

/// Enhanced routine builder view with AI-powered smart suggestions
struct SimpleRoutineBuilder: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var routineRepository: RoutineRepository?
    @State private var exerciseRepository: ExerciseRepository?
    
    // Basic routine info
    @State private var routineName = ""
    @State private var primaryFocus = ""
    @State private var estimatedDuration: Double = 60
    @State private var selectedDifficulty: DifficultyLevel = .beginner
    
    // Exercise selection
    @State private var selectedExercises: [Exercise] = []
    @State private var showExercisePicker = false
    
    // AI suggestions
    @State private var smartSuggestions: [ExerciseSuggestion] = []
    @State private var isGeneratingSuggestions = false
    @State private var showingSuggestions = false
    @State private var targetMuscleGroups: Set<MuscleGroup> = []
    @State private var availableEquipment: [String] = []
    
    // UI state
    @State private var isSaving = false
    @State private var showSaveAlert = false
    
    // Services
    private let suggestionEngine = SmartSuggestionEngine.shared
    
    var canSave: Bool {
        !routineName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !selectedExercises.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Routine Name", text: $routineName)
                    TextField("Primary Focus (Optional)", text: $primaryFocus)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Estimated Duration: \(Int(estimatedDuration)) minutes")
                        Slider(value: $estimatedDuration, in: 15...180, step: 15)
                    }
                    
                    Picker("Difficulty Level", selection: $selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases, id: \.self) { level in
                            Text(level.displayName).tag(level)
                        }
                    }
                }
                
                Section("Target Muscle Groups") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                        ForEach(MuscleGroup.allCases.prefix(12), id: \.self) { muscle in
                            MuscleGroupSelector(
                                muscle: muscle,
                                isSelected: targetMuscleGroups.contains(muscle),
                                onTap: {
                                    if targetMuscleGroups.contains(muscle) {
                                        targetMuscleGroups.remove(muscle)
                                    } else {
                                        targetMuscleGroups.insert(muscle)
                                    }
                                    generateSmartSuggestions()
                                }
                            )
                        }
                    }
                }
                
                Section("Available Equipment") {
                    EquipmentSelector(selectedEquipment: $availableEquipment) {
                        generateSmartSuggestions()
                    }
                }
                
                Section("Exercises (\(selectedExercises.count))") {
                    if selectedExercises.isEmpty {
                        VStack(spacing: 12) {
                            Button("Add Exercises Manually") {
                                showExercisePicker = true
                            }
                            .foregroundColor(.blue)
                            
                            if !targetMuscleGroups.isEmpty {
                                Button(action: generateSmartSuggestions) {
                                    HStack {
                                        Image(systemName: isGeneratingSuggestions ? "brain.head.profile" : "wand.and.stars")
                                            .symbolEffect(.pulse, isActive: isGeneratingSuggestions)
                                        Text(isGeneratingSuggestions ? "Generating..." : "Get AI Suggestions")
                                            .fontWeight(.medium)
                                    }
                                }
                                .disabled(isGeneratingSuggestions)
                            }
                        }
                    } else {
                        ForEach(selectedExercises.indices, id: \.self) { index in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(selectedExercises[index].displayName)
                                        .font(.headline)
                                    
                                    if let type = selectedExercises[index].exerciseType {
                                        Text(type.capitalized)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                Button("Remove") {
                                    selectedExercises.remove(at: index)
                                    generateSmartSuggestions() // Refresh suggestions when exercises change
                                }
                                .foregroundColor(.red)
                                .font(.caption)
                            }
                        }
                        .onDelete(perform: deleteExercises)
                        .onMove(perform: moveExercises)
                        
                        HStack {
                            Button("Add More Exercises") {
                                showExercisePicker = true
                            }
                            .foregroundColor(.blue)
                            
                            Spacer()
                            
                            Button(action: generateSmartSuggestions) {
                                HStack {
                                    Image(systemName: "brain.head.profile")
                                    Text("Improve Routine")
                                        .font(.caption)
                                }
                            }
                            .disabled(isGeneratingSuggestions)
                            .foregroundColor(.green)
                        }
                    }
                }
                
                // Smart Suggestions Section
                if !smartSuggestions.isEmpty {
                    Section("Smart Suggestions") {
                        SmartSuggestionsView(
                            suggestions: smartSuggestions,
                            onSuggestionSelected: { suggestion in
                                addSuggestedExercise(suggestion)
                            },
                            onSuggestionDismissed: { suggestion in
                                smartSuggestions.removeAll { $0.id == suggestion.id }
                            }
                        )
                    }
                }
            }
            .navigationTitle("Create Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveRoutine()
                    }
                    .disabled(!canSave || isSaving)
                }
            }
            .onAppear {
                if routineRepository == nil {
                    routineRepository = RoutineRepository(context: viewContext)
                }
                if exerciseRepository == nil {
                    exerciseRepository = ExerciseRepository(context: viewContext)
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                SimpleExercisePicker(
                    exerciseRepository: exerciseRepository,
                    selectedExercises: $selectedExercises
                )
            }
            .alert("Routine Saved", isPresented: $showSaveAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your routine '\(routineName)' has been created successfully!")
            }
        }
    }
    
    // MARK: - Actions
    
    private func deleteExercises(offsets: IndexSet) {
        selectedExercises.remove(atOffsets: offsets)
    }
    
    private func moveExercises(from source: IndexSet, to destination: Int) {
        selectedExercises.move(fromOffsets: source, toOffset: destination)
    }
    
    private func saveRoutine() {
        guard let repository = routineRepository else { return }
        
        isSaving = true
        
        let routine = repository.createRoutine(
            name: routineName,
            primaryFocus: primaryFocus.isEmpty ? nil : primaryFocus,
            estimatedDuration: Int32(estimatedDuration),
            difficultyLevel: selectedDifficulty
        )
        
        // Add exercises to routine with default values
        for (index, exercise) in selectedExercises.enumerated() {
            repository.addExerciseToRoutine(
                routine: routine,
                exercise: exercise,
                sets: 3,  // Default values
                reps: 10,
                weight: 0,
                duration: 0,
                restTime: 60,
                orderIndex: Int32(index)
            )
        }
        
        isSaving = false
        showSaveAlert = true
    }
    
    /// Generate smart exercise suggestions based on current routine context
    private func generateSmartSuggestions() {
        guard !targetMuscleGroups.isEmpty || !selectedExercises.isEmpty else { return }
        
        isGeneratingSuggestions = true
        
        Task { @MainActor in
            guard let repository = exerciseRepository else { return }
            
            let suggestions = await suggestionEngine.generateRoutineSuggestions(
                exerciseRepository: repository,
                currentExercises: selectedExercises,
                targetMuscleGroups: Array(targetMuscleGroups),
                userGoals: [], // Could be expanded to include user goals
                availableEquipment: availableEquipment,
                workoutDuration: Int(estimatedDuration),
                userExperienceLevel: selectedDifficulty.rawValue
            )
            
            withAnimation(.easeInOut(duration: 0.3)) {
                smartSuggestions = suggestions
                showingSuggestions = !suggestions.isEmpty
            }
            
            isGeneratingSuggestions = false
        }
    }
    
    /// Add a suggested exercise to the routine
    private func addSuggestedExercise(_ suggestion: ExerciseSuggestion) {
        guard let repository = exerciseRepository else { return }
        
        // Find the exercise in the repository by name
        if let exercise = repository.exercises.first(where: { $0.displayName == suggestion.exerciseName }) {
            // Check if it's a replacement suggestion
            if suggestion.isReplacement, 
               let replacedExerciseName = suggestion.replacesExercise,
               let replacedIndex = selectedExercises.firstIndex(where: { $0.displayName == replacedExerciseName }) {
                // Replace the existing exercise
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedExercises[replacedIndex] = exercise
                }
            } else {
                // Add as new exercise
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedExercises.append(exercise)
                }
            }
            
            // Remove this suggestion from the list
            smartSuggestions.removeAll { $0.id == suggestion.id }
            
            // Regenerate suggestions based on updated routine
            generateSmartSuggestions()
            
            // Provide haptic feedback
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
        } else {
            // Exercise not found in repository - could create it or show error
            print("Exercise '\(suggestion.exerciseName)' not found in repository")
        }
    }
}

/// Simple exercise picker for routine builder
struct SimpleExercisePicker: View {
    let exerciseRepository: ExerciseRepository?
    @Binding var selectedExercises: [Exercise]
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    
    private var availableExercises: [Exercise] {
        guard let repository = exerciseRepository else { return [] }
        
        if searchText.isEmpty {
            return repository.exercises
        } else {
            return repository.searchExercises(query: searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                // Search bar (reusing existing component)
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                List {
                    ForEach(availableExercises, id: \.objectID) { exercise in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(exercise.displayName)
                                    .font(.headline)
                                
                                if let type = exercise.exerciseType {
                                    Text(type.capitalized)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                // Show muscle groups
                                if let muscles = exercise.primaryMuscleGroups as? [String], !muscles.isEmpty {
                                    Text(muscles.joined(separator: ", "))
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
                            
                            Spacer()
                            
                            let isSelected = selectedExercises.contains { $0.objectID == exercise.objectID }
                            
                            Button(isSelected ? "Remove" : "Add") {
                                if isSelected {
                                    selectedExercises.removeAll { $0.objectID == exercise.objectID }
                                } else {
                                    selectedExercises.append(exercise)
                                }
                            }
                            .foregroundColor(isSelected ? .red : .blue)
                            .font(.caption)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Select Exercises")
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

#Preview {
    SimpleRoutineBuilder()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
