import SwiftUI

/// Component providing quick access to start workouts with various options
struct QuickStartSection: View {
    let quickStartOptions: [QuickStartOption]
    let onStartRoutine: (Routine) -> Void
    let onCreateQuickWorkout: () -> Void
    let onBrowseRoutines: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "bolt.circle.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
                
                Text("Quick Start")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("Browse All") {
                    onBrowseRoutines()
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            
            // Quick start options
            if quickStartOptions.isEmpty {
                EmptyQuickStartState(onBrowseRoutines: onBrowseRoutines)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(quickStartOptions) { option in
                            QuickStartCard(
                                option: option,
                                onTap: {
                                    handleQuickStartTap(option)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 1) // Prevent shadow clipping
                }
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private func handleQuickStartTap(_ option: QuickStartOption) {
        switch option.type {
        case .routine:
            if let routine = option.routine {
                onStartRoutine(routine)
            }
        case .quickWorkout:
            onCreateQuickWorkout()
        case .lastWorkout:
            if let routine = option.routine {
                onStartRoutine(routine)
            }
        }
    }
}

// MARK: - Quick Start Card

private struct QuickStartCard: View {
    let option: QuickStartOption
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Icon and duration
                HStack {
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: option.type.systemImage)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(option.estimatedDuration)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("min")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(option.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text(option.subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Start button
                HStack {
                    Image(systemName: "play.fill")
                        .font(.caption)
                    
                    Text("Start")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue)
                .cornerRadius(8)
            }
            .padding(16)
            .frame(width: 180, height: 140)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.separator), lineWidth: 0.5)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Empty State

private struct EmptyQuickStartState: View {
    let onBrowseRoutines: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "plus.circle.dashed")
                .font(.title)
                .foregroundColor(.gray)
            
            Text("No routines available")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("Create or browse routines to get quick start options")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Browse Routines") {
                onBrowseRoutines()
            }
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.blue)
            .padding(.top, 4)
        }
        .padding(.vertical, 16)
    }
}

// MARK: - Quick Workout Creation Sheet

struct QuickWorkoutCreationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDuration: Int = 15
    @State private var selectedFocus: MuscleGroup?
    @State private var selectedDifficulty: DifficultyLevel = .beginner
    
    let onCreateWorkout: (Int, MuscleGroup?, DifficultyLevel) -> Void
    
    private let durations = [10, 15, 20, 30, 45]
    private let muscleGroups = MuscleGroup.allCases
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quick Workout")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Generate an AI-powered workout based on your preferences")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    // Duration selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Duration")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(durations, id: \.self) { duration in
                                    DurationOption(
                                        duration: duration,
                                        isSelected: selectedDuration == duration,
                                        onTap: { selectedDuration = duration }
                                    )
                                }
                            }
                            .padding(.horizontal, 1)
                        }
                    }
                    
                    // Focus selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Focus (Optional)")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                            FocusOption(
                                title: "Full Body",
                                isSelected: selectedFocus == nil,
                                onTap: { selectedFocus = nil }
                            )
                            
                            ForEach(muscleGroups.prefix(5), id: \.self) { muscle in
                                FocusOption(
                                    title: muscle.displayName,
                                    isSelected: selectedFocus == muscle,
                                    onTap: { selectedFocus = muscle }
                                )
                            }
                        }
                    }
                    
                    // Difficulty selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Difficulty")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 8) {
                            ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                DifficultyOption(
                                    difficulty: difficulty,
                                    isSelected: selectedDifficulty == difficulty,
                                    onTap: { selectedDifficulty = difficulty }
                                )
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Quick Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        onCreateWorkout(selectedDuration, selectedFocus, selectedDifficulty)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Option Components

private struct DurationOption: View {
    let duration: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text("\(duration)")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Text("min")
                    .font(.caption)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .frame(width: 60, height: 60)
            .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private struct FocusOption: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private struct DifficultyOption: View {
    let difficulty: DifficultyLevel
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(difficulty.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(difficulty.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            .foregroundColor(isSelected ? .blue : .primary)
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color(.separator), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Custom Button Style

private struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}


#Preview {
    VStack(spacing: 20) {
        QuickStartSection(
            quickStartOptions: [
                QuickStartOption(
                    id: UUID(),
                    title: "Upper Body Strength",
                    subtitle: "8 exercises • Chest, Arms",
                    estimatedDuration: 45,
                    routine: nil,
                    type: .routine
                ),
                QuickStartOption(
                    id: UUID(),
                    title: "Quick Cardio",
                    subtitle: "High intensity interval training",
                    estimatedDuration: 20,
                    routine: nil,
                    type: .quickWorkout
                ),
                QuickStartOption(
                    id: UUID(),
                    title: "Last Workout",
                    subtitle: "Leg Day • 10 exercises",
                    estimatedDuration: 60,
                    routine: nil,
                    type: .lastWorkout
                )
            ],
            onStartRoutine: { _ in },
            onCreateQuickWorkout: { },
            onBrowseRoutines: { }
        )
        
        QuickStartSection(
            quickStartOptions: [],
            onStartRoutine: { _ in },
            onCreateQuickWorkout: { },
            onBrowseRoutines: { }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
