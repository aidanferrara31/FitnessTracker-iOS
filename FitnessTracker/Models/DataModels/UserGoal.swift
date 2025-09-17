import Foundation
import SwiftUI

/// Enum representing different fitness goals users can set
public enum UserGoal: String, CaseIterable, Codable {
    case loseWeight = "lose_weight"
    case gainMuscle = "gain_muscle"
    case improveEndurance = "improve_endurance"
    case increaseStrength = "increase_strength"
    case improveFlexibility = "improve_flexibility"
    case generalFitness = "general_fitness"
    case athleticPerformance = "athletic_performance"
    case rehabilitation = "rehabilitation"
    case stressRelief = "stress_relief"
    case bodyRecomposition = "body_recomposition"
    
    /// Display name for the goal
    public var displayName: String {
        switch self {
        case .loseWeight:
            return "Lose Weight"
        case .gainMuscle:
            return "Gain Muscle"
        case .improveEndurance:
            return "Improve Endurance"
        case .increaseStrength:
            return "Increase Strength"
        case .improveFlexibility:
            return "Improve Flexibility"
        case .generalFitness:
            return "General Fitness"
        case .athleticPerformance:
            return "Athletic Performance"
        case .rehabilitation:
            return "Rehabilitation"
        case .stressRelief:
            return "Stress Relief"
        case .bodyRecomposition:
            return "Body Recomposition"
        }
    }
    
    /// Description of the goal
    public var description: String {
        switch self {
        case .loseWeight:
            return "Focus on cardio and calorie-burning exercises to reduce body fat"
        case .gainMuscle:
            return "Build muscle mass through strength training and progressive overload"
        case .improveEndurance:
            return "Enhance cardiovascular health and stamina for longer activities"
        case .increaseStrength:
            return "Develop maximum strength and power through heavy lifting"
        case .improveFlexibility:
            return "Increase range of motion and mobility through stretching and yoga"
        case .generalFitness:
            return "Maintain overall health and fitness with balanced workouts"
        case .athleticPerformance:
            return "Optimize performance for specific sports or athletic activities"
        case .rehabilitation:
            return "Recover from injury and restore movement patterns safely"
        case .stressRelief:
            return "Use exercise as a tool for mental health and stress management"
        case .bodyRecomposition:
            return "Simultaneously lose fat and gain muscle for improved body composition"
        }
    }
    
    /// Icon name for the goal
    public var iconName: String {
        switch self {
        case .loseWeight:
            return "scalemass.fill"
        case .gainMuscle:
            return "figure.strengthtraining.traditional"
        case .improveEndurance:
            return "heart.fill"
        case .increaseStrength:
            return "dumbbell.fill"
        case .improveFlexibility:
            return "figure.yoga"
        case .generalFitness:
            return "figure.walk"
        case .athleticPerformance:
            return "trophy.fill"
        case .rehabilitation:
            return "cross.case.fill"
        case .stressRelief:
            return "brain.head.profile"
        case .bodyRecomposition:
            return "arrow.up.arrow.down"
        }
    }
    
    /// Color associated with the goal
    public var color: Color {
        switch self {
        case .loseWeight:
            return .orange
        case .gainMuscle:
            return .red
        case .improveEndurance:
            return .blue
        case .increaseStrength:
            return .purple
        case .improveFlexibility:
            return .green
        case .generalFitness:
            return .blue
        case .athleticPerformance:
            return .yellow
        case .rehabilitation:
            return .mint
        case .stressRelief:
            return .indigo
        case .bodyRecomposition:
            return .pink
        }
    }
    
    /// Primary exercise types recommended for this goal
    public var recommendedExerciseTypes: [ExerciseType] {
        switch self {
        case .loseWeight:
            return [.cardio, .strength]
        case .gainMuscle:
            return [.strength]
        case .improveEndurance:
            return [.cardio, .endurance]
        case .increaseStrength:
            return [.strength, .power]
        case .improveFlexibility:
            return [.flexibility]
        case .generalFitness:
            return [.strength, .cardio, .flexibility]
        case .athleticPerformance:
            return [.plyometric, .power]
        case .rehabilitation:
            return [.flexibility, .balance]
        case .stressRelief:
            return [.cardio, .flexibility]
        case .bodyRecomposition:
            return [.strength, .cardio]
        }
    }
    
    /// Suggested workout frequency per week
    public var recommendedFrequency: Int {
        switch self {
        case .loseWeight:
            return 5
        case .gainMuscle:
            return 4
        case .improveEndurance:
            return 5
        case .increaseStrength:
            return 4
        case .improveFlexibility:
            return 6
        case .generalFitness:
            return 3
        case .athleticPerformance:
            return 5
        case .rehabilitation:
            return 3
        case .stressRelief:
            return 4
        case .bodyRecomposition:
            return 5
        }
    }
}
