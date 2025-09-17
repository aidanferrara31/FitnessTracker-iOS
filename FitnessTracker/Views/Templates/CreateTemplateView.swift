import SwiftUI
import CoreData

struct CreateTemplateView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var templateName = ""
    @State private var templateDescription = ""
    @State private var selectedCategory: WorkoutTemplateCategory = .general
    @State private var selectedDifficulty: DifficultyLevel = .beginner
    @State private var estimatedDuration: Double = 30
    @State private var selectedMuscleGroups: Set<MuscleGroup> = []
    @State private var selectedEquipment: Set<String> = []
    @State private var isPublic = true
    @State private var selectedExercises: [ExerciseSelection] = []
    @State private var showingExercisePicker = false
    @State private var isCreating = false
    @State private var currentStep: CreateTemplateStep = .basicInfo
    
    @State private var exerciseRepository: ExerciseRepository?
    @State private var templateRepository: WorkoutTemplateRepository?
    
    private let equipmentOptions = [
        "Dumbbells", "Barbell", "Kettlebells", "Resistance Bands",
        "Pull-up Bar", "Bench", "Cable Machine", "Bodyweight",
        "Medicine Ball", "Yoga Mat", "Foam Roller"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Progress Indicator
                        progressIndicator
                        
                        // Step Content
                        stepContent
                        
                        Spacer(minLength: 100)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Create Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    navigationButton
                }
            }
            .onAppear {
                setupRepositories()
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView(selectedExercises: $selectedExercises)
                    .environment(\.managedObjectContext, viewContext)
            }
        }
    }
    
    private var progressIndicator: some View {
        HStack {
            ForEach(CreateTemplateStep.allCases, id: \.self) { step in
                Circle()
                    .fill(step.rawValue <= currentStep.rawValue ? Color.blue : Color(.systemGray4))
                    .frame(width: 12, height: 12)
                
                if step != CreateTemplateStep.allCases.last {
                    Rectangle()
                        .fill(step.rawValue < currentStep.rawValue ? Color.blue : Color(.systemGray4))
                        .frame(height: 2)
                }
            }
        }
        .padding(.horizontal, 20)
    }
    
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case .basicInfo:
            basicInfoStep
        case .categoryAndDifficulty:
            categoryAndDifficultyStep
        case .targetMuscles:
            targetMusclesStep
        case .equipment:
            equipmentStep
        case .exercises:
            exercisesStep
        case .review:
            reviewStep
        }
    }
    
    private var navigationButton: some View {
        Button(action: nextAction) {
            if currentStep == .review {
                if isCreating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .scaleEffect(0.8)
                } else {
                    Text("Create")
                        .fontWeight(.semibold)
                }
            } else {
                Text("Next")
                    .fontWeight(.semibold)
            }
        }
        .disabled(isNextDisabled || isCreating)
    }
    
    // MARK: - Step Views
    
    private var basicInfoStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Basic Information",
                subtitle: "Let's start with the template basics"
            )
            
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Template Name")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Enter template name", text: $templateName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description (Optional)")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Describe your template...", text: $templateDescription, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Estimated Duration")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        Slider(value: $estimatedDuration, in: 15...120, step: 5)
                        Text("\(Int(estimatedDuration)) min")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .frame(width: 60)
                    }
                }
                
                Toggle("Make this template public", isOn: $isPublic)
                    .font(.subheadline)
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    private var categoryAndDifficultyStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Category & Difficulty",
                subtitle: "Help users find your template"
            )
            
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Category")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                        ForEach(WorkoutTemplateCategory.allCases, id: \.self) { category in
                            CategorySelectionCard(
                                category: category,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Difficulty Level")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 12) {
                        ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                            DifficultySelectionChip(
                                difficulty: difficulty,
                                isSelected: selectedDifficulty == difficulty,
                                action: { selectedDifficulty = difficulty }
                            )
                        }
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    private var targetMusclesStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Target Muscle Groups",
                subtitle: "What muscles will this template focus on?"
            )
            
            VStack(alignment: .leading, spacing: 16) {
                FlowLayout(spacing: 12) {
                    ForEach(MuscleGroup.allCases, id: \.self) { muscle in
                        MuscleGroupSelectionChip(
                            muscleGroup: muscle,
                            isSelected: selectedMuscleGroups.contains(muscle),
                            action: {
                                if selectedMuscleGroups.contains(muscle) {
                                    selectedMuscleGroups.remove(muscle)
                                } else {
                                    selectedMuscleGroups.insert(muscle)
                                }
                            }
                        )
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    private var equipmentStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Equipment Required",
                subtitle: "What equipment is needed for this template?"
            )
            
            VStack(alignment: .leading, spacing: 16) {
                FlowLayout(spacing: 12) {
                    ForEach(equipmentOptions, id: \.self) { equipment in
                        EquipmentSelectionChip(
                            equipment: equipment,
                            isSelected: selectedEquipment.contains(equipment),
                            action: {
                                if selectedEquipment.contains(equipment) {
                                    selectedEquipment.remove(equipment)
                                } else {
                                    selectedEquipment.insert(equipment)
                                }
                            }
                        )
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    private var exercisesStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Add Exercises",
                subtitle: "Build your workout template"
            )
            
            VStack(alignment: .leading, spacing: 16) {
                Button(action: { showingExercisePicker = true }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Exercises")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .cornerRadius(12)
                }
                
                if !selectedExercises.isEmpty {
                    LazyVStack(spacing: 12) {
                        ForEach(selectedExercises.indices, id: \.self) { index in
                            ExerciseSelectionRow(
                                exerciseSelection: $selectedExercises[index],
                                onRemove: {
                                    selectedExercises.remove(at: index)
                                }
                            )
                        }
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    private var reviewStep: some View {
        VStack(alignment: .leading, spacing: 24) {
            StepHeader(
                title: "Review Template",
                subtitle: "Everything looks good? Let's create it!"
            )
            
            VStack(alignment: .leading, spacing: 20) {
                // Template Summary
                VStack(alignment: .leading, spacing: 12) {
                    Text(templateName)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    if !templateDescription.isEmpty {
                        Text(templateDescription)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        CategoryBadge(category: selectedCategory)
                        DifficultyBadge(difficulty: selectedDifficulty)
                        Spacer()
                    }
                    
                    HStack {
                        Label("\(selectedExercises.count) exercises", systemImage: "figure.strengthtraining.traditional")
                        Spacer()
                        Label("\(Int(estimatedDuration)) min", systemImage: "clock")
                    }
                    .font(.caption)
                    .foregroundColor(.secondary)
                }
                
                // Muscle Groups
                if !selectedMuscleGroups.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Target Muscle Groups")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(Array(selectedMuscleGroups), id: \.self) { muscle in
                                MuscleGroupTag(muscle: muscle, isPrimary: true)
                            }
                        }
                    }
                }
                
                // Equipment
                if !selectedEquipment.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Equipment Required")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        
                        FlowLayout(spacing: 8) {
                            ForEach(Array(selectedEquipment), id: \.self) { equipment in
                                EquipmentTag(equipment: equipment)
                            }
                        }
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }
    
    // MARK: - Helper Properties
    
    private var isNextDisabled: Bool {
        switch currentStep {
        case .basicInfo:
            return templateName.isEmpty
        case .categoryAndDifficulty:
            return false
        case .targetMuscles:
            return selectedMuscleGroups.isEmpty
        case .equipment:
            return false
        case .exercises:
            return selectedExercises.isEmpty
        case .review:
            return false
        }
    }
    
    // MARK: - Actions
    
    private func nextAction() {
        if currentStep == .review {
            createTemplate()
        } else {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep = CreateTemplateStep(rawValue: currentStep.rawValue + 1) ?? currentStep
            }
        }
    }
    
    private func setupRepositories() {
        exerciseRepository = ExerciseRepository(context: viewContext)
        templateRepository = WorkoutTemplateRepository(context: viewContext)
    }
    
    private func createTemplate() {
        isCreating = true
        
        let context = TemplateCreationContext(
            targetMuscleGroups: Array(selectedMuscleGroups),
            selectedEquipment: Array(selectedEquipment),
            difficultyLevel: selectedDifficulty,
            estimatedDuration: Int(estimatedDuration),
            category: selectedCategory,
            isPublic: isPublic
        )
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            guard let templateRepo = templateRepository else {
                isCreating = false
                return
            }
            
            let template = templateRepo.createTemplate(
                from: context,
                name: templateName,
                description: templateDescription
            )
            
            // Add exercises to template
            for exerciseSelection in selectedExercises {
                templateRepo.addExerciseToTemplate(
                    template: template,
                    exercise: exerciseSelection.exercise,
                    sets: Int32(exerciseSelection.sets),
                    reps: Int32(exerciseSelection.reps),
                    weight: exerciseSelection.weight,
                    duration: Int32(exerciseSelection.duration),
                    restTime: Int32(exerciseSelection.restTime),
                    notes: exerciseSelection.notes.isEmpty ? nil : exerciseSelection.notes
                )
            }
            
            isCreating = false
            dismiss()
        }
    }
}

// MARK: - Supporting Types and Views

enum CreateTemplateStep: Int, CaseIterable {
    case basicInfo = 0
    case categoryAndDifficulty = 1
    case targetMuscles = 2
    case equipment = 3
    case exercises = 4
    case review = 5
}

struct ExerciseSelection {
    let exercise: Exercise
    var sets: Int = 3
    var reps: Int = 10
    var weight: Double = 0
    var duration: Int = 0
    var restTime: Int = 60
    var notes: String = ""
}

struct StepHeader: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

struct CategorySelectionCard: View {
    let category: WorkoutTemplateCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? .white : category.color)
                
                Text(category.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? category.color : Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct DifficultySelectionChip: View {
    let difficulty: DifficultyLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(difficulty.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : difficulty.color)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? difficulty.color : difficulty.color.opacity(0.1))
                .cornerRadius(20)
        }
    }
}

struct MuscleGroupSelectionChip: View {
    let muscleGroup: MuscleGroup
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(muscleGroup.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .blue)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
                .cornerRadius(16)
        }
    }
}

struct EquipmentSelectionChip: View {
    let equipment: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(equipment)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .orange)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.orange : Color.orange.opacity(0.1))
                .cornerRadius(16)
        }
    }
}

struct ExerciseSelectionRow: View {
    @Binding var exerciseSelection: ExerciseSelection
    let onRemove: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(exerciseSelection.exercise.safeName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Button(action: onRemove) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundColor(.red)
                }
            }
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Sets")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    TextField("3", value: $exerciseSelection.sets, formatter: NumberFormatter())
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 60)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Reps")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    TextField("10", value: $exerciseSelection.reps, formatter: NumberFormatter())
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 60)
                }
                
                if exerciseSelection.weight > 0 {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Weight")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        TextField("0", value: $exerciseSelection.weight, formatter: NumberFormatter())
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 80)
                    }
                }
                
                Spacer()
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// Placeholder for exercise picker
struct ExercisePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedExercises: [ExerciseSelection]
    
    var body: some View {
        NavigationView {
            Text("Exercise Picker - To be implemented")
                .navigationTitle("Select Exercises")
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
    CreateTemplateView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
