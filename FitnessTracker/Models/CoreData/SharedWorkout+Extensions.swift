import Foundation
import CoreData
import SwiftUI

extension SharedWorkout {
    /// Computed property for safe title access
    var safeTitle: String {
        return title ?? "Untitled Share"
    }
    
    /// Computed property for safe description access
    var safeDescription: String {
        return shareDescription ?? ""
    }
    
    /// Computed property for share type enum
    var type: ShareType {
        get {
            return ShareType(rawValue: shareType ?? "routine") ?? .routine
        }
        set {
            shareType = newValue.rawValue
        }
    }
    
    /// Computed property for platform enum
    var sharePlatform: SharePlatform {
        get {
            return SharePlatform(rawValue: platform ?? "native") ?? .native
        }
        set {
            platform = newValue.rawValue
        }
    }
    
    /// Get safe share data
    var safeShareData: [String: Any] {
        return shareData as? [String: Any] ?? [:]
    }
    
    /// Check if share is still valid (not expired)
    var isValid: Bool {
        guard let expiresAt = expiresAt else { return true }
        return Date() < expiresAt
    }
    
    /// Check if share has been recently created (within 24 hours)
    var isRecent: Bool {
        guard let createdAt = createdAt else { return false }
        let dayAgo = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        return createdAt > dayAgo
    }
    
    /// Calculate engagement rate
    var engagementRate: Double {
        guard viewCount > 0 else { return 0.0 }
        let totalInteractions = likeCount
        return Double(totalInteractions) / Double(viewCount)
    }
    
    /// Formatted view count
    var formattedViewCount: String {
        if viewCount < 1000 {
            return "\(viewCount)"
        } else if viewCount < 1000000 {
            return String(format: "%.1fK", Double(viewCount) / 1000.0)
        } else {
            return String(format: "%.1fM", Double(viewCount) / 1000000.0)
        }
    }
    
    /// Formatted like count
    var formattedLikeCount: String {
        if likeCount < 1000 {
            return "\(likeCount)"
        } else if likeCount < 1000000 {
            return String(format: "%.1fK", Double(likeCount) / 1000.0)
        } else {
            return String(format: "%.1fM", Double(likeCount) / 1000000.0)
        }
    }
    
    /// Generate shareable text content
    var shareableText: String {
        var text = safeTitle
        
        if !safeDescription.isEmpty {
            text += "\n\n\(safeDescription)"
        }
        
        // Add relevant data based on share type
        switch type {
        case .routine:
            if let routineData = safeShareData["routine"] as? [String: Any] {
                if let name = routineData["name"] as? String {
                    text += "\n\n🏋️ Routine: \(name)"
                }
                if let duration = routineData["estimatedDuration"] as? Int {
                    text += "\n⏱️ Duration: \(duration) minutes"
                }
                if let exercises = routineData["exerciseCount"] as? Int {
                    text += "\n💪 Exercises: \(exercises)"
                }
            }
            
        case .workout:
            if let workoutData = safeShareData["workout"] as? [String: Any] {
                if let duration = workoutData["totalDuration"] as? Int {
                    text += "\n⏱️ Workout Duration: \(duration / 60) minutes"
                }
                if let exercises = workoutData["exerciseCount"] as? Int {
                    text += "\n💪 Exercises Completed: \(exercises)"
                }
            }
            
        case .achievement:
            if let achievementData = safeShareData["achievement"] as? [String: Any] {
                if let title = achievementData["title"] as? String {
                    text += "\n🏆 Achievement: \(title)"
                }
                if let points = achievementData["points"] as? Int {
                    text += "\n⭐ Points Earned: \(points)"
                }
            }
            
        case .progress:
            text += "\n📈 Progress Update"
            
        case .template:
            if let templateData = safeShareData["template"] as? [String: Any] {
                if let name = templateData["name"] as? String {
                    text += "\n📋 Template: \(name)"
                }
                if let category = templateData["category"] as? String {
                    text += "\n🎯 Category: \(category)"
                }
            }
            
        case .personalRecord:
            if let prData = safeShareData["personalRecord"] as? [String: Any] {
                if let exercise = prData["exerciseName"] as? String,
                   let newRecord = prData["newRecord"] as? Double {
                    text += "\n🎯 New PR in \(exercise): \(String(format: "%.1f", newRecord)) lbs"
                }
            }
        }
        
        text += "\n\n#FitnessTracker #Fitness"
        
        return text
    }
    
    /// Generate share URL if applicable
    func generateShareURL() -> String? {
        // In a real app, this would generate a deep link or web URL
        // For now, return a placeholder
        return shareURL
    }
    
    /// Update engagement metrics
    func incrementViewCount() {
        viewCount += 1
    }
    
    func incrementLikeCount() {
        likeCount += 1
    }
    
    /// Check if share should be archived (old and low engagement)
    var shouldArchive: Bool {
        guard let createdAt = createdAt else { return false }
        
        let monthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
        let isOld = createdAt < monthAgo
        let hasLowEngagement = engagementRate < 0.01 && viewCount > 100
        
        return isOld && hasLowEngagement
    }
}

extension WorkoutGoal {
    /// Computed property for safe goal type
    var type: WorkoutGoalType {
        get {
            return WorkoutGoalType(rawValue: goalType ?? "weight_loss") ?? .weightLoss
        }
        set {
            goalType = newValue.rawValue
        }
    }
    
    /// Calculate progress percentage
    var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min((currentValue / targetValue) * 100, 100)
    }
    
    /// Check if goal is on track
    var isOnTrack: Bool {
        guard let targetDate = targetDate else { return true }
        
        let now = Date()
        let timeElapsed = now.timeIntervalSince(createdAt ?? now)
        let totalTime = targetDate.timeIntervalSince(createdAt ?? now)
        
        guard totalTime > 0 else { return false }
        
        let expectedProgress = timeElapsed / totalTime
        let actualProgress = progressPercentage / 100
        
        // Allow 10% variance
        return actualProgress >= (expectedProgress - 0.1)
    }
    
    /// Estimated completion date based on current progress
    var estimatedCompletionDate: Date? {
        guard currentValue > 0, targetValue > currentValue, let startDate = createdAt else { return nil }
        
        let progressMade = currentValue
        let timeElapsed = Date().timeIntervalSince(startDate)
        let progressRate = progressMade / timeElapsed // progress per second
        
        guard progressRate > 0 else { return nil }
        
        let remainingProgress = targetValue - currentValue
        let estimatedTimeRemaining = remainingProgress / progressRate
        
        return Date().addingTimeInterval(estimatedTimeRemaining)
    }
    
    /// Days remaining until target date
    var daysRemaining: Int? {
        guard let targetDate = targetDate else { return nil }
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: Date(), to: targetDate).day
    }
    
    /// Formatted progress string
    var formattedProgress: String {
        return String(format: "%.1f / %.1f %@", currentValue, targetValue, unit ?? "")
    }
    
    /// Goal status
    var status: GoalStatus {
        if isAchieved {
            return .achieved
        } else if !isActive {
            return .paused
        } else if let targetDate = targetDate, Date() > targetDate {
            return .overdue
        } else if isOnTrack {
            return .onTrack
        } else {
            return .behindSchedule
        }
    }
    
    enum GoalStatus: String, CaseIterable {
        case onTrack = "onTrack"
        case behindSchedule = "behindSchedule"
        case achieved = "achieved"
        case overdue = "overdue"
        case paused = "paused"
        
        var displayName: String {
            switch self {
            case .onTrack: return "On Track"
            case .behindSchedule: return "Behind Schedule"
            case .achieved: return "Achieved"
            case .overdue: return "Overdue"
            case .paused: return "Paused"
            }
        }
        
        var color: Color {
            switch self {
            case .onTrack: return .green
            case .behindSchedule: return .orange
            case .achieved: return .blue
            case .overdue: return .red
            case .paused: return .gray
            }
        }
    }
}

// MARK: - Workout Goal Types

enum WorkoutGoalType: String, CaseIterable {
    case weightLoss = "weight_loss"
    case muscleGain = "muscle_gain"
    case strengthGain = "strength_gain"
    case endurance = "endurance"
    case consistency = "consistency"
    case bodyFat = "body_fat"
    case flexibility = "flexibility"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .weightLoss: return "Weight Loss"
        case .muscleGain: return "Muscle Gain"
        case .strengthGain: return "Strength Gain"
        case .endurance: return "Endurance"
        case .consistency: return "Workout Consistency"
        case .bodyFat: return "Body Fat Reduction"
        case .flexibility: return "Flexibility"
        case .custom: return "Custom Goal"
        }
    }
    
    var icon: String {
        switch self {
        case .weightLoss: return "scalemass"
        case .muscleGain: return "figure.strengthtraining.traditional"
        case .strengthGain: return "dumbbell"
        case .endurance: return "heart.fill"
        case .consistency: return "calendar"
        case .bodyFat: return "percent"
        case .flexibility: return "figure.flexibility"
        case .custom: return "target"
        }
    }
    
    var defaultUnit: String {
        switch self {
        case .weightLoss: return "lbs"
        case .muscleGain: return "lbs"
        case .strengthGain: return "lbs"
        case .endurance: return "minutes"
        case .consistency: return "workouts"
        case .bodyFat: return "%"
        case .flexibility: return "degrees"
        case .custom: return "units"
        }
    }
}
