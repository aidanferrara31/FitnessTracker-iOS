import Foundation
import SwiftUI

// MARK: - Workout Template Category

enum WorkoutTemplateCategory: String, CaseIterable {
    case strength = "strength"
    case cardio = "cardio"
    case hiit = "hiit"
    case yoga = "yoga"
    case pilates = "pilates"
    case crosstraining = "crosstraining"
    case bodyweight = "bodyweight"
    case stretching = "stretching"
    case powerlifting = "powerlifting"
    case general = "general"
    
    var displayName: String {
        switch self {
        case .strength: return "Strength Training"
        case .cardio: return "Cardio"
        case .hiit: return "HIIT"
        case .yoga: return "Yoga"
        case .pilates: return "Pilates"
        case .crosstraining: return "Cross Training"
        case .bodyweight: return "Bodyweight"
        case .stretching: return "Stretching"
        case .powerlifting: return "Powerlifting"
        case .general: return "General Fitness"
        }
    }
    
    var icon: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "heart.fill"
        case .hiit: return "bolt.fill"
        case .yoga: return "figure.yoga"
        case .pilates: return "figure.pilates"
        case .crosstraining: return "figure.mixed.cardio"
        case .bodyweight: return "figure.strengthtraining.traditional"
        case .stretching: return "figure.flexibility"
        case .powerlifting: return "figure.strengthtraining.functional"
        case .general: return "figure.run"
        }
    }
    
    var color: Color {
        switch self {
        case .strength: return .red
        case .cardio: return .pink
        case .hiit: return .orange
        case .yoga: return .purple
        case .pilates: return .indigo
        case .crosstraining: return .blue
        case .bodyweight: return .green
        case .stretching: return .teal
        case .powerlifting: return .brown
        case .general: return .gray
        }
    }
}

// MARK: - Template Filter Options

enum TemplateFilterOption: String, CaseIterable {
    case all = "all"
    case favorite = "favorite"
    case myTemplates = "myTemplates"
    case trending = "trending"
    case recent = "recent"
    
    var displayName: String {
        switch self {
        case .all: return "All Templates"
        case .favorite: return "Favorites"
        case .myTemplates: return "My Templates"
        case .trending: return "Trending"
        case .recent: return "Recently Used"
        }
    }
    
    var icon: String {
        switch self {
        case .all: return "list.bullet"
        case .favorite: return "heart.fill"
        case .myTemplates: return "person.crop.circle.fill"
        case .trending: return "chart.line.uptrend.xyaxis"
        case .recent: return "clock.fill"
        }
    }
}

// MARK: - Template Sort Options

enum TemplateSortOption: String, CaseIterable {
    case newest = "newest"
    case oldest = "oldest"
    case mostUsed = "mostUsed"
    case highestRated = "highestRated"
    case duration = "duration"
    case alphabetical = "alphabetical"
    
    var displayName: String {
        switch self {
        case .newest: return "Newest First"
        case .oldest: return "Oldest First"
        case .mostUsed: return "Most Used"
        case .highestRated: return "Highest Rated"
        case .duration: return "Duration"
        case .alphabetical: return "A-Z"
        }
    }
}

// MARK: - Template Usage Statistics

struct TemplateUsageStats {
    let totalUsage: Int
    let averageRating: Double
    let completionRate: Double
    let lastUsed: Date?
    let popularityRank: Int?
    
    var formattedRating: String {
        if averageRating > 0 {
            return String(format: "%.1f", averageRating)
        }
        return "No ratings"
    }
    
    var formattedCompletionRate: String {
        return String(format: "%.0f%%", completionRate * 100)
    }
}

// MARK: - Template Creation Context

struct TemplateCreationContext {
    let sourceRoutine: Routine?
    let targetMuscleGroups: [MuscleGroup]
    let selectedEquipment: [String]
    let difficultyLevel: DifficultyLevel
    let estimatedDuration: Int
    let category: WorkoutTemplateCategory
    let isPublic: Bool
    
    init(
        sourceRoutine: Routine? = nil,
        targetMuscleGroups: [MuscleGroup] = [],
        selectedEquipment: [String] = [],
        difficultyLevel: DifficultyLevel = .beginner,
        estimatedDuration: Int = 30,
        category: WorkoutTemplateCategory = .general,
        isPublic: Bool = true
    ) {
        self.sourceRoutine = sourceRoutine
        self.targetMuscleGroups = targetMuscleGroups
        self.selectedEquipment = selectedEquipment
        self.difficultyLevel = difficultyLevel
        self.estimatedDuration = estimatedDuration
        self.category = category
        self.isPublic = isPublic
    }
}

// MARK: - Template Search Criteria

struct TemplateSearchCriteria {
    let query: String?
    let category: WorkoutTemplateCategory?
    let difficultyLevel: DifficultyLevel?
    let muscleGroups: [MuscleGroup]
    let equipment: [String]
    let durationRange: ClosedRange<Int>?
    let ratingThreshold: Double?
    let showPremiumOnly: Bool
    let showPublicOnly: Bool
    
    init(
        query: String? = nil,
        category: WorkoutTemplateCategory? = nil,
        difficultyLevel: DifficultyLevel? = nil,
        muscleGroups: [MuscleGroup] = [],
        equipment: [String] = [],
        durationRange: ClosedRange<Int>? = nil,
        ratingThreshold: Double? = nil,
        showPremiumOnly: Bool = false,
        showPublicOnly: Bool = true
    ) {
        self.query = query
        self.category = category
        self.difficultyLevel = difficultyLevel
        self.muscleGroups = muscleGroups
        self.equipment = equipment
        self.durationRange = durationRange
        self.ratingThreshold = ratingThreshold
        self.showPremiumOnly = showPremiumOnly
        self.showPublicOnly = showPublicOnly
    }
}
