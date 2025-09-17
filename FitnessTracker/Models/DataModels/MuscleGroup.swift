import Foundation

/// Enum representing different muscle groups for exercise classification
public enum MuscleGroup: String, CaseIterable, Codable {
    // Upper Body
    case chest = "chest"
    case shoulders = "shoulders"
    case triceps = "triceps"
    case biceps = "biceps"
    case forearms = "forearms"
    case upperBack = "upper_back"
    case lats = "lats"
    case rhomboids = "rhomboids"
    case traps = "traps"
    
    // Core
    case abs = "abs"
    case obliques = "obliques"
    case lowerBack = "lower_back"
    case core = "core"
    
    // Lower Body
    case quadriceps = "quadriceps"
    case hamstrings = "hamstrings"
    case glutes = "glutes"
    case calves = "calves"
    case hipFlexors = "hip_flexors"
    case adductors = "adductors"
    case abductors = "abductors"
    
    // Full Body
    case fullBody = "full_body"
    
    /// Display name for the muscle group
    public var displayName: String {
        switch self {
        case .chest:
            return "Chest"
        case .shoulders:
            return "Shoulders"
        case .triceps:
            return "Triceps"
        case .biceps:
            return "Biceps"
        case .forearms:
            return "Forearms"
        case .upperBack:
            return "Upper Back"
        case .lats:
            return "Latissimus Dorsi"
        case .rhomboids:
            return "Rhomboids"
        case .traps:
            return "Trapezius"
        case .abs:
            return "Abdominals"
        case .obliques:
            return "Obliques"
        case .lowerBack:
            return "Lower Back"
        case .core:
            return "Core"
        case .quadriceps:
            return "Quadriceps"
        case .hamstrings:
            return "Hamstrings"
        case .glutes:
            return "Glutes"
        case .calves:
            return "Calves"
        case .hipFlexors:
            return "Hip Flexors"
        case .adductors:
            return "Adductors"
        case .abductors:
            return "Abductors"
        case .fullBody:
            return "Full Body"
        }
    }
    
    /// System image name for the muscle group
    public var systemImageName: String {
        switch self {
        case .chest:
            return "figure.strengthtraining.traditional"
        case .shoulders:
            return "figure.arms.open"
        case .triceps, .biceps:
            return "figure.strengthtraining.functional"
        case .forearms:
            return "hand.raised.fill"
        case .upperBack, .lats, .rhomboids, .traps:
            return "figure.flexibility"
        case .abs, .obliques, .core:
            return "figure.core.training"
        case .lowerBack:
            return "figure.strengthtraining.traditional"
        case .quadriceps, .hamstrings:
            return "figure.run"
        case .glutes:
            return "figure.squat"
        case .calves:
            return "figure.walk"
        case .hipFlexors, .adductors, .abductors:
            return "figure.flexibility"
        case .fullBody:
            return "figure.mixed.cardio"
        }
    }
    
    /// Category grouping for muscle groups
    public var category: MuscleGroupCategory {
        switch self {
        case .chest, .shoulders, .triceps, .biceps, .forearms, .upperBack, .lats, .rhomboids, .traps:
            return .upperBody
        case .abs, .obliques, .lowerBack, .core:
            return .core
        case .quadriceps, .hamstrings, .glutes, .calves, .hipFlexors, .adductors, .abductors:
            return .lowerBody
        case .fullBody:
            return .fullBody
        }
    }
}

/// Categories for grouping muscle groups
public enum MuscleGroupCategory: String, CaseIterable {
    case upperBody = "upper_body"
    case core = "core"
    case lowerBody = "lower_body"
    case fullBody = "full_body"
    
    public var displayName: String {
        switch self {
        case .upperBody:
            return "Upper Body"
        case .core:
            return "Core"
        case .lowerBody:
            return "Lower Body"
        case .fullBody:
            return "Full Body"
        }
    }
    
    /// Get all muscle groups in this category
    public var muscleGroups: [MuscleGroup] {
        return MuscleGroup.allCases.filter { $0.category == self }
    }
}
