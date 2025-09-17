import SwiftUI
import CoreData

/// View for adding a new custom exercise with AI classification assistance
struct AddExerciseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    // Form state
    @State private var name = ""
    @State private var instructions = ""
    @State private var selectedExerciseType = ExerciseType.strength
    @State private var selectedDifficulty = DifficultyLevel.beginner
    @State private var selectedPrimaryMuscles: Set<MuscleGroup> = []
    @State private var selectedSecondaryMuscles: Set<MuscleGroup> = []
    @State private var equipment: [String] = []
    @State private var newEquipmentItem = ""
    
    // AI classification state
    @State private var currentClassification: ExerciseClassification?
    @State private var isClassifying = false
    @State private var showingClassification = false
    @State private var hasAppliedClassification = false
    
    // UI state
    @State private var showingMuscleSelector = false
    @State private var isSelectingPrimary = true
    @State private var showingSaveError = false
    @State private var saveErrorMessage = ""
    
    // Services
    private let classificationService = ExerciseClassificationService.shared
    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !selectedPrimaryMuscles.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Basic Information
                Section("Basic Information") {
                    TextField("Exercise Name", text: $name)
                        .textInputAutocapitalization(.words)
                        .onChange(of: name) { _, newValue in
                            // Trigger AI classification when name changes
                            if newValue.count >= 3 && !hasAppliedClassification {
                                Task {
                                    await performAIClassification()
                                }
                            }
                        }
                    
                    // AI Classification Button
                    if !name.isEmpty {
                        HStack {
                            Button(action: {
                                Task {
                                    await performAIClassification()
                                }
                            }) {
                                HStack {
                                    Image(systemName: isClassifying ? "brain.head.profile" : "wand.and.stars")
                                        .symbolEffect(.pulse, isActive: isClassifying)
                                    Text(isClassifying ? "Analyzing..." : "AI Classify")
                                        .fontWeight(.medium)
                                }
                            }
                            .disabled(isClassifying || name.count < 3)
                            
                            if let classification = currentClassification {
                                Spacer()
                                Button("Apply Suggestions") {
                                    applyClassificationSuggestions(classification)
                                }
                                .font(.caption)
                                .foregroundColor(.green)
                            }
                        }
                    }
                    
                    Picker("Exercise Type", selection: $selectedExerciseType) {
                        ForEach(ExerciseType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    
                    Picker("Difficulty Level", selection: $selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                            Text(difficulty.displayName).tag(difficulty)
                        }
                    }
                }
                
                // AI Classification Results
                if let classification = currentClassification {
                    Section("AI Classification") {
                        ExerciseClassificationView(classification: classification)
                    }
                }
                
                // Instructions
                Section("Instructions") {
                    TextField("How to perform this exercise...", text: $instructions, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Muscle Groups
                Section("Muscle Groups") {
                    // Primary muscles
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Primary Muscles")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Button("Select") {
                                isSelectingPrimary = true
                                showingMuscleSelector = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        
                        if selectedPrimaryMuscles.isEmpty {
                            Text("Select at least one primary muscle group")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            MuscleSelectionDisplay(muscles: Array(selectedPrimaryMuscles), isPrimary: true)
                        }
                    }
                    
                    // Secondary muscles
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Secondary Muscles")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Button("Select") {
                                isSelectingPrimary = false
                                showingMuscleSelector = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        
                        if selectedSecondaryMuscles.isEmpty {
                            Text("Optional: Select supporting muscle groups")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            MuscleSelectionDisplay(muscles: Array(selectedSecondaryMuscles), isPrimary: false)
                        }
                    }
                }
                
                // Equipment
                Section("Equipment") {
                    HStack {
                        TextField("Add equipment", text: $newEquipmentItem)
                            .textInputAutocapitalization(.words)
                        
                        Button("Add") {
                            addEquipmentItem()
                        }
                        .disabled(newEquipmentItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    
                    if equipment.isEmpty {
                        Text("No equipment required")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(equipment, id: \.self) { item in
                            HStack {
                                Text(item)
                                Spacer()
                                Button(action: {
                                    equipment.removeAll { $0 == item }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveExercise()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isFormValid)
                }
            }
            .sheet(isPresented: $showingMuscleSelector) {
                MuscleGroupSelectorSheet(
                    selectedMuscles: isSelectingPrimary ? $selectedPrimaryMuscles : $selectedSecondaryMuscles,
                    title: isSelectingPrimary ? "Primary Muscles" : "Secondary Muscles",
                    excludedMuscles: isSelectingPrimary ? selectedSecondaryMuscles : selectedPrimaryMuscles
                )
            }
            .alert("Error", isPresented: $showingSaveError) {
                Button("OK") { }
            } message: {
                Text(saveErrorMessage)
            }
        }
    }
    
    private func addEquipmentItem() {
        let trimmedItem = newEquipmentItem.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedItem.isEmpty && !equipment.contains(trimmedItem) {
            equipment.append(trimmedItem)
            newEquipmentItem = ""
        }
    }
    
    private func saveExercise() {
        guard isFormValid else { return }
        
        let repository = ExerciseRepository(context: viewContext)
        
        do {
            _ = repository.createExercise(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                instructions: instructions.isEmpty ? nil : instructions,
                primaryMuscleGroups: Array(selectedPrimaryMuscles),
                secondaryMuscleGroups: Array(selectedSecondaryMuscles),
                exerciseType: selectedExerciseType,
                difficultyLevel: selectedDifficulty,
                equipmentRequired: equipment
            )
            
            dismiss()
        } catch {
            saveErrorMessage = "Failed to save exercise: \(error.localizedDescription)"
            showingSaveError = true
        }
    }
    
    /// Perform AI classification of the exercise
    @MainActor
    private func performAIClassification() async {
        guard !name.isEmpty else { return }
        
        isClassifying = true
        
        do {
            let classification = await classificationService.classifyExercise(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                description: instructions.isEmpty ? nil : instructions
            )
            
            withAnimation(.easeInOut(duration: 0.3)) {
                currentClassification = classification
                showingClassification = true
            }
            
        } catch {
            print("Classification failed: \(error)")
        }
        
        isClassifying = false
    }
    
    /// Apply AI classification suggestions to the form
    private func applyClassificationSuggestions(_ classification: ExerciseClassification) {
        withAnimation(.easeInOut(duration: 0.5)) {
            // Apply muscle group suggestions
            selectedPrimaryMuscles = Set(classification.primaryMuscleGroups)
            selectedSecondaryMuscles = Set(classification.secondaryMuscleGroups)
            
            // Apply exercise type and difficulty
            selectedExerciseType = classification.exerciseType
            selectedDifficulty = classification.suggestedDifficulty
            
            // Apply equipment suggestions
            equipment = classification.suggestedEquipment
            
            hasAppliedClassification = true
        }
        
        // Provide haptic feedback
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
}

/// Display component for selected muscles
struct MuscleSelectionDisplay: View {
    let muscles: [MuscleGroup]
    let isPrimary: Bool
    
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 6) {
            ForEach(muscles, id: \.self) { muscle in
                Text(muscle.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(isPrimary ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                    .foregroundColor(isPrimary ? .red : .orange)
                    .cornerRadius(6)
            }
        }
    }
}

/// Muscle group selection sheet
struct MuscleGroupSelectorSheet: View {
    @Binding var selectedMuscles: Set<MuscleGroup>
    let title: String
    let excludedMuscles: Set<MuscleGroup>
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(MuscleGroupCategory.allCases, id: \.self) { category in
                    Section(category.displayName) {
                        ForEach(category.muscleGroups, id: \.self) { muscle in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(muscle.displayName)
                                        .font(.body)
                                    
                                    if excludedMuscles.contains(muscle) {
                                        Text("Already selected in other category")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                if selectedMuscles.contains(muscle) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                } else if excludedMuscles.contains(muscle) {
                                    Image(systemName: "minus.circle")
                                        .foregroundColor(.gray)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !excludedMuscles.contains(muscle) {
                                    if selectedMuscles.contains(muscle) {
                                        selectedMuscles.remove(muscle)
                                    } else {
                                        selectedMuscles.insert(muscle)
                                    }
                                }
                            }
                            .disabled(excludedMuscles.contains(muscle))
                        }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

/// Edit exercise view (reuses AddExerciseView logic)
struct EditExerciseView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    // Form state - initialized from existing exercise
    @State private var name: String
    @State private var instructions: String
    @State private var selectedExerciseType: ExerciseType
    @State private var selectedDifficulty: DifficultyLevel
    @State private var selectedPrimaryMuscles: Set<MuscleGroup>
    @State private var selectedSecondaryMuscles: Set<MuscleGroup>
    @State private var equipment: [String]
    @State private var newEquipmentItem = ""
    
    // UI state
    @State private var showingMuscleSelector = false
    @State private var isSelectingPrimary = true
    @State private var showingSaveError = false
    @State private var saveErrorMessage = ""
    
    init(exercise: Exercise) {
        self.exercise = exercise
        
        // Initialize state from exercise
        _name = State(initialValue: exercise.name ?? "")
        _instructions = State(initialValue: exercise.instructions ?? "")
        _selectedExerciseType = State(initialValue: ExerciseType(rawValue: exercise.exerciseType ?? "strength") ?? .strength)
        _selectedDifficulty = State(initialValue: DifficultyLevel(rawValue: exercise.difficultyLevel ?? "beginner") ?? .beginner)
        
        let primaryMuscles = (exercise.primaryMuscleGroups as? [String] ?? []).compactMap { MuscleGroup(rawValue: $0) }
        _selectedPrimaryMuscles = State(initialValue: Set(primaryMuscles))
        
        let secondaryMuscles = (exercise.secondaryMuscleGroups as? [String] ?? []).compactMap { MuscleGroup(rawValue: $0) }
        _selectedSecondaryMuscles = State(initialValue: Set(secondaryMuscles))
        
        _equipment = State(initialValue: exercise.equipmentRequired as? [String] ?? [])
    }
    
    var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !selectedPrimaryMuscles.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Same form content as AddExerciseView
                Section("Basic Information") {
                    TextField("Exercise Name", text: $name)
                        .textInputAutocapitalization(.words)
                    
                    Picker("Exercise Type", selection: $selectedExerciseType) {
                        ForEach(ExerciseType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    
                    Picker("Difficulty Level", selection: $selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                            Text(difficulty.displayName).tag(difficulty)
                        }
                    }
                }
                
                Section("Instructions") {
                    TextField("How to perform this exercise...", text: $instructions, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section("Muscle Groups") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Primary Muscles")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Button("Select") {
                                isSelectingPrimary = true
                                showingMuscleSelector = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        
                        if selectedPrimaryMuscles.isEmpty {
                            Text("Select at least one primary muscle group")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            MuscleSelectionDisplay(muscles: Array(selectedPrimaryMuscles), isPrimary: true)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Secondary Muscles")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Spacer()
                            Button("Select") {
                                isSelectingPrimary = false
                                showingMuscleSelector = true
                            }
                            .font(.caption)
                            .foregroundColor(.blue)
                        }
                        
                        if selectedSecondaryMuscles.isEmpty {
                            Text("Optional: Select supporting muscle groups")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        } else {
                            MuscleSelectionDisplay(muscles: Array(selectedSecondaryMuscles), isPrimary: false)
                        }
                    }
                }
                
                Section("Equipment") {
                    HStack {
                        TextField("Add equipment", text: $newEquipmentItem)
                            .textInputAutocapitalization(.words)
                        
                        Button("Add") {
                            addEquipmentItem()
                        }
                        .disabled(newEquipmentItem.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    
                    if equipment.isEmpty {
                        Text("No equipment required")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(equipment, id: \.self) { item in
                            HStack {
                                Text(item)
                                Spacer()
                                Button(action: {
                                    equipment.removeAll { $0 == item }
                                }) {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Edit Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        updateExercise()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isFormValid)
                }
            }
            .sheet(isPresented: $showingMuscleSelector) {
                MuscleGroupSelectorSheet(
                    selectedMuscles: isSelectingPrimary ? $selectedPrimaryMuscles : $selectedSecondaryMuscles,
                    title: isSelectingPrimary ? "Primary Muscles" : "Secondary Muscles",
                    excludedMuscles: isSelectingPrimary ? selectedSecondaryMuscles : selectedPrimaryMuscles
                )
            }
            .alert("Error", isPresented: $showingSaveError) {
                Button("OK") { }
            } message: {
                Text(saveErrorMessage)
            }
        }
    }
    
    private func addEquipmentItem() {
        let trimmedItem = newEquipmentItem.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedItem.isEmpty && !equipment.contains(trimmedItem) {
            equipment.append(trimmedItem)
            newEquipmentItem = ""
        }
    }
    
    private func updateExercise() {
        guard isFormValid else { return }
        
        let repository = ExerciseRepository(context: viewContext)
        
        repository.updateExercise(
            exercise,
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            instructions: instructions.isEmpty ? nil : instructions,
            primaryMuscleGroups: Array(selectedPrimaryMuscles),
            secondaryMuscleGroups: Array(selectedSecondaryMuscles),
            exerciseType: selectedExerciseType,
            difficultyLevel: selectedDifficulty,
            equipmentRequired: equipment
        )
        
        dismiss()
    }
}

#Preview {
    AddExerciseView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
