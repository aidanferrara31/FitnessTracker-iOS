import SwiftUI

/// Interface for logging set performance during live workouts
struct SetPerformanceLogView: View {
    let exercise: Exercise
    let setNumber: Int
    let suggestedReps: Int
    let suggestedWeight: Double
    let suggestedDuration: Int
    
    @State private var actualReps: String = ""
    @State private var actualWeight: String = ""
    @State private var actualDuration: String = ""
    @State private var notes: String = ""
    @State private var showingDurationPicker = false
    @State private var durationMinutes: Int = 0
    @State private var durationSeconds: Int = 0
    
    let onComplete: (Int?, Double?, TimeInterval?, String?) -> Void
    let onCancel: () -> Void
    
    private var canComplete: Bool {
        !actualReps.isEmpty || !actualWeight.isEmpty || !actualDuration.isEmpty
    }
    
    private var isStrengthExercise: Bool {
        exercise.exerciseType == ExerciseType.strength.rawValue ||
        exercise.exerciseType == ExerciseType.power.rawValue
    }
    
    private var isTimedExercise: Bool {
        exercise.exerciseType == ExerciseType.cardio.rawValue ||
        exercise.exerciseType == ExerciseType.endurance.rawValue ||
        exercise.exerciseType == ExerciseType.flexibility.rawValue
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Exercise Info Header
                    exerciseInfoHeader
                    
                    // Performance Input Section
                    performanceInputSection
                    
                    // Notes Section
                    notesSection
                    
                    // Action Buttons
                    actionButtons
                }
                .padding()
            }
            .navigationTitle("Log Set \(setNumber)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", action: onCancel)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Complete") {
                        completeSet()
                    }
                    .disabled(!canComplete)
                    .fontWeight(.semibold)
                }
            }
        }
        .onAppear {
            setupInitialValues()
        }
    }
    
    // MARK: - View Components
    
    private var exerciseInfoHeader: some View {
        VStack(spacing: 12) {
            // Exercise Name
            Text(exercise.safeName)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            // Set Information
            VStack(spacing: 4) {
                Text("Set \(setNumber)")
                    .font(.headline)
                    .foregroundColor(.blue)
                
                Text("Log your actual performance")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var performanceInputSection: some View {
        VStack(spacing: 16) {
            Text("Performance")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            if isStrengthExercise {
                strengthInputs
            }
            
            if isTimedExercise {
                timedInputs
            }
            
            // Always show reps for flexibility
            if !isStrengthExercise {
                repsInput
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var strengthInputs: some View {
        VStack(spacing: 16) {
            // Reps Input
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Reps")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Suggested: \(suggestedReps)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                TextField("Reps", text: $actualReps)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.numberPad)
                    .frame(width: 80)
                    .multilineTextAlignment(.center)
            }
            
            // Weight Input
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weight (lbs)")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Suggested: \(String(format: "%.1f", suggestedWeight))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                TextField("Weight", text: $actualWeight)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.decimalPad)
                    .frame(width: 80)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    private var timedInputs: some View {
        VStack(spacing: 16) {
            // Duration Input
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Duration")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Suggested: \(formatDuration(suggestedDuration))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: {
                    showingDurationPicker = true
                }) {
                    HStack {
                        Text(actualDuration.isEmpty ? "Set Duration" : actualDuration)
                            .foregroundColor(actualDuration.isEmpty ? .secondary : .primary)
                        
                        Image(systemName: "clock")
                            .foregroundColor(.blue)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.gray.opacity(0.3), lineWidth: 1)
                    )
                }
            }
        }
    }
    
    private var repsInput: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Repetitions")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("How many times completed")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            TextField("Reps", text: $actualReps)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.numberPad)
                .frame(width: 80)
                .multilineTextAlignment(.center)
        }
    }
    
    private var notesSection: some View {
        VStack(spacing: 12) {
            Text("Notes (Optional)")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            TextField("How did this set feel? Any observations...", text: $notes, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(3...6)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Complete Set Button
            Button(action: completeSet) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Complete Set")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: canComplete ? [.green, .green.opacity(0.8)] : [.gray, .gray.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
            .disabled(!canComplete)
            
            // Quick Actions
            HStack(spacing: 12) {
                Button("Use Suggested") {
                    useSuggestedValues()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.blue, lineWidth: 1)
                )
                
                Button("Failed Set") {
                    logFailedSet()
                }
                .font(.subheadline)
                .foregroundColor(.red)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.red, lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - Duration Picker Sheet
    
    private var durationPickerSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Set Duration")
                    .font(.title2)
                    .fontWeight(.bold)
                
                HStack(spacing: 20) {
                    // Minutes Picker
                    VStack {
                        Text("Minutes")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Picker("Minutes", selection: $durationMinutes) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text("\(minute)").tag(minute)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100, height: 120)
                    }
                    
                    Text(":")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    // Seconds Picker
                    VStack {
                        Text("Seconds")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Picker("Seconds", selection: $durationSeconds) {
                            ForEach(0..<60, id: \.self) { second in
                                Text("\(second)").tag(second)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(width: 100, height: 120)
                    }
                }
                
                Button("Set Duration") {
                    let totalSeconds = durationMinutes * 60 + durationSeconds
                    actualDuration = formatDuration(totalSeconds)
                    showingDurationPicker = false
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(.blue)
                .cornerRadius(12)
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        showingDurationPicker = false
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
    
    // MARK: - Helper Methods
    
    private func setupInitialValues() {
        if isStrengthExercise {
            actualReps = "\(suggestedReps)"
            actualWeight = String(format: "%.1f", suggestedWeight)
        }
        
        if isTimedExercise && suggestedDuration > 0 {
            actualDuration = formatDuration(suggestedDuration)
            durationMinutes = suggestedDuration / 60
            durationSeconds = suggestedDuration % 60
        }
    }
    
    private func useSuggestedValues() {
        actualReps = "\(suggestedReps)"
        actualWeight = String(format: "%.1f", suggestedWeight)
        
        if suggestedDuration > 0 {
            actualDuration = formatDuration(suggestedDuration)
        }
    }
    
    private func logFailedSet() {
        actualReps = "0"
        actualWeight = "0"
        actualDuration = "0:00"
        notes = "Failed set - unable to complete"
    }
    
    private func completeSet() {
        let reps = Int(actualReps)
        let weight = Double(actualWeight)
        
        var duration: TimeInterval? = nil
        if !actualDuration.isEmpty && actualDuration != "0:00" {
            duration = parseDuration(actualDuration)
        }
        
        let finalNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        onComplete(reps, weight, duration, finalNotes.isEmpty ? nil : finalNotes)
    }
    
    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let remainingSeconds = seconds % 60
        return String(format: "%d:%02d", minutes, remainingSeconds)
    }
    
    private func parseDuration(_ durationString: String) -> TimeInterval {
        let components = durationString.split(separator: ":")
        guard components.count == 2,
              let minutes = Int(components[0]),
              let seconds = Int(components[1]) else {
            return 0
        }
        return TimeInterval(minutes * 60 + seconds)
    }
}

#Preview {
    SetPerformanceLogView(
        exercise: {
            // Create a sample exercise for preview
            let exercise = Exercise()
            exercise.name = "Barbell Bench Press"
            exercise.exerciseType = ExerciseType.strength.rawValue
            return exercise
        }(),
        setNumber: 1,
        suggestedReps: 10,
        suggestedWeight: 135.0,
        suggestedDuration: 0,
        onComplete: { _, _, _, _ in },
        onCancel: {}
    )
}
