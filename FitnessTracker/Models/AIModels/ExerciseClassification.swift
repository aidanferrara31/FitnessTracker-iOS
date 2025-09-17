import Foundation

/// Represents the result of AI exercise classification
public struct ExerciseClassification: Codable, Equatable {
    /// Confidence score for the classification (0.0 to 1.0)
    public let confidence: Double
    
    /// Detected primary muscle groups
    public let primaryMuscleGroups: [MuscleGroup]
    
    /// Detected secondary muscle groups
    public let secondaryMuscleGroups: [MuscleGroup]
    
    /// Classified exercise type
    public let exerciseType: ExerciseType
    
    /// Suggested difficulty level
    public let suggestedDifficulty: DifficultyLevel
    
    /// Equipment likely needed for the exercise
    public let suggestedEquipment: [String]
    
    /// AI-generated analysis of the exercise
    public let analysis: String
    
    /// Timestamp when classification was performed
    public let timestamp: Date
    
    public init(
        confidence: Double,
        primaryMuscleGroups: [MuscleGroup],
        secondaryMuscleGroups: [MuscleGroup] = [],
        exerciseType: ExerciseType,
        suggestedDifficulty: DifficultyLevel,
        suggestedEquipment: [String] = [],
        analysis: String,
        timestamp: Date = Date()
    ) {
        self.confidence = max(0.0, min(1.0, confidence))
        self.primaryMuscleGroups = primaryMuscleGroups
        self.secondaryMuscleGroups = secondaryMuscleGroups
        self.exerciseType = exerciseType
        self.suggestedDifficulty = suggestedDifficulty
        self.suggestedEquipment = suggestedEquipment
        self.analysis = analysis
        self.timestamp = timestamp
    }
    
    /// Returns true if the classification is highly confident (>= 0.8)
    public var isHighConfidence: Bool {
        return confidence >= 0.8
    }
    
    /// Returns true if the classification is moderately confident (>= 0.6)
    public var isModerateConfidence: Bool {
        return confidence >= 0.6
    }
    
    /// Confidence level as a human-readable string
    public var confidenceLevel: String {
        switch confidence {
        case 0.9...1.0:
            return "Very High"
        case 0.8..<0.9:
            return "High"
        case 0.6..<0.8:
            return "Moderate"
        case 0.4..<0.6:
            return "Low"
        default:
            return "Very Low"
        }
    }
    
    /// All muscle groups involved (primary + secondary)
    public var allMuscleGroups: [MuscleGroup] {
        return primaryMuscleGroups + secondaryMuscleGroups
    }
}

/// Represents a smart exercise suggestion
public struct ExerciseSuggestion: Codable, Equatable, Identifiable {
    public let id = UUID()
    
    /// The suggested exercise
    public let exerciseName: String
    
    /// Reason for the suggestion
    public let reason: String
    
    /// Confidence score for this suggestion (0.0 to 1.0)
    public let confidence: Double
    
    /// Classification information for the suggested exercise
    public let classification: ExerciseClassification
    
    /// Whether this is a replacement suggestion for an existing exercise
    public let isReplacement: Bool
    
    /// The exercise this replaces (if isReplacement is true)
    public let replacesExercise: String?
    
    /// Priority of this suggestion (higher = more important)
    public let priority: Int
    
    public init(
        exerciseName: String,
        reason: String,
        confidence: Double,
        classification: ExerciseClassification,
        isReplacement: Bool = false,
        replacesExercise: String? = nil,
        priority: Int = 1
    ) {
        self.exerciseName = exerciseName
        self.reason = reason
        self.confidence = max(0.0, min(1.0, confidence))
        self.classification = classification
        self.isReplacement = isReplacement
        self.replacesExercise = replacesExercise
        self.priority = priority
    }
    
    /// Suggestion type based on priority and confidence
    public var suggestionType: SuggestionType {
        if isReplacement {
            return .replacement
        } else if confidence >= 0.8 && priority >= 3 {
            return .recommended
        } else if confidence >= 0.6 {
            return .optional
        } else {
            return .experimental
        }
    }
}

/// Types of exercise suggestions
public enum SuggestionType: String, CaseIterable {
    case recommended = "recommended"
    case optional = "optional"
    case replacement = "replacement"
    case experimental = "experimental"
    
    public var displayName: String {
        switch self {
        case .recommended:
            return "Recommended"
        case .optional:
            return "Optional"
        case .replacement:
            return "Replacement"
        case .experimental:
            return "Experimental"
        }
    }
    
    public var iconName: String {
        switch self {
        case .recommended:
            return "star.fill"
        case .optional:
            return "plus.circle"
        case .replacement:
            return "arrow.triangle.2.circlepath"
        case .experimental:
            return "flask"
        }
    }
    
    public var color: String {
        switch self {
        case .recommended:
            return "blue"
        case .optional:
            return "green"
        case .replacement:
            return "orange"
        case .experimental:
            return "purple"
        }
    }
}

/// Context for generating exercise suggestions
public struct SuggestionContext: Codable {
    /// User's current goals
    public let goals: [String]
    
    /// User's experience level
    public let experienceLevel: String
    
    /// Recent workout history (exercise names)
    public let recentExercises: [String]
    
    /// Available equipment
    public let availableEquipment: [String]
    
    /// Target muscle groups for suggestions
    public let targetMuscleGroups: [MuscleGroup]
    
    /// Preferred workout duration (in minutes)
    public let preferredDuration: Int?
    
    /// Current routine being built (if any)
    public let currentRoutineExercises: [String]
    
    /// AI coach personality for suggestion tone
    public let aiPersonality: AICoachPersonality
    
    public init(
        goals: [String] = [],
        experienceLevel: String = "beginner",
        recentExercises: [String] = [],
        availableEquipment: [String] = [],
        targetMuscleGroups: [MuscleGroup] = [],
        preferredDuration: Int? = nil,
        currentRoutineExercises: [String] = [],
        aiPersonality: AICoachPersonality = .supportive
    ) {
        self.goals = goals
        self.experienceLevel = experienceLevel
        self.recentExercises = recentExercises
        self.availableEquipment = availableEquipment
        self.targetMuscleGroups = targetMuscleGroups
        self.preferredDuration = preferredDuration
        self.currentRoutineExercises = currentRoutineExercises
        self.aiPersonality = aiPersonality
    }
}
