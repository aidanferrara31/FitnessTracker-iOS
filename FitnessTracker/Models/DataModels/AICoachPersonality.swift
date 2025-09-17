import Foundation

/// Enum representing different AI coach personalities
public enum AICoachPersonality: String, CaseIterable, Codable {
    case supportive = "supportive"
    case drillSergeant = "drill_sergeant"
    case dataAnalyst = "data_analyst"
    case zenMaster = "zen_master"
    
    /// Display name for the personality
    public var displayName: String {
        switch self {
        case .supportive:
            return "Supportive Coach"
        case .drillSergeant:
            return "Drill Sergeant"
        case .dataAnalyst:
            return "Data Analyst"
        case .zenMaster:
            return "Zen Master"
        }
    }
    
    /// Description of the personality
    public var description: String {
        switch self {
        case .supportive:
            return "Encouraging and positive. Focuses on progress and celebrates achievements."
        case .drillSergeant:
            return "Tough love approach. Pushes you harder and demands excellence."
        case .dataAnalyst:
            return "Facts and metrics focused. Provides detailed analysis and logical motivation."
        case .zenMaster:
            return "Mindful and holistic approach. Emphasizes balance and mental wellness."
        }
    }
    
    /// Motivational message style for this personality
    public var messageStyle: String {
        switch self {
        case .supportive:
            return "encouraging"
        case .drillSergeant:
            return "commanding"
        case .dataAnalyst:
            return "analytical"
        case .zenMaster:
            return "mindful"
        }
    }
    
    /// Sample motivational message
    public var sampleMessage: String {
        switch self {
        case .supportive:
            return "Great job on your last workout! You're making amazing progress. Keep it up!"
        case .drillSergeant:
            return "No excuses! You've got this workout ahead of you. Time to show what you're made of!"
        case .dataAnalyst:
            return "Based on your performance data, increasing your weight by 5% would optimize your strength gains."
        case .zenMaster:
            return "Remember, every workout is a journey. Focus on your breath and be present in each movement."
        }
    }
    
    /// Icon name for the personality
    public var iconName: String {
        switch self {
        case .supportive:
            return "heart.fill"
        case .drillSergeant:
            return "flame.fill"
        case .dataAnalyst:
            return "chart.bar.fill"
        case .zenMaster:
            return "leaf.fill"
        }
    }
}
