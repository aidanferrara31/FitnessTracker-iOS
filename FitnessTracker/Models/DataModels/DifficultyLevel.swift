import Foundation
import SwiftUI

/// Enum representing difficulty levels for exercises and routines
public enum DifficultyLevel: String, CaseIterable, Codable, Comparable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
    
    /// Display name for the difficulty level
    public var displayName: String {
        switch self {
        case .beginner:
            return "Beginner"
        case .intermediate:
            return "Intermediate"
        case .advanced:
            return "Advanced"
        case .expert:
            return "Expert"
        }
    }
    
    /// Description of the difficulty level
    public var description: String {
        switch self {
        case .beginner:
            return "New to fitness or exercise. Focus on form and basic movements."
        case .intermediate:
            return "Some experience with exercise. Ready for moderate challenges."
        case .advanced:
            return "Experienced with regular training. Can handle complex movements."
        case .expert:
            return "Highly experienced athlete or trainer. Maximum challenge."
        }
    }
    
    /// Numeric value for comparison and progression
    public var numericValue: Int {
        switch self {
        case .beginner:
            return 1
        case .intermediate:
            return 2
        case .advanced:
            return 3
        case .expert:
            return 4
        }
    }
    
    /// Color associated with difficulty level for UI
    public var colorName: String {
        switch self {
        case .beginner:
            return "green"
        case .intermediate:
            return "orange"
        case .advanced:
            return "red"
        case .expert:
            return "purple"
        }
    }
    
    /// SwiftUI Color for difficulty level
    public var color: Color {
        switch self {
        case .beginner:
            return .green
        case .intermediate:
            return .orange
        case .advanced:
            return .red
        case .expert:
            return .purple
        }
    }
    
    // MARK: - Comparable Implementation
    
    /// Enable comparison between difficulty levels
    public static func < (lhs: DifficultyLevel, rhs: DifficultyLevel) -> Bool {
        return lhs.numericValue < rhs.numericValue
    }
}
