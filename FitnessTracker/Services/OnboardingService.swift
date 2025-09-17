import Foundation
import CoreData
import SwiftUI

/// Service for managing the user onboarding process
@MainActor
@Observable
public class OnboardingService {
    
    // MARK: - Properties
    
    /// Shared instance for global access
    static let shared = OnboardingService()
    
    /// Current onboarding state
    private(set) var onboardingState = OnboardingState()
    
    /// Whether onboarding is currently active
    private(set) var isOnboardingActive = false
    
    /// UserDefaults key for storing onboarding completion status
    private let onboardingCompletedKey = "OnboardingCompleted"
    
    /// UserDefaults key for storing onboarding state
    private let onboardingStateKey = "OnboardingState"
    
    // MARK: - Initialization
    
    private init() {
        loadOnboardingState()
    }
    
    // MARK: - Public Methods
    
    /// Check if onboarding should be shown
    /// - Returns: True if onboarding needs to be shown
    public func shouldShowOnboarding() -> Bool {
        return !UserDefaults.standard.bool(forKey: onboardingCompletedKey)
    }
    
    /// Start the onboarding process
    public func startOnboarding() {
        onboardingState = OnboardingState()
        isOnboardingActive = true
        saveOnboardingState()
    }
    
    /// Move to the next step in onboarding
    /// - Returns: True if successfully moved to next step, false if at end
    @discardableResult
    public func nextStep() -> Bool {
        guard let nextStep = onboardingState.currentStep.nextStep else {
            return false
        }
        
        onboardingState.currentStep = nextStep
        saveOnboardingState()
        return true
    }
    
    /// Move to the previous step in onboarding
    /// - Returns: True if successfully moved to previous step, false if at beginning
    @discardableResult
    public func previousStep() -> Bool {
        guard let previousStep = onboardingState.currentStep.previousStep else {
            return false
        }
        
        onboardingState.currentStep = previousStep
        saveOnboardingState()
        return true
    }
    
    /// Jump to a specific onboarding step
    /// - Parameter step: The step to jump to
    public func goToStep(_ step: OnboardingStep) {
        onboardingState.currentStep = step
        saveOnboardingState()
    }
    
    /// Update user's name
    /// - Parameter name: User's name
    public func updateUserName(_ name: String) {
        onboardingState.userName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        saveOnboardingState()
    }
    
    /// Update user's age
    /// - Parameter age: User's age
    public func updateAge(_ age: Int?) {
        onboardingState.age = age
        saveOnboardingState()
    }
    
    /// Update user's gender
    /// - Parameter gender: User's gender
    public func updateGender(_ gender: Gender?) {
        onboardingState.gender = gender
        saveOnboardingState()
    }
    
    /// Update selected fitness goals
    /// - Parameter goals: Array of selected goals
    public func updateGoals(_ goals: [UserGoal]) {
        onboardingState.selectedGoals = goals
        saveOnboardingState()
    }
    
    /// Add a fitness goal
    /// - Parameter goal: Goal to add
    public func addGoal(_ goal: UserGoal) {
        if !onboardingState.selectedGoals.contains(goal) {
            onboardingState.selectedGoals.append(goal)
            saveOnboardingState()
        }
    }
    
    /// Remove a fitness goal
    /// - Parameter goal: Goal to remove
    public func removeGoal(_ goal: UserGoal) {
        onboardingState.selectedGoals.removeAll { $0 == goal }
        saveOnboardingState()
    }
    
    /// Update experience level
    /// - Parameter level: Experience level
    public func updateExperienceLevel(_ level: DifficultyLevel) {
        onboardingState.experienceLevel = level
        saveOnboardingState()
    }
    
    /// Update AI coach personality
    /// - Parameter personality: AI coach personality
    public func updateAICoachPersonality(_ personality: AICoachPersonality) {
        onboardingState.aiCoachPersonality = personality
        saveOnboardingState()
    }
    
    /// Update preferred units
    /// - Parameter units: Unit system
    public func updatePreferredUnits(_ units: UnitSystem) {
        onboardingState.preferredUnits = units
        saveOnboardingState()
    }
    
    /// Update available equipment
    /// - Parameter equipment: Array of equipment names
    public func updateEquipment(_ equipment: [String]) {
        onboardingState.availableEquipment = equipment
        saveOnboardingState()
    }
    
    /// Add equipment
    /// - Parameter equipmentName: Name of equipment to add
    public func addEquipment(_ equipmentName: String) {
        if !onboardingState.availableEquipment.contains(equipmentName) {
            onboardingState.availableEquipment.append(equipmentName)
            saveOnboardingState()
        }
    }
    
    /// Remove equipment
    /// - Parameter equipmentName: Name of equipment to remove
    public func removeEquipment(_ equipmentName: String) {
        onboardingState.availableEquipment.removeAll { $0 == equipmentName }
        saveOnboardingState()
    }
    
    /// Update workout preferences
    /// - Parameters:
    ///   - duration: Preferred workout duration in minutes
    ///   - frequency: Workout frequency per week
    public func updateWorkoutPreferences(duration: Int, frequency: Int) {
        onboardingState.preferredWorkoutDuration = max(10, min(120, duration))
        onboardingState.workoutFrequency = max(1, min(7, frequency))
        saveOnboardingState()
    }
    
    /// Complete the onboarding process and save to Core Data
    /// - Parameter context: Core Data context
    public func completeOnboarding(context: NSManagedObjectContext) async throws {
        onboardingState.isCompleted = true
        onboardingState.completedAt = Date()
        
        // Create or update user in Core Data
        try await saveUserToDatabase(context: context)
        
        // Mark onboarding as completed in UserDefaults
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        
        // Clear onboarding state
        UserDefaults.standard.removeObject(forKey: onboardingStateKey)
        
        // Update service state
        isOnboardingActive = false
        
        print("Onboarding completed successfully for user: \(onboardingState.userName)")
    }
    
    /// Skip onboarding (for development/testing)
    public func skipOnboarding() {
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        isOnboardingActive = false
    }
    
    /// Reset onboarding (for development/testing)
    public func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: onboardingCompletedKey)
        UserDefaults.standard.removeObject(forKey: onboardingStateKey)
        onboardingState = OnboardingState()
        isOnboardingActive = false
    }
    
    /// Check if current step is valid for progression
    /// - Returns: True if user can proceed to next step
    public func canProceedToNextStep() -> Bool {
        switch onboardingState.currentStep {
        case .welcome:
            return true
            
        case .personalInfo:
            return !onboardingState.userName.isEmpty
            
        case .fitnessGoals:
            return !onboardingState.selectedGoals.isEmpty
            
        case .experienceLevel:
            return true // Always has a default value
            
        case .aiCoachSelection:
            return true // Always has a default value
            
        case .equipmentSelection:
            return true // Can proceed even with no equipment selected
            
        case .preferences:
            return true // Has default values
            
        case .completion:
            return false // Can't proceed beyond completion
        }
    }
    
    /// Get progress percentage for current onboarding state
    /// - Returns: Progress as a value between 0.0 and 1.0
    public func getProgress() -> Double {
        return onboardingState.currentStep.progress
    }
    
    // MARK: - Private Methods
    
    /// Load onboarding state from UserDefaults
    private func loadOnboardingState() {
        if let data = UserDefaults.standard.data(forKey: onboardingStateKey),
           let state = try? JSONDecoder().decode(OnboardingState.self, from: data) {
            onboardingState = state
            isOnboardingActive = !state.isCompleted
        }
    }
    
    /// Save onboarding state to UserDefaults
    private func saveOnboardingState() {
        if let data = try? JSONEncoder().encode(onboardingState) {
            UserDefaults.standard.set(data, forKey: onboardingStateKey)
        }
    }
    
    /// Save user data to Core Data
    private func saveUserToDatabase(context: NSManagedObjectContext) async throws {
        try await context.perform {
            // Fetch or create user
            let user = self.fetchOrCreateUser(context: context)
            
            // Update user properties
            user.name = self.onboardingState.userName
            user.age = self.onboardingState.age as NSNumber?
            user.gender = self.onboardingState.gender?.rawValue
            user.aiCoachPersonality = self.onboardingState.aiCoachPersonality.rawValue
            user.experienceLevel = self.onboardingState.experienceLevel.rawValue
            user.preferredUnits = self.onboardingState.preferredUnits.rawValue
            user.goals = self.onboardingState.selectedGoals.map { $0.rawValue }
            user.availableEquipment = self.onboardingState.availableEquipment
            user.preferredWorkoutDuration = Int32(self.onboardingState.preferredWorkoutDuration)
            user.workoutFrequency = Int32(self.onboardingState.workoutFrequency)
            user.hasCompletedOnboarding = true
            user.updatedAt = Date()
            
            // Save context
            try context.save()
        }
    }
    
    /// Fetch existing user or create new one
    private func fetchOrCreateUser(context: NSManagedObjectContext) -> User {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.fetchLimit = 1
        
        do {
            let users = try context.fetch(request)
            if let user = users.first {
                return user
            }
        } catch {
            print("Error fetching user: \(error)")
        }
        
        // Create new user
        let user = User(context: context)
        user.id = UUID()
        user.createdAt = Date()
        return user
    }
}

// MARK: - Extensions

extension OnboardingService {
    /// Get suggested goals based on user's experience level
    /// - Returns: Array of suggested goals
    public func getSuggestedGoals() -> [UserGoal] {
        switch onboardingState.experienceLevel {
        case .beginner:
            return [.generalFitness, .loseWeight, .improveEndurance, .stressRelief]
        case .intermediate:
            return [.gainMuscle, .increaseStrength, .improveEndurance, .bodyRecomposition]
        case .advanced:
            return [.increaseStrength, .gainMuscle, .athleticPerformance, .bodyRecomposition]
        case .expert:
            return [.athleticPerformance, .increaseStrength, .gainMuscle, .improveFlexibility]
        }
    }
    
    /// Get equipment recommendations based on goals and experience
    /// - Returns: Array of recommended equipment
    public func getRecommendedEquipment() -> [EquipmentOption] {
        var recommendations: [EquipmentOption] = []
        
        // Always recommend bodyweight
        recommendations.append(contentsOf: PredefinedEquipment.equipmentByCategory(.bodyweight))
        
        // Add based on goals
        if onboardingState.selectedGoals.contains(.gainMuscle) || 
           onboardingState.selectedGoals.contains(.increaseStrength) {
            recommendations.append(contentsOf: [
                EquipmentOption(name: "Dumbbells", iconName: "dumbbell.fill", category: .free_weights),
                EquipmentOption(name: "Barbell", iconName: "barbell", category: .free_weights)
            ])
        }
        
        if onboardingState.selectedGoals.contains(.loseWeight) ||
           onboardingState.selectedGoals.contains(.improveEndurance) {
            recommendations.append(contentsOf: PredefinedEquipment.equipmentByCategory(.cardio).prefix(2))
        }
        
        if onboardingState.selectedGoals.contains(.improveFlexibility) ||
           onboardingState.selectedGoals.contains(.stressRelief) {
            recommendations.append(contentsOf: [
                EquipmentOption(name: "Yoga Mat", iconName: "rectangle", category: .accessories)
            ])
        }
        
        return Array(Set(recommendations)) // Remove duplicates
    }
}
