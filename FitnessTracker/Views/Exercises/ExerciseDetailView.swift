import SwiftUI
import CoreData

/// Detailed view for an individual exercise
struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var viewContext
    
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header section
                    ExerciseHeaderSection(exercise: exercise)
                    
                    // Instructions section
                    if let instructions = exercise.instructions, !instructions.isEmpty {
                        InstructionsSection(instructions: instructions)
                    }
                    
                    // Muscle groups section
                    MuscleGroupsSection(exercise: exercise)
                    
                    // Exercise details section
                    ExerciseDetailsSection(exercise: exercise)
                    
                    // Performance history section
                    PerformanceHistorySection(exercise: exercise)
                    
                    Spacer(minLength: 20)
                }
                .padding()
            }
            .navigationTitle(exercise.name ?? "Exercise")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                if exercise.isCustom {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Menu {
                            Button(action: {
                                showEditSheet = true
                            }) {
                                Label("Edit", systemImage: "pencil")
                            }
                            
                            Button(role: .destructive, action: {
                                showDeleteAlert = true
                            }) {
                                Label("Delete", systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
            .sheet(isPresented: $showEditSheet) {
                EditExerciseView(exercise: exercise)
            }
            .alert("Delete Exercise", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteExercise()
                }
            } message: {
                Text("Are you sure you want to delete this exercise? This action cannot be undone.")
            }
        }
    }
    
    private func deleteExercise() {
        viewContext.delete(exercise)
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error deleting exercise: \(error)")
        }
    }
}

/// Header section with exercise name and key info
struct ExerciseHeaderSection: View {
    let exercise: Exercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name ?? "Unknown Exercise")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if exercise.isCustom {
                        Label("Custom Exercise", systemImage: "person.badge.plus")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                DifficultyBadge(
                    difficulty: DifficultyLevel(rawValue: exercise.difficultyLevel ?? "beginner") ?? .beginner
                )
            }
            
            HStack(spacing: 12) {
                ExerciseTypeBadge(
                    type: ExerciseType(rawValue: exercise.exerciseType ?? "strength") ?? .strength
                )
                
                Spacer()
                
                if let createdAt = exercise.createdAt {
                    Text("Added \(createdAt, style: .date)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

/// Instructions section
struct InstructionsSection: View {
    let instructions: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Instructions", systemImage: "list.number")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text(instructions)
                .font(.body)
                .lineLimit(nil)
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
        }
    }
}

/// Muscle groups section with visual representation
struct MuscleGroupsSection: View {
    let exercise: Exercise
    
    private var primaryMuscles: [MuscleGroup] {
        guard let primary = exercise.primaryMuscleGroups as? [String] else { return [] }
        return primary.compactMap { MuscleGroup(rawValue: $0) }
    }
    
    private var secondaryMuscles: [MuscleGroup] {
        guard let secondary = exercise.secondaryMuscleGroups as? [String] else { return [] }
        return secondary.compactMap { MuscleGroup(rawValue: $0) }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Targeted Muscles", systemImage: "figure.strengthtraining.traditional")
                .font(.headline)
                .foregroundColor(.primary)
            
            if !primaryMuscles.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Primary")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.red)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                        ForEach(primaryMuscles, id: \.self) { muscle in
                            MuscleGroupCard(muscle: muscle, isPrimary: true)
                        }
                    }
                }
            }
            
            if !secondaryMuscles.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Secondary")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                        ForEach(secondaryMuscles, id: \.self) { muscle in
                            MuscleGroupCard(muscle: muscle, isPrimary: false)
                        }
                    }
                }
            }
        }
    }
}

/// Individual muscle group card
struct MuscleGroupCard: View {
    let muscle: MuscleGroup
    let isPrimary: Bool
    
    var body: some View {
        HStack {
            Image(systemName: muscleIcon)
                .foregroundColor(isPrimary ? .red : .orange)
                .frame(width: 20)
            
            Text(muscle.displayName)
                .font(.caption)
                .fontWeight(.medium)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background((isPrimary ? Color.red : Color.orange).opacity(0.1))
        .cornerRadius(8)
    }
    
    private var muscleIcon: String {
        switch muscle.category {
        case .upperBody:
            return "figure.arms.open"
        case .core:
            return "figure.core.workout"
        case .lowerBody:
            return "figure.walk"
        case .fullBody:
            return "figure.strengthtraining.traditional"
        }
    }
}

/// Exercise details section
struct ExerciseDetailsSection: View {
    let exercise: Exercise
    
    private var equipment: [String] {
        return exercise.equipmentRequired as? [String] ?? []
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Details", systemImage: "info.circle")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 8) {
                DetailRow(
                    title: "Type",
                    value: ExerciseType(rawValue: exercise.exerciseType ?? "strength")?.displayName ?? "Unknown",
                    icon: "bolt"
                )
                
                DetailRow(
                    title: "Difficulty",
                    value: DifficultyLevel(rawValue: exercise.difficultyLevel ?? "beginner")?.displayName ?? "Unknown",
                    icon: "star"
                )
                
                if !equipment.isEmpty {
                    DetailRow(
                        title: "Equipment",
                        value: equipment.joined(separator: ", "),
                        icon: "wrench.and.screwdriver"
                    )
                } else {
                    DetailRow(
                        title: "Equipment",
                        value: "None required",
                        icon: "checkmark.circle"
                    )
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}

/// Detail row component
struct DetailRow: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

/// Performance history section
struct PerformanceHistorySection: View {
    let exercise: Exercise
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Performance History", systemImage: "chart.line.uptrend.xyaxis")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View All") {
                    // TODO: Navigate to full performance history
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            // Placeholder for performance chart
            VStack(spacing: 8) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Times Performed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("12")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text("Last Performed")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("2 days ago")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                }
                
                // Placeholder chart area
                Rectangle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(height: 80)
                    .cornerRadius(8)
                    .overlay(
                        Text("Performance chart coming soon")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    )
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let sampleExercise = Exercise(context: context)
    sampleExercise.name = "Push-ups"
    sampleExercise.instructions = "Start in plank position with hands shoulder-width apart. Lower your body until your chest nearly touches the floor. Push back up to starting position."
    sampleExercise.exerciseType = ExerciseType.strength.rawValue
    sampleExercise.difficultyLevel = DifficultyLevel.beginner.rawValue
    sampleExercise.primaryMuscleGroups = [MuscleGroup.chest.rawValue, MuscleGroup.triceps.rawValue]
    sampleExercise.secondaryMuscleGroups = [MuscleGroup.shoulders.rawValue, MuscleGroup.core.rawValue]
    sampleExercise.equipmentRequired = []
    sampleExercise.isCustom = false
    sampleExercise.createdAt = Date()
    
    return ExerciseDetailView(exercise: sampleExercise)
        .environment(\.managedObjectContext, context)
}
