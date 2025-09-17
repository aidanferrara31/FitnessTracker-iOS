import SwiftUI

/// Component for selecting and configuring AI Coach personality
struct AICoachPersonalitySelector: View {
    @Binding var selectedPersonality: AICoachPersonality
    @State private var showingPersonalityDetail = false
    
    let onPersonalityChanged: (AICoachPersonality) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundColor(.blue)
                    
                    Text("Choose Your AI Coach")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Spacer()
                }
                
                Text("Select a coaching personality that motivates you best")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // Personality Cards
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                ForEach(AICoachPersonality.allCases, id: \.self) { personality in
                    PersonalityCard(
                        personality: personality,
                        isSelected: personality == selectedPersonality,
                        onTap: {
                            selectedPersonality = personality
                            onPersonalityChanged(personality)
                        },
                        onDetailTap: {
                            showingPersonalityDetail = true
                        }
                    )
                }
            }
            
            // Current Selection Info
            CurrentPersonalityView(personality: selectedPersonality)
        }
        .sheet(isPresented: $showingPersonalityDetail) {
            PersonalityDetailView(personality: selectedPersonality)
        }
    }
}

// MARK: - Personality Card

private struct PersonalityCard: View {
    let personality: AICoachPersonality
    let isSelected: Bool
    let onTap: () -> Void
    let onDetailTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSelected ? LinearGradient(gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing) : LinearGradient(gradient: Gradient(colors: [Color(.systemGray6), Color(.systemGray6)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: personality.iconName)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : .primary)
                }
                
                // Name
                Text(personality.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                
                // Description (truncated)
                Text(personality.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                
                // Sample Message Preview
                Text("\"\(personality.sampleMessage)\"")
                    .font(.caption2)
                    .italic()
                    .foregroundColor(.blue)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 8)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 180)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(
                        color: isSelected ? .blue.opacity(0.3) : .black.opacity(0.1),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? .blue : Color.clear,
                        lineWidth: 2
                    )
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button("Learn More") {
                onDetailTap()
            }
        }
    }
}

// MARK: - Current Personality View

private struct CurrentPersonalityView: View {
    let personality: AICoachPersonality
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Your Coach")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                HStack(spacing: 6) {
                    Image(systemName: personality.iconName)
                        .foregroundColor(.blue)
                    
                    Text(personality.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.blue)
                }
            }
            
            Text(personality.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Sample Message
            VStack(alignment: .leading, spacing: 8) {
                Text("Sample Message:")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
                
                Text(personality.sampleMessage)
                    .font(.subheadline)
                    .italic()
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6))
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

// MARK: - Personality Detail View

private struct PersonalityDetailView: View {
    let personality: AICoachPersonality
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(LinearGradient(gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 80, height: 80)
                
                Image(systemName: personality.iconName)
                    .font(.largeTitle)
                    .foregroundColor(.white)
            }
                        
                        Text(personality.displayName)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text(personality.description)
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)
                    
                    // Message Style
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Coaching Style", systemImage: "message.badge")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(personality.messageStyle.capitalized)
                            .font(.subheadline)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemGray6))
                            )
                    }
                    
                    // Sample Messages
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Sample Messages", systemImage: "quote.bubble")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            MessageBubble(
                                title: "Workout Start",
                                message: getSampleMessage(for: .workoutStart)
                            )
                            
                            MessageBubble(
                                title: "Encouragement",
                                message: getSampleMessage(for: .exerciseEncouragement)
                            )
                            
                            MessageBubble(
                                title: "Completion",
                                message: getSampleMessage(for: .workoutCompletion)
                            )
                        }
                    }
                    
                    // Best For Section
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Best For", systemImage: "star.circle")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(getBestForDescription())
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Coach Details")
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
    
    private func getSampleMessage(for type: MotivationalMessageType) -> String {
        let context = MotivationalContext(
            exerciseCount: 5,
            completionRate: 0.85,
            workoutDuration: 2400,
            difficultyLevel: .intermediate,
            userExperienceLevel: "intermediate"
        )
        
        // Use the shared instance instead of creating a new one
        return AICoachService.shared.generateMotivationalMessage(for: context, type: type)
    }
    
    private func getBestForDescription() -> String {
        switch personality {
        case .supportive:
            return "Perfect for beginners or anyone who needs positive reinforcement and encouragement to stay motivated."
        case .drillSergeant:
            return "Ideal for experienced athletes or those who respond well to tough love and high-energy motivation."
        case .dataAnalyst:
            return "Great for analytical minds who are motivated by metrics, data, and logical reasoning."
        case .zenMaster:
            return "Perfect for those who prefer mindful approach to fitness and value balance and inner peace."
        }
    }
}

// MARK: - Message Bubble

private struct MessageBubble: View {
    let title: String
    let message: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.subheadline)
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.blue.opacity(0.1))
                )
        }
    }
}

// MARK: - Preview

#Preview {
    AICoachPersonalitySelector(
        selectedPersonality: .constant(.supportive),
        onPersonalityChanged: { _ in }
    )
    .padding()
}

#Preview("Detail View") {
    PersonalityDetailView(personality: .supportive)
}
