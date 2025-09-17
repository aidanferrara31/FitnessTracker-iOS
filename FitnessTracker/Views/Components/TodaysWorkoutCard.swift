import SwiftUI

/// Card component displaying today's workout information
struct TodaysWorkoutCard: View {
    let todaysWorkout: TodaysWorkout?
    let onStartWorkout: (Routine) -> Void
    let onContinueWorkout: (Routine) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Image(systemName: "calendar.circle.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Today's Workout")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(todayString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            // Content
            if let workout = todaysWorkout {
                WorkoutContent(
                    workout: workout,
                    onStartWorkout: onStartWorkout,
                    onContinueWorkout: onContinueWorkout
                )
            } else {
                EmptyWorkoutContent()
            }
        }
        .padding(20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
    
    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
}

// MARK: - Workout Content

private struct WorkoutContent: View {
    let workout: TodaysWorkout
    let onStartWorkout: (Routine) -> Void
    let onContinueWorkout: (Routine) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Workout status badge
            HStack {
                Image(systemName: workout.type.systemImage)
                    .foregroundColor(workout.type.color)
                
                Text(workout.type.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(workout.type.color)
                
                Spacer()
                
                if workout.type == .inProgress {
                    Text("\(Int(workout.progress * 100))% Complete")
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.2))
                        .foregroundColor(.green)
                        .cornerRadius(4)
                }
            }
            
            // Routine information
            if let routine = workout.routine {
                VStack(alignment: .leading, spacing: 8) {
                    Text(routine.safeName)
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    HStack(spacing: 16) {
                        Label("\(routine.exerciseCount) exercises", systemImage: "list.bullet")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Label("\(workout.estimatedDuration) min", systemImage: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if let focus = routine.primaryFocus, !focus.isEmpty {
                            Label(focus.capitalized, systemImage: "target")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    // Progress bar for in-progress workouts
                    if workout.type == .inProgress {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Progress")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                if let startedAt = workout.startedAt {
                                    Text("Started \(timeAgo(from: startedAt))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            SwiftUI.ProgressView(value: workout.progress)
                                .progressViewStyle(LinearProgressViewStyle(tint: .green))
                                .scaleEffect(y: 0.8)
                        }
                    }
                }
                
                // Action button
                actionButton(for: workout, routine: routine)
            }
        }
    }
    
    @ViewBuilder
    private func actionButton(for workout: TodaysWorkout, routine: Routine) -> some View {
        Button(action: {
            switch workout.type {
            case .inProgress:
                onContinueWorkout(routine)
            case .scheduled, .suggested:
                onStartWorkout(routine)
            case .completed:
                // Could navigate to workout summary
                break
            }
        }) {
            HStack {
                Image(systemName: buttonSystemImage(for: workout.type))
                    .font(.headline)
                
                Text(buttonTitle(for: workout.type))
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(buttonColor(for: workout.type))
            .cornerRadius(12)
        }
        .disabled(workout.type == .completed)
    }
    
    private func buttonSystemImage(for type: TodaysWorkoutType) -> String {
        switch type {
        case .inProgress: return "play.circle.fill"
        case .scheduled, .suggested: return "play.fill"
        case .completed: return "checkmark.circle.fill"
        }
    }
    
    private func buttonTitle(for type: TodaysWorkoutType) -> String {
        switch type {
        case .inProgress: return "Continue Workout"
        case .scheduled: return "Start Scheduled Workout"
        case .suggested: return "Start Suggested Workout"
        case .completed: return "Completed"
        }
    }
    
    private func buttonColor(for type: TodaysWorkoutType) -> Color {
        switch type {
        case .inProgress: return .green
        case .scheduled: return .blue
        case .suggested: return .orange
        case .completed: return .gray
        }
    }
    
    private func timeAgo(from date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Empty State

private struct EmptyWorkoutContent: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.title)
                .foregroundColor(.gray)
            
            Text("No workout scheduled for today")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("Check out the quick start options below to begin a workout")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    VStack(spacing: 20) {
        // In-progress workout
        TodaysWorkoutCard(
            todaysWorkout: TodaysWorkout(
                type: .inProgress,
                routine: nil, // Would be a real routine in practice
                estimatedDuration: 45,
                progress: 0.6,
                startedAt: Date().addingTimeInterval(-1800) // 30 minutes ago
            ),
            onStartWorkout: { _ in },
            onContinueWorkout: { _ in }
        )
        
        // Suggested workout
        TodaysWorkoutCard(
            todaysWorkout: TodaysWorkout(
                type: .suggested,
                routine: nil, // Would be a real routine in practice
                estimatedDuration: 30,
                progress: 0.0,
                startedAt: nil
            ),
            onStartWorkout: { _ in },
            onContinueWorkout: { _ in }
        )
        
        // No workout
        TodaysWorkoutCard(
            todaysWorkout: nil,
            onStartWorkout: { _ in },
            onContinueWorkout: { _ in }
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
