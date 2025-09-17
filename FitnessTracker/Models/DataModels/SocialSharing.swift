import Foundation
import SwiftUI

// MARK: - Share Type

enum ShareType: String, CaseIterable {
    case routine = "routine"
    case workout = "workout"
    case achievement = "achievement"
    case progress = "progress"
    case template = "template"
    case personalRecord = "personalRecord"
    
    var displayName: String {
        switch self {
        case .routine: return "Workout Routine"
        case .workout: return "Workout Session"
        case .achievement: return "Achievement"
        case .progress: return "Progress Update"
        case .template: return "Workout Template"
        case .personalRecord: return "Personal Record"
        }
    }
    
    var icon: String {
        switch self {
        case .routine: return "list.bullet.clipboard"
        case .workout: return "figure.strengthtraining.traditional"
        case .achievement: return "trophy.fill"
        case .progress: return "chart.line.uptrend.xyaxis"
        case .template: return "doc.text.fill"
        case .personalRecord: return "star.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .routine: return .blue
        case .workout: return .green
        case .achievement: return .yellow
        case .progress: return .purple
        case .template: return .orange
        case .personalRecord: return .pink
        }
    }
}

// MARK: - Share Platform

enum SharePlatform: String, CaseIterable {
    case native = "native"
    case messages = "messages"
    case mail = "mail"
    case instagram = "instagram"
    case twitter = "twitter"
    case facebook = "facebook"
    case snapchat = "snapchat"
    case copy = "copy"
    case more = "more"
    
    var displayName: String {
        switch self {
        case .native: return "System Share"
        case .messages: return "Messages"
        case .mail: return "Mail"
        case .instagram: return "Instagram Stories"
        case .twitter: return "Twitter"
        case .facebook: return "Facebook"
        case .snapchat: return "Snapchat"
        case .copy: return "Copy Link"
        case .more: return "More Options"
        }
    }
    
    var icon: String {
        switch self {
        case .native: return "square.and.arrow.up"
        case .messages: return "message.fill"
        case .mail: return "envelope.fill"
        case .instagram: return "camera.fill"
        case .twitter: return "bubble.left.and.bubble.right.fill"
        case .facebook: return "f.square.fill"
        case .snapchat: return "camera.viewfinder"
        case .copy: return "doc.on.doc.fill"
        case .more: return "ellipsis.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .native: return .blue
        case .messages: return .green
        case .mail: return .blue
        case .instagram: return .purple
        case .twitter: return .blue
        case .facebook: return .blue
        case .snapchat: return .yellow
        case .copy: return .gray
        case .more: return .gray
        }
    }
}

// MARK: - Shareable Content

protocol ShareableContent {
    var shareTitle: String { get }
    var shareDescription: String { get }
    var shareHashtags: [String] { get }
    var shareData: [String: Any] { get }
    var shareType: ShareType { get }
}

// MARK: - Share Template

struct ShareTemplate {
    let title: String
    let description: String
    let hashtags: [String]
    let imageTemplate: String?
    let textTemplate: String
    
    static let workoutComplete = ShareTemplate(
        title: "💪 Workout Complete!",
        description: "Just finished an amazing workout session!",
        hashtags: ["#FitnessTracker", "#WorkoutComplete", "#FitnessGoals"],
        imageTemplate: "workout_complete_template",
        textTemplate: """
        💪 Just completed my {workoutName} workout!
        
        📊 Stats:
        ⏱️ Duration: {duration}
        🏋️ Exercises: {exerciseCount}
        🔢 Sets: {totalSets}
        🔁 Total Reps: {totalReps}
        {weightInfo}
        
        {hashtags}
        """
    )
    
    static let newPR = ShareTemplate(
        title: "🏆 New Personal Record!",
        description: "Just set a new personal record!",
        hashtags: ["#PersonalRecord", "#FitnessGoals", "#ProgressMade"],
        imageTemplate: "pr_template",
        textTemplate: """
        🏆 NEW PERSONAL RECORD! 🏆
        
        Exercise: {exerciseName}
        Previous Best: {previousBest}
        New Record: {newRecord}
        Improvement: {improvement}
        
        Hard work pays off! 💪
        
        {hashtags}
        """
    )
    
    static let achievementUnlocked = ShareTemplate(
        title: "🎉 Achievement Unlocked!",
        description: "Just unlocked a new achievement!",
        hashtags: ["#AchievementUnlocked", "#FitnessJourney", "#Milestone"],
        imageTemplate: "achievement_template",
        textTemplate: """
        🎉 ACHIEVEMENT UNLOCKED! 🎉
        
        {achievementName}
        {achievementDescription}
        
        Level: {userLevel}
        Total XP: {totalXP}
        
        Keep pushing towards your goals! 🚀
        
        {hashtags}
        """
    )
    
    static let routineShare = ShareTemplate(
        title: "🏋️ Check out this workout routine!",
        description: "Sharing my favorite workout routine",
        hashtags: ["#WorkoutRoutine", "#FitnessSharing", "#GetFit"],
        imageTemplate: "routine_template",
        textTemplate: """
        🏋️ Check out this {routineName} routine!
        
        📋 Details:
        ⏱️ Duration: {duration}
        🎯 Focus: {primaryFocus}
        📊 Difficulty: {difficulty}
        🏋️ Exercises: {exerciseCount}
        
        {exerciseList}
        
        Try it out and let me know how it goes! 💪
        
        {hashtags}
        """
    )
}

// MARK: - Share Options

struct ShareOptions {
    let includeImage: Bool
    let includeStats: Bool
    let includeLocation: Bool
    let includeHashtags: Bool
    let customMessage: String?
    let platform: SharePlatform
    
    init(
        includeImage: Bool = true,
        includeStats: Bool = true,
        includeLocation: Bool = false,
        includeHashtags: Bool = true,
        customMessage: String? = nil,
        platform: SharePlatform = .native
    ) {
        self.includeImage = includeImage
        self.includeStats = includeStats
        self.includeLocation = includeLocation
        self.includeHashtags = includeHashtags
        self.customMessage = customMessage
        self.platform = platform
    }
}

// MARK: - Share Analytics

struct ShareAnalytics {
    let shareId: UUID
    let contentType: ShareType
    let platform: SharePlatform
    let timestamp: Date
    let contentId: String
    let userId: String?
    let engagementMetrics: ShareEngagementMetrics?
    
    struct ShareEngagementMetrics {
        let views: Int
        let clicks: Int
        let likes: Int
        let shares: Int
        let comments: Int
        let conversions: Int // How many people used the shared content
    }
}

// MARK: - Share Result

struct ShareResult {
    let success: Bool
    let platform: SharePlatform
    let shareId: UUID?
    let shareURL: String?
    let error: ShareError?
    let timestamp: Date
    
    enum ShareError: LocalizedError {
        case platformUnavailable
        case userCancelled
        case networkError
        case contentTooLarge
        case unsupportedFormat
        case permissionDenied
        case unknownError(String)
        
        var errorDescription: String? {
            switch self {
            case .platformUnavailable:
                return "Selected platform is not available"
            case .userCancelled:
                return "Share was cancelled by user"
            case .networkError:
                return "Network connection error"
            case .contentTooLarge:
                return "Content is too large to share"
            case .unsupportedFormat:
                return "Content format not supported"
            case .permissionDenied:
                return "Permission denied for sharing"
            case .unknownError(let message):
                return "Unknown error: \(message)"
            }
        }
    }
}

// MARK: - Share Content Builder

struct ShareContentBuilder {
    static func buildWorkoutShare(
        session: WorkoutSession,
        options: ShareOptions = ShareOptions()
    ) -> ShareableContent {
        return WorkoutShareContent(session: session, options: options)
    }
    
    static func buildRoutineShare(
        routine: Routine,
        options: ShareOptions = ShareOptions()
    ) -> ShareableContent {
        return RoutineShareContent(routine: routine, options: options)
    }
    
    static func buildAchievementShare(
        achievement: Achievement,
        options: ShareOptions = ShareOptions()
    ) -> ShareableContent {
        return AchievementShareContent(achievement: achievement, options: options)
    }
}

// MARK: - Concrete ShareableContent Implementations

private struct WorkoutShareContent: ShareableContent {
    let session: WorkoutSession
    let options: ShareOptions
    
    var shareTitle: String {
        "💪 Workout Complete!"
    }
    
    var shareDescription: String {
        "Just finished my \(session.routine?.safeName ?? "workout") session!"
    }
    
    var shareHashtags: [String] {
        ["#FitnessTracker", "#WorkoutComplete", "#FitnessGoals"]
    }
    
    var shareData: [String: Any] {
        var data: [String: Any] = [
            "workoutId": session.id?.uuidString ?? "",
            "routineName": session.routine?.safeName ?? "Workout",
            "duration": session.totalDuration,
            "timestamp": session.startTime ?? Date()
        ]
        
        if options.includeStats {
            data["exerciseCount"] = session.exercises?.count ?? 0
            data["isCompleted"] = session.isCompleted
        }
        
        return data
    }
    
    var shareType: ShareType {
        .workout
    }
}

private struct RoutineShareContent: ShareableContent {
    let routine: Routine
    let options: ShareOptions
    
    var shareTitle: String {
        "🏋️ Check out this workout routine!"
    }
    
    var shareDescription: String {
        "Sharing my \(routine.safeName) routine"
    }
    
    var shareHashtags: [String] {
        ["#WorkoutRoutine", "#FitnessSharing", "#GetFit"]
    }
    
    var shareData: [String: Any] {
        [
            "routineId": routine.id?.uuidString ?? "",
            "name": routine.safeName,
            "primaryFocus": routine.safePrimaryFocus,
            "difficulty": routine.difficultyLevel ?? "beginner",
            "duration": routine.estimatedDuration,
            "exerciseCount": routine.exerciseCount
        ]
    }
    
    var shareType: ShareType {
        .routine
    }
}

private struct AchievementShareContent: ShareableContent {
    let achievement: Achievement
    let options: ShareOptions
    
    var shareTitle: String {
        "🎉 Achievement Unlocked!"
    }
    
    var shareDescription: String {
        "Just unlocked the \(achievement.title) achievement!"
    }
    
    var shareHashtags: [String] {
        ["#AchievementUnlocked", "#FitnessJourney", "#Milestone"]
    }
    
    var shareData: [String: Any] {
        [
            "achievementId": achievement.id.uuidString,
            "title": achievement.title,
            "description": achievement.description,
            "category": achievement.category.rawValue,
            "rarity": achievement.rarity.rawValue,
            "points": achievement.points
        ]
    }
    
    var shareType: ShareType {
        .achievement
    }
}
