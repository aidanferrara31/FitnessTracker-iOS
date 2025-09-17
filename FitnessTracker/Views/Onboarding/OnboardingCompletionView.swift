import SwiftUI
import CoreData

/// Completion view for onboarding
struct OnboardingCompletionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var animateSuccess = false
    @State private var animateContent = false
    @State private var isCompleting = false
    @State private var showingError = false
    @State private var errorMessage = ""
    
    let onboardingState: OnboardingState
    let onComplete: () async throws -> Void
    let onBack: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                // Success Animation
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [.green, .green.opacity(0.8)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 120, height: 120)
                            .scaleEffect(animateSuccess ? 1.0 : 0.3)
                            .opacity(animateSuccess ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateSuccess)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 50, weight: .bold))
                            .foregroundColor(.white)
                            .scaleEffect(animateSuccess ? 1.0 : 0.3)
                            .opacity(animateSuccess ? 1.0 : 0.0)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.5), value: animateSuccess)
                    }
                    
                    VStack(spacing: 8) {
                        Text("You're All Set!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .opacity(animateContent ? 1.0 : 0.0)
                            .animation(.easeInOut(duration: 0.6).delay(0.8), value: animateContent)
                        
                        Text("Welcome to your personalized fitness journey, \(onboardingState.userName)!")
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .opacity(animateContent ? 1.0 : 0.0)
                            .animation(.easeInOut(duration: 0.6).delay(1.0), value: animateContent)
                    }
                }
                .padding(.top, 40)
                
                // Summary Cards
                VStack(spacing: 20) {
                    SummaryCard(
                        icon: "target",
                        title: "Your Goals",
                        content: onboardingState.selectedGoals.map { $0.displayName }.joined(separator: ", "),
                        color: .blue
                    )
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 30)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(1.2), value: animateContent)
                    
                    SummaryCard(
                        icon: "chart.line.uptrend.xyaxis",
                        title: "Experience Level",
                        content: onboardingState.experienceLevel.displayName,
                        color: .orange
                    )
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 30)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(1.4), value: animateContent)
                    
                    SummaryCard(
                        icon: "brain.head.profile",
                        title: "AI Coach",
                        content: onboardingState.aiCoachPersonality.displayName,
                        color: .purple
                    )
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 30)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(1.6), value: animateContent)
                    
                    SummaryCard(
                        icon: "clock.fill",
                        title: "Workout Plan",
                        content: "\(onboardingState.workoutFrequency)x per week, \(onboardingState.preferredWorkoutDuration) minutes each",
                        color: .green
                    )
                    .opacity(animateContent ? 1.0 : 0.0)
                    .offset(y: animateContent ? 0 : 30)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(1.8), value: animateContent)
                    
                    if !onboardingState.availableEquipment.isEmpty {
                        SummaryCard(
                            icon: "dumbbell.fill",
                            title: "Equipment",
                            content: onboardingState.availableEquipment.prefix(3).joined(separator: ", ") + 
                                   (onboardingState.availableEquipment.count > 3 ? " +\(onboardingState.availableEquipment.count - 3) more" : ""),
                            color: .red
                        )
                        .opacity(animateContent ? 1.0 : 0.0)
                        .offset(y: animateContent ? 0 : 30)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(2.0), value: animateContent)
                    }
                }
                .padding(.horizontal, 24)
                
                // What's Next Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        
                        Text("What's Next?")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Spacer()
                    }
                    
                    VStack(spacing: 12) {
                        NextStepItem(
                            icon: "house.fill",
                            title: "Explore Your Dashboard",
                            description: "See your personalized home screen with workout suggestions"
                        )
                        
                        NextStepItem(
                            icon: "dumbbell.fill",
                            title: "Create Your First Routine",
                            description: "Build a custom workout routine tailored to your goals"
                        )
                        
                        NextStepItem(
                            icon: "play.circle.fill",
                            title: "Start Your First Workout",
                            description: "Begin your fitness journey with AI-guided sessions"
                        )
                        
                        NextStepItem(
                            icon: "chart.bar.fill",
                            title: "Track Your Progress",
                            description: "Monitor your achievements and celebrate milestones"
                        )
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemBackground))
                )
                .padding(.horizontal, 24)
                .opacity(animateContent ? 1.0 : 0.0)
                .offset(y: animateContent ? 0 : 30)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(2.2), value: animateContent)
                
                // Action Buttons
                VStack(spacing: 16) {
                    Button(action: completeOnboarding) {
                        HStack(spacing: 12) {
                            if isCompleting {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Start My Fitness Journey")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Image(systemName: "arrow.right")
                                    .font(.headline)
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isCompleting)
                    
                    Button(action: onBack) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                            Text("Back to Preferences")
                        }
                        .foregroundColor(.blue)
                        .frame(height: 44)
                    }
                    .disabled(isCompleting)
                }
                .padding(.horizontal, 24)
                .opacity(animateContent ? 1.0 : 0.0)
                .animation(.easeInOut(duration: 0.6).delay(2.4), value: animateContent)
                
                Spacer(minLength: 40)
            }
        }
        .onAppear {
            animateSuccess = true
            animateContent = true
        }
        .alert("Setup Error", isPresented: $showingError) {
            Button("OK") {
                showingError = false
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Helper Methods
    
    private func completeOnboarding() {
        Task {
            isCompleting = true
            
            do {
                try await onComplete()
            } catch {
                errorMessage = "There was an error setting up your profile. Please try again."
                showingError = true
                isCompleting = false
            }
        }
    }
}

// MARK: - Summary Card

private struct SummaryCard: View {
    let icon: String
    let title: String
    let content: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text(content)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Next Step Item

private struct NextStepItem: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Preview

#Preview {
    let sampleState = OnboardingState()
    var state = sampleState
    state.userName = "Alex"
    state.selectedGoals = [.gainMuscle, .increaseStrength]
    state.experienceLevel = .intermediate
    state.aiCoachPersonality = .supportive
    state.availableEquipment = ["Dumbbells", "Barbell", "Yoga Mat"]
    state.workoutFrequency = 4
    state.preferredWorkoutDuration = 45
    
    return OnboardingCompletionView(
        onboardingState: state,
        onComplete: {
            // Mock completion
            try await Task.sleep(nanoseconds: 2_000_000_000)
        },
        onBack: {}
    )
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
