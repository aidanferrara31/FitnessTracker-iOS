import SwiftUI
import CoreData

struct TemplateDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    let template: WorkoutTemplate
    
    @State private var routineRepository: RoutineRepository?
    @State private var templateRepository: WorkoutTemplateRepository?
    @State private var showingCreateRoutine = false
    @State private var showingShareSheet = false
    @State private var shareText = ""
    @State private var userRating: Double = 0
    @State private var hasRated = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Statistics Section
                    statisticsSection
                    
                    // Description Section
                    if !template.safeDescription.isEmpty {
                        descriptionSection
                    }
                    
                    // Muscle Groups Section
                    if !template.primaryMuscleGroups.isEmpty {
                        muscleGroupsSection
                    }
                    
                    // Equipment Section
                    if !template.safeEquipmentRequired.isEmpty {
                        equipmentSection
                    }
                    
                    // Exercises Section
                    exercisesSection
                    
                    // Action Buttons
                    actionButtonsSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle(template.safeName)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingShareSheet = true }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .onAppear {
                setupRepositories()
                generateShareText()
            }
            .sheet(isPresented: $showingCreateRoutine) {
                CreateRoutineFromTemplateSheet(template: template)
            }
            .sheet(isPresented: $showingShareSheet) {
                ActivityViewController(activityItems: [shareText])
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                CategoryBadge(category: template.templateCategory)
                Spacer()
                DifficultyBadge(difficulty: template.difficulty)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(template.safeName)
                    .font(.title)
                    .fontWeight(.bold)
                
                if !template.safeDescription.isEmpty {
                    Text(template.safeDescription)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            // Rating Section
            if template.ratingCount > 0 || !hasRated {
                ratingSection
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var ratingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if template.ratingCount > 0 {
                HStack {
                    HStack(spacing: 4) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= Int(template.rating.rounded()) ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                        }
                    }
                    
                    Text(template.formattedRating)
                        .fontWeight(.semibold)
                    
                    Text("(\(template.ratingCount) ratings)")
                        .foregroundColor(.secondary)
                    
                    Spacer()
                }
                .font(.subheadline)
            }
            
            if !hasRated {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Rate this template")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        ForEach(1...5, id: \.self) { star in
                            Button(action: {
                                userRating = Double(star)
                                rateTemplate()
                            }) {
                                Image(systemName: star <= Int(userRating) ? "star.fill" : "star")
                                    .foregroundColor(star <= Int(userRating) ? .yellow : .gray)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var statisticsSection: some View {
        HStack(spacing: 20) {
            StatisticView(
                title: "Exercises",
                value: "\(template.exerciseCount)",
                icon: "figure.strengthtraining.traditional"
            )
            
            StatisticView(
                title: "Duration",
                value: template.formattedDuration,
                icon: "clock"
            )
            
            StatisticView(
                title: "Calories",
                value: "\(template.calculatedEstimatedCalories)",
                icon: "flame"
            )
            
            StatisticView(
                title: "Uses",
                value: "\(template.usageCount)",
                icon: "person.2"
            )
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text(template.safeDescription)
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var muscleGroupsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Target Muscle Groups")
                .font(.headline)
                .fontWeight(.semibold)
            
            FlowLayout(spacing: 8) {
                ForEach(template.primaryMuscleGroups, id: \.self) { muscle in
                    MuscleGroupTag(muscle: muscle, isPrimary: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var equipmentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipment Required")
                .font(.headline)
                .fontWeight(.semibold)
            
            FlowLayout(spacing: 8) {
                ForEach(template.safeEquipmentRequired, id: \.self) { equipment in
                    EquipmentTag(equipment: equipment)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var exercisesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exercises (\(template.exerciseCount))")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVStack(spacing: 12) {
                ForEach(template.orderedTemplateExercises, id: \.id) { templateExercise in
                    TemplateExerciseRow(templateExercise: templateExercise)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            // Create Routine Button
            Button(action: {
                createRoutineFromTemplate()
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Create Routine from Template")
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
            
            // Quick Start Button
            Button(action: {
                quickStartWorkout()
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Quick Start Workout")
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
    
    // MARK: - Action Methods
    
    private func setupRepositories() {
        routineRepository = RoutineRepository(context: viewContext)
        templateRepository = WorkoutTemplateRepository(context: viewContext)
    }
    
    private func createRoutineFromTemplate() {
        guard let routineRepository = routineRepository else { return }
        
        let routine = template.createRoutine(context: viewContext)
        templateRepository?.incrementUsageCount(template)
        dismiss()
    }
    
    private func quickStartWorkout() {
        // Create a temporary routine and start workout immediately
        let routine = template.createRoutine(name: "Quick Start - \(template.safeName)", context: viewContext)
        templateRepository?.incrementUsageCount(template)
        
        // TODO: Navigate to live workout view
        dismiss()
    }
    
    private func rateTemplate() {
        guard userRating > 0 else { return }
        
        templateRepository?.rateTemplate(template, rating: userRating)
        hasRated = true
    }
    
    private func generateShareText() {
        shareText = """
        🏋️ Check out this awesome workout template!
        
        📋 \(template.safeName)
        🎯 Category: \(template.templateCategory.displayName)
        📊 Difficulty: \(template.difficulty.displayName)
        ⏱️ Duration: \(template.formattedDuration)
        💪 Exercises: \(template.exerciseCount)
        
        \(template.safeDescription)
        
        #FitnessTracker #WorkoutTemplate #GetFit
        """
    }
}

// MARK: - Supporting Views

struct StatisticView: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TemplateExerciseRow: View {
    let templateExercise: TemplateExercise
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(templateExercise.exerciseName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(templateExercise.formattedSetsReps)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if templateExercise.weight > 0 {
                    Text(templateExercise.formattedWeight)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                
                Text("Rest: \(templateExercise.formattedRestTime)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct EquipmentTag: View {
    let equipment: String
    
    var body: some View {
        Text(equipment)
            .font(.caption2)
            .fontWeight(.medium)
            .foregroundColor(.orange)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(6)
    }
}

struct CreateRoutineFromTemplateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    let template: WorkoutTemplate
    
    @State private var routineName = ""
    @State private var isCreating = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Create Routine from Template")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("This will create a new routine based on the \(template.safeName) template.")
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Routine Name")
                        .font(.headline)
                    
                    TextField("Enter routine name", text: $routineName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Spacer()
                
                Button(action: createRoutine) {
                    if isCreating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Create Routine")
                    }
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(routineName.isEmpty ? Color.gray : Color.blue)
                .cornerRadius(12)
                .disabled(routineName.isEmpty || isCreating)
            }
            .padding(20)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                routineName = template.safeName
            }
        }
    }
    
    private func createRoutine() {
        isCreating = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let routine = template.createRoutine(name: routineName, context: viewContext)
            
            let templateRepository = WorkoutTemplateRepository(context: viewContext)
            templateRepository.incrementUsageCount(template)
            
            isCreating = false
            dismiss()
        }
    }
}

#Preview {
    TemplateDetailView(template: WorkoutTemplate())
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
