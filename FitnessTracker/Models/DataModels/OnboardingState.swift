import Foundation
import SwiftUI

/// Represents the current state of the onboarding process
public struct OnboardingState: Codable {
    /// Whether the user has completed onboarding
    public var isCompleted: Bool
    
    /// Current step in the onboarding process
    public var currentStep: OnboardingStep
    
    /// User's name
    public var userName: String
    
    /// Selected fitness goals
    public var selectedGoals: [UserGoal]
    
    /// Selected experience level
    public var experienceLevel: DifficultyLevel
    
    /// Selected AI coach personality
    public var aiCoachPersonality: AICoachPersonality
    
    /// User's preferred units (metric/imperial)
    public var preferredUnits: UnitSystem
    
    /// User's age (optional)
    public var age: Int?
    
    /// User's gender (optional)
    public var gender: Gender?
    
    /// Available equipment
    public var availableEquipment: [String]
    
    /// Preferred workout duration in minutes
    public var preferredWorkoutDuration: Int
    
    /// Days per week user wants to workout
    public var workoutFrequency: Int
    
    /// Timestamp when onboarding was started
    public var startedAt: Date
    
    /// Timestamp when onboarding was completed
    public var completedAt: Date?
    
    public init() {
        self.isCompleted = false
        self.currentStep = .welcome
        self.userName = ""
        self.selectedGoals = []
        self.experienceLevel = .beginner
        self.aiCoachPersonality = .supportive
        self.preferredUnits = .metric
        self.age = nil
        self.gender = nil
        self.availableEquipment = []
        self.preferredWorkoutDuration = 30
        self.workoutFrequency = 3
        self.startedAt = Date()
        self.completedAt = nil
    }
}

/// Enum representing the steps in the onboarding process
public enum OnboardingStep: Int, CaseIterable, Codable {
    case welcome = 0
    case personalInfo = 1
    case fitnessGoals = 2
    case experienceLevel = 3
    case aiCoachSelection = 4
    case equipmentSelection = 5
    case preferences = 6
    case completion = 7
    
    /// Display name for the step
    public var displayName: String {
        switch self {
        case .welcome:
            return "Welcome"
        case .personalInfo:
            return "Personal Info"
        case .fitnessGoals:
            return "Fitness Goals"
        case .experienceLevel:
            return "Experience Level"
        case .aiCoachSelection:
            return "AI Coach"
        case .equipmentSelection:
            return "Equipment"
        case .preferences:
            return "Preferences"
        case .completion:
            return "Complete"
        }
    }
    
    /// Description for the step
    public var description: String {
        switch self {
        case .welcome:
            return "Welcome to FitnessTracker"
        case .personalInfo:
            return "Tell us about yourself"
        case .fitnessGoals:
            return "What are your fitness goals?"
        case .experienceLevel:
            return "What's your fitness experience?"
        case .aiCoachSelection:
            return "Choose your AI coach"
        case .equipmentSelection:
            return "What equipment do you have?"
        case .preferences:
            return "Set your preferences"
        case .completion:
            return "You're all set!"
        }
    }
    
    /// Icon for the step
    public var iconName: String {
        switch self {
        case .welcome:
            return "hand.wave.fill"
        case .personalInfo:
            return "person.fill"
        case .fitnessGoals:
            return "target"
        case .experienceLevel:
            return "chart.line.uptrend.xyaxis"
        case .aiCoachSelection:
            return "brain.head.profile"
        case .equipmentSelection:
            return "dumbbell.fill"
        case .preferences:
            return "gearshape.fill"
        case .completion:
            return "checkmark.circle.fill"
        }
    }
    
    /// Next step in the sequence
    public var nextStep: OnboardingStep? {
        let nextRawValue = self.rawValue + 1
        return OnboardingStep(rawValue: nextRawValue)
    }
    
    /// Previous step in the sequence
    public var previousStep: OnboardingStep? {
        let previousRawValue = self.rawValue - 1
        return OnboardingStep(rawValue: previousRawValue)
    }
    
    /// Progress percentage (0.0 to 1.0)
    public var progress: Double {
        return Double(rawValue) / Double(OnboardingStep.allCases.count - 1)
    }
}

/// Enum for unit system preference
public enum UnitSystem: String, CaseIterable, Codable {
    case metric = "metric"
    case imperial = "imperial"
    
    public var displayName: String {
        switch self {
        case .metric:
            return "Metric (kg, cm)"
        case .imperial:
            return "Imperial (lbs, ft/in)"
        }
    }
    
    public var weightUnit: String {
        switch self {
        case .metric:
            return "kg"
        case .imperial:
            return "lbs"
        }
    }
    
    public var heightUnit: String {
        switch self {
        case .metric:
            return "cm"
        case .imperial:
            return "ft/in"
        }
    }
}

/// Enum for user gender (optional)
public enum Gender: String, CaseIterable, Codable {
    case male = "male"
    case female = "female"
    case nonBinary = "non_binary"
    case preferNotToSay = "prefer_not_to_say"
    
    public var displayName: String {
        switch self {
        case .male:
            return "Male"
        case .female:
            return "Female"
        case .nonBinary:
            return "Non-binary"
        case .preferNotToSay:
            return "Prefer not to say"
        }
    }
}

/// Common gym equipment options
public struct EquipmentOption: Codable, Identifiable, Hashable {
    public let id = UUID()
    public let name: String
    public let iconName: String
    public let category: EquipmentCategory
    
    public init(name: String, iconName: String, category: EquipmentCategory) {
        self.name = name
        self.iconName = iconName
        self.category = category
    }
}

/// Categories for equipment organization
public enum EquipmentCategory: String, CaseIterable, Codable {
    case bodyweight = "bodyweight"
    case free_weights = "free_weights"
    case machines = "machines"
    case cardio = "cardio"
    case functional = "functional"
    case accessories = "accessories"
    case specialty = "specialty"
    
    public var displayName: String {
        switch self {
        case .bodyweight:
            return "Bodyweight"
        case .free_weights:
            return "Free Weights"
        case .machines:
            return "Machines"
        case .cardio:
            return "Cardio Equipment"
        case .functional:
            return "Functional Training"
        case .accessories:
            return "Accessories"
        case .specialty:
            return "Specialty Equipment"
        }
    }
    
    public var iconName: String {
        switch self {
        case .bodyweight:
            return "figure.walk"
        case .free_weights:
            return "dumbbell.fill"
        case .machines:
            return "gear"
        case .cardio:
            return "heart.fill"
        case .functional:
            return "figure.mixed.cardio"
        case .accessories:
            return "wrench.and.screwdriver"
        case .specialty:
            return "star.fill"
        }
    }
}

/// Predefined equipment options
public struct PredefinedEquipment {
    public static let allEquipment: [EquipmentOption] = [
        // Bodyweight
        EquipmentOption(name: "No Equipment (Bodyweight)", iconName: "figure.walk", category: .bodyweight),
        
        // Free Weights
        EquipmentOption(name: "Dumbbells", iconName: "dumbbell.fill", category: .free_weights),
        EquipmentOption(name: "Barbell", iconName: "barbell", category: .free_weights),
        EquipmentOption(name: "Kettlebell", iconName: "kettlebell", category: .free_weights),
        EquipmentOption(name: "Medicine Ball", iconName: "circle.fill", category: .free_weights),
        EquipmentOption(name: "Weight Plates", iconName: "circle.dashed", category: .free_weights),
        EquipmentOption(name: "EZ-Curl Bar", iconName: "minus.curve", category: .free_weights),
        EquipmentOption(name: "Olympic Plates", iconName: "record.circle", category: .free_weights),
        
        // Machines
        EquipmentOption(name: "Cable Machine", iconName: "cable.connector", category: .machines),
        EquipmentOption(name: "Leg Press Machine", iconName: "figure.strengthtraining.traditional", category: .machines),
        EquipmentOption(name: "Leg Extension Machine", iconName: "figure.seated.side", category: .machines),
        EquipmentOption(name: "Leg Curl Machine", iconName: "figure.strengthtraining.traditional", category: .machines),
        EquipmentOption(name: "Lat Pulldown Machine", iconName: "arrow.down.circle", category: .machines),
        EquipmentOption(name: "Seated Calf Raise Machine", iconName: "figure.walk", category: .machines),
        EquipmentOption(name: "Hack Squat Machine", iconName: "triangle", category: .machines),
        EquipmentOption(name: "Smith Machine", iconName: "slider.horizontal.3", category: .machines),
        EquipmentOption(name: "Chest Press Machine", iconName: "figure.strengthtraining.traditional", category: .machines),
        EquipmentOption(name: "Shoulder Press Machine", iconName: "figure.arms.open", category: .machines),
        
        // Cardio Equipment
        EquipmentOption(name: "Treadmill", iconName: "figure.walk", category: .cardio),
        EquipmentOption(name: "Bike", iconName: "bicycle", category: .cardio),
        EquipmentOption(name: "Elliptical Machine", iconName: "figure.elliptical", category: .cardio),
        EquipmentOption(name: "Rowing Machine", iconName: "figure.rower", category: .cardio),
        EquipmentOption(name: "Stair Climber", iconName: "figure.step.training", category: .cardio),
        EquipmentOption(name: "Spin Bike", iconName: "bicycle.circle", category: .cardio),
        EquipmentOption(name: "Air Bike", iconName: "wind", category: .cardio),
        
        // Functional Training
        EquipmentOption(name: "Battle Ropes", iconName: "wave.3.right", category: .functional),
        EquipmentOption(name: "Suspension Trainer", iconName: "triangle.tophalf.filled", category: .functional),
        EquipmentOption(name: "Resistance Bands", iconName: "oval.portrait", category: .functional),
        EquipmentOption(name: "Agility Ladder", iconName: "ladder", category: .functional),
        EquipmentOption(name: "Speed Rope", iconName: "figure.jumprope", category: .functional),
        EquipmentOption(name: "Slam Ball", iconName: "circle.fill", category: .functional),
        EquipmentOption(name: "Wall Ball", iconName: "basketball.fill", category: .functional),
        EquipmentOption(name: "Plyo Box", iconName: "square.stack.3d.up", category: .functional),
        
        // Accessories
        EquipmentOption(name: "Bench", iconName: "rectangle.fill", category: .accessories),
        EquipmentOption(name: "Incline Bench", iconName: "triangle.fill", category: .accessories),
        EquipmentOption(name: "Decline Bench", iconName: "triangle.toptrailing.filled", category: .accessories),
        EquipmentOption(name: "Squat Rack", iconName: "square.grid.3x3", category: .accessories),
        EquipmentOption(name: "Pull-up Bar", iconName: "minus", category: .accessories),
        EquipmentOption(name: "Parallel Bars", iconName: "equal", category: .accessories),
        EquipmentOption(name: "Preacher Bench", iconName: "figure.seated.side", category: .accessories),
        EquipmentOption(name: "Box", iconName: "cube.fill", category: .accessories),
        EquipmentOption(name: "Ab Wheel", iconName: "circle.dotted", category: .accessories),
        EquipmentOption(name: "Yoga Mat", iconName: "rectangle", category: .accessories),
        EquipmentOption(name: "Foam Roller", iconName: "cylinder.fill", category: .accessories),
        EquipmentOption(name: "Stability Ball", iconName: "circle.dashed", category: .accessories),
        EquipmentOption(name: "Balance Board", iconName: "oval.fill", category: .accessories),
        EquipmentOption(name: "Gymnastic Rings", iconName: "circle.circle", category: .accessories),
        
        // Specialty Equipment
        EquipmentOption(name: "T-Bar", iconName: "t.square", category: .specialty),
        EquipmentOption(name: "GHD Machine", iconName: "figure.flexibility", category: .specialty),
        EquipmentOption(name: "Sandbag", iconName: "bag.fill", category: .specialty),
        EquipmentOption(name: "Chains", iconName: "link", category: .specialty),
        EquipmentOption(name: "Resistance Loops", iconName: "oval", category: .specialty),
        EquipmentOption(name: "Prowler Sled", iconName: "triangle.righthalf.filled", category: .specialty),
        EquipmentOption(name: "Tire", iconName: "circle.hexagongrid.fill", category: .specialty),
        EquipmentOption(name: "Mace Bell", iconName: "hammer.fill", category: .specialty),
        EquipmentOption(name: "Indian Clubs", iconName: "figure.bowling", category: .specialty)
    ]
    
    public static func equipmentByCategory(_ category: EquipmentCategory) -> [EquipmentOption] {
        return allEquipment.filter { $0.category == category }
    }
    
    /// Get equipment recommendations based on user goals
    public static func getRecommendedEquipment(for goals: [UserGoal], experienceLevel: DifficultyLevel = .beginner) -> [EquipmentOption] {
        var recommendations: Set<EquipmentOption> = []
        
        // Always recommend bodyweight
        recommendations.formUnion(equipmentByCategory(.bodyweight))
        
        // Based on goals
        for goal in goals {
            switch goal {
            case .gainMuscle, .increaseStrength:
                if experienceLevel >= .intermediate {
                    recommendations.insert(EquipmentOption(name: "Barbell", iconName: "barbell", category: .free_weights))
                    recommendations.insert(EquipmentOption(name: "Squat Rack", iconName: "square.grid.3x3", category: .accessories))
                }
                recommendations.insert(EquipmentOption(name: "Dumbbells", iconName: "dumbbell.fill", category: .free_weights))
                recommendations.insert(EquipmentOption(name: "Bench", iconName: "rectangle.fill", category: .accessories))
                
            case .loseWeight, .improveEndurance:
                recommendations.insert(EquipmentOption(name: "Bike", iconName: "bicycle", category: .cardio))
                recommendations.insert(EquipmentOption(name: "Speed Rope", iconName: "figure.jumprope", category: .functional))
                
            case .improveFlexibility, .stressRelief:
                recommendations.insert(EquipmentOption(name: "Yoga Mat", iconName: "rectangle", category: .accessories))
                recommendations.insert(EquipmentOption(name: "Foam Roller", iconName: "cylinder.fill", category: .accessories))
                
            case .athleticPerformance:
                recommendations.insert(EquipmentOption(name: "Battle Ropes", iconName: "wave.3.right", category: .functional))
                recommendations.insert(EquipmentOption(name: "Plyo Box", iconName: "square.stack.3d.up", category: .functional))
                recommendations.insert(EquipmentOption(name: "Agility Ladder", iconName: "ladder", category: .functional))
                
            case .bodyRecomposition:
                recommendations.insert(EquipmentOption(name: "Dumbbells", iconName: "dumbbell.fill", category: .free_weights))
                recommendations.insert(EquipmentOption(name: "Kettlebell", iconName: "kettlebell", category: .free_weights))
                
            default:
                break
            }
        }
        
        return Array(recommendations).sorted { $0.name < $1.name }
    }
}
