import SwiftUI

/// Component for displaying AI coach motivational messages
struct AIMotivationalMessageView: View {
    let message: String
    let personality: AICoachPersonality
    let messageType: MotivationalMessageType
    @State private var isVisible = false
    @State private var showingFullMessage = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Coach Header
            HStack(spacing: 12) {
                CoachAvatarView(personality: personality, size: 40)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(personality.displayName)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(messageTypeDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: { showingFullMessage = true }) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            
            // Message Content
            MessageBubbleView(
                message: message,
                personality: personality,
                isCompact: true
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(personalityColor.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(personalityColor.opacity(0.3), lineWidth: 1)
                )
        )
        .scaleEffect(isVisible ? 1.0 : 0.95)
        .opacity(isVisible ? 1.0 : 0.0)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: isVisible)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                isVisible = true
            }
        }
        .sheet(isPresented: $showingFullMessage) {
            FullMessageView(
                message: message,
                personality: personality,
                messageType: messageType
            )
        }
    }
    
    private var messageTypeDescription: String {
        switch messageType {
        case .workoutStart:
            return "Ready to begin"
        case .exerciseEncouragement:
            return "Keep going!"
        case .restPeriod:
            return "Rest time"
        case .workoutCompletion:
            return "Workout complete"
        case .progressCelebration:
            return "Great progress!"
        case .motivationalPush:
            return "Push yourself"
        case .recoveryReminder:
            return "Recovery advice"
        }
    }
    
    private var personalityColor: Color {
        switch personality {
        case .supportive:
            return .green
        case .drillSergeant:
            return .red
        case .dataAnalyst:
            return .blue
        case .zenMaster:
            return .purple
        }
    }
}

// MARK: - Coach Avatar View

struct CoachAvatarView: View {
    let personality: AICoachPersonality
    let size: CGFloat
    
    var body: some View {
        ZStack {
            Circle()
                .fill(personalityGradient)
                .frame(width: size, height: size)
            
            Image(systemName: personality.iconName)
                .font(.system(size: size * 0.5))
                .foregroundColor(.white)
        }
        .shadow(color: personalityColor.opacity(0.3), radius: 4, x: 0, y: 2)
    }
    
    private var personalityColor: Color {
        switch personality {
        case .supportive:
            return .green
        case .drillSergeant:
            return .red
        case .dataAnalyst:
            return .blue
        case .zenMaster:
            return .purple
        }
    }
    
    private var personalityGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [personalityColor, personalityColor.opacity(0.8)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Message Bubble View

private struct MessageBubbleView: View {
    let message: String
    let personality: AICoachPersonality
    let isCompact: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message)
                .font(isCompact ? .subheadline : .body)
                .lineLimit(isCompact ? 3 : nil)
                .fixedSize(horizontal: false, vertical: true)
            
            if !isCompact {
                HStack {
                    Spacer()
                    Text("- \(personality.displayName)")
                        .font(.caption)
                        .italic()
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - Full Message View

private struct FullMessageView: View {
    let message: String
    let personality: AICoachPersonality
    let messageType: MotivationalMessageType
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Coach Avatar Large
                    CoachAvatarView(personality: personality, size: 100)
                        .padding(.top, 20)
                    
                    // Message Type Badge
                    Text(messageTypeTitle)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(personalityColor)
                        )
                    
                    // Full Message
                    MessageBubbleView(
                        message: message,
                        personality: personality,
                        isCompact: false
                    )
                    .padding(.horizontal, 20)
                    
                    // Personality Info
                    VStack(spacing: 12) {
                        Text("About \(personality.displayName)")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(personality.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
                .padding(.bottom, 40)
            }
            .navigationTitle("Coach Message")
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
    
    private var messageTypeTitle: String {
        switch messageType {
        case .workoutStart:
            return "WORKOUT START"
        case .exerciseEncouragement:
            return "ENCOURAGEMENT"
        case .restPeriod:
            return "REST PERIOD"
        case .workoutCompletion:
            return "WORKOUT COMPLETE"
        case .progressCelebration:
            return "PROGRESS CELEBRATION"
        case .motivationalPush:
            return "MOTIVATIONAL PUSH"
        case .recoveryReminder:
            return "RECOVERY REMINDER"
        }
    }
    
    private var personalityColor: Color {
        switch personality {
        case .supportive:
            return .green
        case .drillSergeant:
            return .red
        case .dataAnalyst:
            return .blue
        case .zenMaster:
            return .purple
        }
    }
}

// MARK: - Floating Message Banner

struct FloatingMessageBanner: View {
    let message: String
    let personality: AICoachPersonality
    let messageType: MotivationalMessageType
    @Binding var isShowing: Bool
    
    var body: some View {
        VStack {
            if isShowing {
                AIMotivationalMessageView(
                    message: message,
                    personality: personality,
                    messageType: messageType
                )
                .padding(.horizontal, 20)
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .move(edge: .top).combined(with: .opacity)
                ))
            }
            
            Spacer()
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isShowing)
    }
}

// MARK: - Quick Message Toast

struct QuickMessageToast: View {
    let message: String
    let personality: AICoachPersonality
    @Binding var isShowing: Bool
    
    var body: some View {
        if isShowing {
            HStack(spacing: 12) {
                CoachAvatarView(personality: personality, size: 30)
                
                Text(message)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(2)
                
                Spacer()
                
                Button(action: { isShowing = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            .transition(.asymmetric(
                insertion: .move(edge: .bottom).combined(with: .opacity),
                removal: .move(edge: .bottom).combined(with: .opacity)
            ))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    withAnimation {
                        isShowing = false
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        AIMotivationalMessageView(
            message: "Great job on your last workout! You're making amazing progress. Keep it up!",
            personality: .supportive,
            messageType: .progressCelebration
        )
        
        AIMotivationalMessageView(
            message: "No excuses! You've got this workout ahead of you. Time to show what you're made of!",
            personality: .drillSergeant,
            messageType: .workoutStart
        )
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}

#Preview("Toast") {
    VStack {
        Spacer()
        
        QuickMessageToast(
            message: "Rest complete! Time for your next set.",
            personality: .supportive,
            isShowing: .constant(true)
        )
        .padding(.bottom, 100)
    }
    .background(Color(.systemGroupedBackground))
}
