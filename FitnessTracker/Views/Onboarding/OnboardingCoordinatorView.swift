import SwiftUI
import CoreData

/// Main coordinator view that manages the onboarding flow
struct OnboardingCoordinatorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(OnboardingService.self) private var onboardingService
    @State private var showingSkipAlert = false
    
    let onComplete: () -> Void
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(.systemBackground),
                        Color(.secondarySystemBackground).opacity(0.3)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Progress Bar
                    if onboardingService.onboardingState.currentStep != .welcome {
                        OnboardingProgressBar(
                            currentStep: onboardingService.onboardingState.currentStep,
                            totalSteps: OnboardingStep.allCases.count
                        )
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    }
                    
                    // Current Step View
                    currentStepView
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle()) // Prevent split view on iPad
        .alert("Skip Onboarding?", isPresented: $showingSkipAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Skip", role: .destructive) {
                onboardingService.skipOnboarding()
                onComplete()
            }
        } message: {
            Text("You can always set up your profile later in the settings.")
        }
    }
    
    // MARK: - Current Step View
    
    @ViewBuilder
    private var currentStepView: some View {
        switch onboardingService.onboardingState.currentStep {
        case .welcome:
            OnboardingWelcomeView {
                nextStep()
            }
            
        case .personalInfo:
            OnboardingPersonalInfoView(
                currentName: onboardingService.onboardingState.userName,
                currentAge: onboardingService.onboardingState.age,
                currentGender: onboardingService.onboardingState.gender,
                currentUnits: onboardingService.onboardingState.preferredUnits,
                onUpdate: { name, age, gender, units in
                    onboardingService.updateUserName(name)
                    onboardingService.updateAge(age)
                    onboardingService.updateGender(gender)
                    onboardingService.updatePreferredUnits(units)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .fitnessGoals:
            OnboardingGoalsView(
                currentGoals: onboardingService.onboardingState.selectedGoals,
                experienceLevel: onboardingService.onboardingState.experienceLevel,
                onUpdate: { goals in
                    onboardingService.updateGoals(goals)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .experienceLevel:
            OnboardingExperienceLevelView(
                currentLevel: onboardingService.onboardingState.experienceLevel,
                onUpdate: { level in
                    onboardingService.updateExperienceLevel(level)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .aiCoachSelection:
            OnboardingAICoachView(
                currentPersonality: onboardingService.onboardingState.aiCoachPersonality,
                onUpdate: { personality in
                    onboardingService.updateAICoachPersonality(personality)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .equipmentSelection:
            OnboardingEquipmentView(
                currentEquipment: onboardingService.onboardingState.availableEquipment,
                userGoals: onboardingService.onboardingState.selectedGoals,
                onUpdate: { equipment in
                    onboardingService.updateEquipment(equipment)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .preferences:
            OnboardingPreferencesView(
                currentDuration: onboardingService.onboardingState.preferredWorkoutDuration,
                currentFrequency: onboardingService.onboardingState.workoutFrequency,
                onUpdate: { duration, frequency in
                    onboardingService.updateWorkoutPreferences(duration: duration, frequency: frequency)
                },
                onContinue: {
                    nextStep()
                },
                onBack: {
                    previousStep()
                }
            )
            
        case .completion:
            OnboardingCompletionView(
                onboardingState: onboardingService.onboardingState,
                onComplete: {
                    try await onboardingService.completeOnboarding(context: viewContext)
                    await MainActor.run {
                        onComplete()
                    }
                },
                onBack: {
                    previousStep()
                }
            )
        }
    }
    
    // MARK: - Navigation Methods
    
    private func nextStep() {
        withAnimation(.easeInOut(duration: 0.3)) {
            if onboardingService.canProceedToNextStep() {
                onboardingService.nextStep()
            }
        }
    }
    
    private func previousStep() {
        withAnimation(.easeInOut(duration: 0.3)) {
            onboardingService.previousStep()
        }
    }
}

// MARK: - Progress Bar

private struct OnboardingProgressBar: View {
    let currentStep: OnboardingStep
    let totalSteps: Int
    
    private var progress: Double {
        return currentStep.progress
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Step indicator
            HStack {
                Text(currentStep.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(currentStep.rawValue + 1) of \(totalSteps)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * progress, height: 6)
                        .cornerRadius(3)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 6)
            
            // Step description
            Text(currentStep.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Skip Button Overlay

private struct SkipButtonOverlay: View {
    let onSkip: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                
                Button("Skip") {
                    onSkip()
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color(.secondarySystemBackground))
                        .opacity(0.8)
                )
            }
            
            Spacer()
        }
        .padding(.top, 8)
        .padding(.trailing, 24)
    }
}

// MARK: - Preview

#Preview {
    OnboardingCoordinatorView {
        print("Onboarding completed")
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
