import SwiftUI

/// AI Coach personality selection view for onboarding
struct OnboardingAICoachView: View {
    @State private var selectedPersonality: AICoachPersonality
    @State private var showingPersonalityDetail = false
    @State private var detailPersonality: AICoachPersonality = .supportive
    
    let currentPersonality: AICoachPersonality
    
    let onUpdate: (AICoachPersonality) -> Void
    let onContinue: () -> Void
    let onBack: () -> Void
    
    init(
        currentPersonality: AICoachPersonality,
        onUpdate: @escaping (AICoachPersonality) -> Void,
        onContinue: @escaping () -> Void,
        onBack: @escaping () -> Void
    ) {
        self.currentPersonality = currentPersonality
        self.onUpdate = onUpdate
        self.onContinue = onContinue
        self.onBack = onBack
        
        _selectedPersonality = State(initialValue: currentPersonality)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "brain.head.profile")
                        .font(.largeTitle)
                        .foregroundColor(.blue)
                        .padding()
                        .background(
                            Circle()
                                .fill(.blue.opacity(0.15))
                        )
                    
                    VStack(spacing: 8) {
                        Text("Choose Your AI Coach")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text("Your AI coach will provide personalized motivation and guidance")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 20)
                
                // Personality Cards
                VStack(spacing: 16) {
                    ForEach(AICoachPersonality.allCases, id: \.self) { personality in
                        OnboardingPersonalityCard(
                            personality: personality,
                            isSelected: selectedPersonality == personality,
                            onTap: {
                                selectedPersonality = personality
                                onUpdate(personality)
                            },
                            onDetailTap: {
                                detailPersonality = personality
                                showingPersonalityDetail = true
                            }
                        )
                    }
                }
                .padding(.horizontal, 24)
                
                // Current Selection Preview
                CurrentCoachPreview(personality: selectedPersonality)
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
        .sheet(isPresented: $showingPersonalityDetail) {
            OnboardingPersonalityDetailView(personality: detailPersonality)
        }
    }
}

// MARK: - Onboarding Personality Card

private struct OnboardingPersonalityCard: View {
    let personality: AICoachPersonality
    let isSelected: Bool
    let onTap: () -> Void
    let onDetailTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(isSelected ? LinearGradient(gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]), startPoint: .topLeading, endPoint: .bottomTrailing) : LinearGradient(gradient: Gradient(colors: [Color(.systemGray6), Color(.systemGray6)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: personality.iconName)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    if isSelected {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.white)
                                    .background(
                                        Circle()
                                            .fill(.blue)
                                            .frame(width: 20, height: 20)
                                    )
                            }
                            Spacer()
                        }
                        .frame(width: 60, height: 60)
                        .offset(x: 8, y: -8)
                    }
                }
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(personality.displayName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(isSelected ? .white : .primary)
                        
                        Spacer()
                    }
                    
                    Text(personality.description)
                        .font(.subheadline)
                        .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                        .multilineTextAlignment(.leading)
                    
                    // Sample Message Preview
                    Text("\"\(personality.sampleMessage)\"")
                        .font(.caption)
                        .italic()
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .blue)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .padding(.top, 4)
                    
                    // Learn More Button
                    Button(action: onDetailTap) {
                        HStack(spacing: 4) {
                            Text("Learn more")
                                .font(.caption)
                                .fontWeight(.medium)
                            
                            Image(systemName: "info.circle")
                                .font(.caption)
                        }
                        .foregroundColor(isSelected ? .white.opacity(0.8) : .blue)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Spacer()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? .blue : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? .blue : .clear, lineWidth: 2)
                    )
                    .shadow(
                        color: isSelected ? .blue.opacity(0.3) : .black.opacity(0.05),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 2
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Current Coach Preview

private struct CurrentCoachPreview: View {
    let personality: AICoachPersonality
    @State private var animateMessage = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "message.badge")
                    .foregroundColor(.blue)
                
                Text("Your Coach Says")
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
            
            // Sample motivation messages
            VStack(spacing: 12) {
                MessagePreview(
                    title: "Welcome Message",
                    message: getWelcomeMessage(for: personality),
                    isAnimated: animateMessage
                )
                
                MessagePreview(
                    title: "Motivation",
                    message: getMotivationMessage(for: personality),
                    isAnimated: animateMessage
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).delay(0.5)) {
                animateMessage = true
            }
        }
        .onChange(of: personality) { oldValue, newValue in
            animateMessage = false
            withAnimation(.easeInOut(duration: 0.8).delay(0.3)) {
                animateMessage = true
            }
        }
    }
    
    private func getWelcomeMessage(for personality: AICoachPersonality) -> String {
        switch personality {
        case .supportive:
            return "Welcome to your fitness journey! I'm here to support and encourage you every step of the way. You've got this! 💪"
        case .drillSergeant:
            return "Listen up, recruit! We're going to transform you into a fitness machine. No excuses, only results! Time to get to work!"
        case .dataAnalyst:
            return "Greetings! I'll be analyzing your performance metrics to optimize your training efficiency. Let's make data-driven gains!"
        case .zenMaster:
            return "Welcome, grasshopper. Your fitness journey is a path of mindful movement and inner strength. Breathe and begin. 🧘‍♀️"
        }
    }
    
    private func getMotivationMessage(for personality: AICoachPersonality) -> String {
        switch personality {
        case .supportive:
            return "Every rep counts, and I believe in you! Remember, progress isn't always visible - trust the process."
        case .drillSergeant:
            return "Pain is temporary, but quitting lasts forever! Push through and show me what you're made of!"
        case .dataAnalyst:
            return "Based on your progress trends, you're 23% ahead of schedule. Maintain current trajectory for optimal results."
        case .zenMaster:
            return "Like a tree that bends in the wind, be flexible in your approach but rooted in your commitment."
        }
    }
}

// MARK: - Message Preview

private struct MessagePreview: View {
    let title: String
    let message: String
    let isAnimated: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "brain.head.profile")
                    .font(.title3)
                    .foregroundColor(.blue)
                    .padding(.top, 2)
                
                Text(message)
                    .font(.subheadline)
                    .multilineTextAlignment(.leading)
                    .opacity(isAnimated ? 1.0 : 0.0)
                    .animation(.easeInOut(duration: 0.8), value: isAnimated)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.blue.opacity(0.1))
            )
        }
    }
}

// MARK: - Onboarding Personality Detail View

private struct OnboardingPersonalityDetailView: View {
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
                    
                    // Coaching Style
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Coaching Style", systemImage: "message.badge")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(personality.messageStyle.capitalized)
                            .font(.subheadline)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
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
                            SampleMessageBubble(
                                title: "Workout Start",
                                message: personality.sampleMessage
                            )
                            
                            SampleMessageBubble(
                                title: "During Exercise",
                                message: getDuringExerciseMessage(for: personality)
                            )
                            
                            SampleMessageBubble(
                                title: "Workout Complete",
                                message: getCompletionMessage(for: personality)
                            )
                        }
                    }
                    
                    // Best For Section
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Best For", systemImage: "star.circle")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(getBestForDescription(for: personality))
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
    
    private func getDuringExerciseMessage(for personality: AICoachPersonality) -> String {
        switch personality {
        case .supportive:
            return "You're doing great! Focus on your form and keep that energy up!"
        case .drillSergeant:
            return "Come on! Give me three more! You're stronger than you think!"
        case .dataAnalyst:
            return "Maintaining consistent tempo. Heart rate optimal. Continue current pace."
        case .zenMaster:
            return "Feel the strength flowing through your body. Each movement with intention."
        }
    }
    
    private func getCompletionMessage(for personality: AICoachPersonality) -> String {
        switch personality {
        case .supportive:
            return "Amazing work today! You should be proud of what you accomplished!"
        case .drillSergeant:
            return "Outstanding performance, soldier! That's how champions are made!"
        case .dataAnalyst:
            return "Session complete. Performance metrics exceeded baseline by 12%. Excellent work."
        case .zenMaster:
            return "Well done. Your body and mind worked in harmony today. Rest and reflect."
        }
    }
    
    private func getBestForDescription(for personality: AICoachPersonality) -> String {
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

// MARK: - Sample Message Bubble

private struct SampleMessageBubble: View {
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
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.blue.opacity(0.1))
                )
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingAICoachView(
        currentPersonality: .supportive,
        onUpdate: { _ in },
        onContinue: {},
        onBack: {}
    )
}

#Preview("Detail View") {
    OnboardingPersonalityDetailView(personality: .supportive)
}
