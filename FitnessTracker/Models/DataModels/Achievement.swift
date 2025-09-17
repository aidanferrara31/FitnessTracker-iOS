import Foundation

// MARK: - Achievement System Models

/// Represents an achievement that users can earn
struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let category: AchievementCategory
    let type: AchievementType
    let requirement: AchievementRequirement
    let badge: AchievementBadge
    let points: Int
    let rarity: AchievementRarity
    let isEarned: Bool
    let earnedDate: Date?
    let progress: Double // 0.0 to 1.0
    
    init(id: UUID = UUID(), title: String, description: String, category: AchievementCategory, type: AchievementType, requirement: AchievementRequirement, badge: AchievementBadge, points: Int, rarity: AchievementRarity, isEarned: Bool = false, earnedDate: Date? = nil, progress: Double = 0.0) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.type = type
        self.requirement = requirement
        self.badge = badge
        self.points = points
        self.rarity = rarity
        self.isEarned = isEarned
        self.earnedDate = earnedDate
        self.progress = progress
    }
    
    var progressPercentage: Int {
        Int(progress * 100)
    }
    
    var isUnlocked: Bool {
        progress >= 1.0 || isEarned
    }
}

/// Achievement category classification
enum AchievementCategory: String, CaseIterable, Codable {
    case consistency = "consistency"
    case strength = "strength"
    case endurance = "endurance"
    case variety = "variety"
    case dedication = "dedication"
    case milestones = "milestones"
    case social = "social"
    
    var displayName: String {
        switch self {
        case .consistency:
            return "Consistency"
        case .strength:
            return "Strength"
        case .endurance:
            return "Endurance"
        case .variety:
            return "Variety"
        case .dedication:
            return "Dedication"
        case .milestones:
            return "Milestones"
        case .social:
            return "Social"
        }
    }
    
    var systemImageName: String {
        switch self {
        case .consistency:
            return "calendar.badge.checkmark"
        case .strength:
            return "dumbbell.fill"
        case .endurance:
            return "figure.run"
        case .variety:
            return "shuffle"
        case .dedication:
            return "star.fill"
        case .milestones:
            return "flag.checkered"
        case .social:
            return "person.2.fill"
        }
    }
    
    var color: String {
        switch self {
        case .consistency:
            return "#34C759"
        case .strength:
            return "#FF3B30"
        case .endurance:
            return "#007AFF"
        case .variety:
            return "#FF9500"
        case .dedication:
            return "#AF52DE"
        case .milestones:
            return "#FFD60A"
        case .social:
            return "#FF2D92"
        }
    }
}

/// Achievement type determines how progress is tracked
enum AchievementType: String, Codable {
    case count = "count"           // Count-based (e.g., complete 10 workouts)
    case streak = "streak"         // Streak-based (e.g., 7-day workout streak)
    case milestone = "milestone"   // Single milestone (e.g., first workout)
    case cumulative = "cumulative" // Cumulative progress (e.g., total weight lifted)
    case frequency = "frequency"   // Frequency-based (e.g., 3 workouts per week for a month)
    case performance = "performance" // Performance-based (e.g., lift 200 lbs)
}

/// Achievement requirement specification
struct AchievementRequirement: Codable {
    let targetValue: Double
    let timeframe: TimeFrame?
    let exerciseTypes: [ExerciseType]?
    let muscleGroups: [MuscleGroup]?
    let specificExercises: [String]?
    let consecutiveRequired: Bool
    let metadata: [String: String]?
    
    init(targetValue: Double, timeframe: TimeFrame? = nil, exerciseTypes: [ExerciseType]? = nil, muscleGroups: [MuscleGroup]? = nil, specificExercises: [String]? = nil, consecutiveRequired: Bool = false, metadata: [String: String]? = nil) {
        self.targetValue = targetValue
        self.timeframe = timeframe
        self.exerciseTypes = exerciseTypes
        self.muscleGroups = muscleGroups
        self.specificExercises = specificExercises
        self.consecutiveRequired = consecutiveRequired
        self.metadata = metadata
    }
}

/// Timeframe for achievement requirements
enum TimeFrame: String, Codable {
    case day = "day"
    case week = "week"
    case month = "month"
    case quarter = "quarter"
    case year = "year"
    case allTime = "all_time"
    
    var displayName: String {
        switch self {
        case .day:
            return "day"
        case .week:
            return "week"
        case .month:
            return "month"
        case .quarter:
            return "quarter"
        case .year:
            return "year"
        case .allTime:
            return "all time"
        }
    }
}

/// Achievement badge visual representation
struct AchievementBadge: Codable {
    let iconName: String
    let backgroundColor: String
    let borderColor: String
    let glowEffect: Bool
    let animation: BadgeAnimation?
    
    init(iconName: String, backgroundColor: String, borderColor: String, glowEffect: Bool = false, animation: BadgeAnimation? = nil) {
        self.iconName = iconName
        self.backgroundColor = backgroundColor
        self.borderColor = borderColor
        self.glowEffect = glowEffect
        self.animation = animation
    }
}

/// Badge animation types
enum BadgeAnimation: String, Codable {
    case none = "none"
    case pulse = "pulse"
    case bounce = "bounce"
    case sparkle = "sparkle"
    case rotate = "rotate"
}

/// Achievement rarity levels
enum AchievementRarity: String, CaseIterable, Codable {
    case common = "common"
    case uncommon = "uncommon"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    var displayName: String {
        switch self {
        case .common:
            return "Common"
        case .uncommon:
            return "Uncommon"
        case .rare:
            return "Rare"
        case .epic:
            return "Epic"
        case .legendary:
            return "Legendary"
        }
    }
    
    var color: String {
        switch self {
        case .common:
            return "#8E8E93"
        case .uncommon:
            return "#34C759"
        case .rare:
            return "#007AFF"
        case .epic:
            return "#AF52DE"
        case .legendary:
            return "#FFD60A"
        }
    }
    
    var pointsMultiplier: Double {
        switch self {
        case .common:
            return 1.0
        case .uncommon:
            return 1.5
        case .rare:
            return 2.0
        case .epic:
            return 3.0
        case .legendary:
            return 5.0
        }
    }
}

/// User's achievement progress and stats
struct UserAchievementStats: Codable {
    let totalPoints: Int
    let level: Int
    let experienceToNextLevel: Int
    let totalAchievements: Int
    let earnedAchievements: Int
    let commonAchievements: Int
    let uncommonAchievements: Int
    let rareAchievements: Int
    let epicAchievements: Int
    let legendaryAchievements: Int
    let recentlyEarned: [Achievement]
    let nearCompletion: [Achievement]
    
    var completionPercentage: Double {
        guard totalAchievements > 0 else { return 0 }
        return Double(earnedAchievements) / Double(totalAchievements)
    }
    
    var experienceThisLevel: Int {
        return totalPoints % 1000 // Each level requires 1000 points
    }
    
    var experienceForCurrentLevel: Int {
        return 1000
    }
}
