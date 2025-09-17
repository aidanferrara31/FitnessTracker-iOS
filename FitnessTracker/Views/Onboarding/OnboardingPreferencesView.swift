import SwiftUI

/// Workout preferences view for onboarding
struct OnboardingPreferencesView: View {
    @State private var workoutDuration: Double
    @State private var workoutFrequency: Double
    @State private var preferredTime: PreferredWorkoutTime = .morning
    @State private var notifications: Bool = true
    
    let currentDuration: Int
    let currentFrequency: Int
    
    let onUpdate: (Int, Int) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentDuration: Int,
        currentFrequency: Int,
        onUpdate: @escaping (Int, Int) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentDuration = currentDuration
        self.currentFrequency = currentFrequency
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        _workoutDuration = State(initialValue: Double(currentDuration))
        _workoutFrequency = State(initialValue: Double(currentFrequency))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "gearshape.fill")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("Set Your Preferences")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("Customize your workout experience to fit your lifestyle")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Preferences Section
                VStack(spacing: 32) {
                    // Workout Duration
                    PreferenceSection(
                        icon: "clock.fill",
                        title: "Workout Duration",
                        description: "How long do you typically want to work out?"
                    ) {
                        VStack(spacing: 16) {
                            HStack {
                                Text("\(Int(workoutDuration)) minutes")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                
                                Spacer()
                                
                                Text(getDurationDescription(for: Int(workoutDuration)))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Slider(
                                value: $workoutDuration,
                                in: 15...120,
                                step: 5
                            ) {
                                Text("Duration")
                            } minimumValueLabel: {
                                Text("15m")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } maximumValueLabel: {
                                Text("2h")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .accentColor(.blue)
                            .onChange(of: workoutDuration) { oldValue, newValue in
                                updatePreferences()
                            }
                            
                            // Duration Presets
                            HStack(spacing: 12) {
                                ForEach([20, 30, 45, 60], id: \.self) { duration in
                                    Button("\(duration)m") {
                                        workoutDuration = Double(duration)
                                        updatePreferences()
                                    }
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Int(workoutDuration) == duration ? .blue : Color(.systemGray5))
                                    )
                                    .foregroundColor(Int(workoutDuration) == duration ? .white : .primary)
                                }
                            }
                        }
                    }
                    
                    // Workout Frequency
                    PreferenceSection(
                        icon: "calendar.badge.clock",
                        title: "Workout Frequency",
                        description: "How many days per week do you want to work out?"
                    ) {
                        VStack(spacing: 16) {
                            HStack {
                                Text("\(Int(workoutFrequency)) days per week")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                                
                                Spacer()
                                
                                Text(getFrequencyDescription(for: Int(workoutFrequency)))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Slider(
                                value: $workoutFrequency,
                                in: 1...7,
                                step: 1
                            ) {
                                Text("Frequency")
                            } minimumValueLabel: {
                                Text("1")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } maximumValueLabel: {
                                Text("7")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .accentColor(.blue)
                            .onChange(of: workoutFrequency) { oldValue, newValue in
                                updatePreferences()
                            }
                            
                            // Frequency Presets
                            HStack(spacing: 12) {
                                ForEach([2, 3, 4, 5], id: \.self) { frequency in
                                    Button("\(frequency)x") {
                                        workoutFrequency = Double(frequency)
                                        updatePreferences()
                                    }
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Int(workoutFrequency) == frequency ? .blue : Color(.systemGray5))
                                    )
                                    .foregroundColor(Int(workoutFrequency) == frequency ? .white : .primary)
                                }
                            }
                        }
                    }
                    
                    // Preferred Workout Time
                    PreferenceSection(
                        icon: "sun.max.fill",
                        title: "Preferred Workout Time",
                        description: "When do you prefer to work out? (This helps with notifications)"
                    ) {
                        VStack(spacing: 12) {
                            ForEach(PreferredWorkoutTime.allCases, id: \.self) { time in
                                WorkoutTimeCard(
                                    time: time,
                                    isSelected: preferredTime == time,
                                    onTap: {
                                        preferredTime = time
                                    }
                                )
                            }
                        }
                    }
                    
                    // Notifications
                    PreferenceSection(
                        icon: "bell.fill",
                        title: "Workout Reminders",
                        description: "Get motivated with workout reminders and encouragement"
                    ) {
                        VStack(spacing: 16) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Enable Notifications")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                    
                                    Text("Receive workout reminders and motivation from your AI coach")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $notifications)
                                    .scaleEffect(1.2)
                            }
                            
                            if notifications {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("You'll receive:")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                                .font(.caption)
                                            
                                            Text("Workout reminders based on your schedule")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        HStack {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                                .font(.caption)
                                            
                                            Text("Motivational messages from your AI coach")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        HStack {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                                .font(.caption)
                                            
                                            Text("Achievement notifications and progress updates")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                }
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(.green.opacity(0.1))
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                // Weekly Schedule Preview
                WeeklySchedulePreview(
                    frequency: Int(workoutFrequency),
                    duration: Int(workoutDuration),
                    preferredTime: preferredTime
                )
                .padding(.horizontal, 24)
                
                // Navigation Buttons
                HStack(spacing: 16) {
                    Button(action: onBack) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                            Text("Back")
                        }
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.blue, lineWidth: 2)
                        )
                    }
                    
                    Button(action: onContinue) {
                        HStack(spacing: 8) {
                            Text("Continue")
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func updatePreferences() {
        onUpdate(Int(workoutDuration), Int(workoutFrequency))
    }
    
    private func getDurationDescription(for duration: Int) -> String {
        switch duration {
        case 15...25:
            return "Quick & Efficient"
        case 26...40:
            return "Balanced"
        case 41...60:
            return "Comprehensive"
        case 61...90:
            return "Extended"
        default:
            return "Intensive"
        }
    }
    
    private func getFrequencyDescription(for frequency: Int) -> String {
        switch frequency {
        case 1...2:
            return "Light Activity"
        case 3:
            return "Moderate"
        case 4...5:
            return "Active"
        case 6...7:
            return "Very Active"
        default:
            return "Custom"
        }
    }
}

// MARK: - Preference Section

private struct PreferenceSection<Content: View>: View {
    let icon: String
    let title: String
    let description: String
    let content: Content
    
    init(
        icon: String,
        title: String,
        description: String,
        @ViewBuilder content: () -> Content
    ) {
        self.icon = icon
        self.title = title
        self.description = description
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.blue)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            
            content
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Workout Time Card

private struct WorkoutTimeCard: View {
    let time: PreferredWorkoutTime
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: time.iconName)
                    .font(.title3)
                    .foregroundColor(isSelected ? .white : .blue)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(time.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    Text(time.timeRange)
                        .font(.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? .blue : Color(.tertiarySystemBackground))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Weekly Schedule Preview

private struct WeeklySchedulePreview: View {
    let frequency: Int
    let duration: Int
    let preferredTime: PreferredWorkoutTime
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "calendar.badge.checkmark")
                    .foregroundColor(.green)
                
                Text("Your Weekly Schedule Preview")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Text("Frequency:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(frequency) workouts per week")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Duration:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(duration) minutes each")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                
                HStack {
                    Text("Total Time:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(frequency * duration) minutes per week")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
                
                HStack {
                    Text("Preferred Time:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(preferredTime.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.green.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Supporting Types

private enum PreferredWorkoutTime: String, CaseIterable {
    case morning = "morning"
    case afternoon = "afternoon"
    case evening = "evening"
    case flexible = "flexible"
    
    var displayName: String {
        switch self {
        case .morning:
            return "Morning"
        case .afternoon:
            return "Afternoon"
        case .evening:
            return "Evening"
        case .flexible:
            return "Flexible"
        }
    }
    
    var timeRange: String {
        switch self {
        case .morning:
            return "6:00 AM - 11:00 AM"
        case .afternoon:
            return "12:00 PM - 5:00 PM"
        case .evening:
            return "6:00 PM - 10:00 PM"
        case .flexible:
            return "Any time works"
        }
    }
    
    var iconName: String {
        switch self {
        case .morning:
            return "sunrise.fill"
        case .afternoon:
            return "sun.max.fill"
        case .evening:
            return "moon.fill"
        case .flexible:
            return "clock.fill"
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingPreferencesView(
        currentDuration: 30,
        currentFrequency: 3,
        onUpdate: { _, _ in },
        onContinue: {},
        onBack: {}
    )
}
