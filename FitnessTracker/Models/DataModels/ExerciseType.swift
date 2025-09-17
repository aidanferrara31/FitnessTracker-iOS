import Foundation

/// Enum representing different types of exercises
public enum ExerciseType: String, CaseIterable, Codable {
    case strength = "strength"
    case power = "power"
    case endurance = "endurance"
    case flexibility = "flexibility"
    case cardio = "cardio"
    case balance = "balance"
    case plyometric = "plyometric"
    
    /// Display name for the exercise type
    public var displayName: String {
        switch self {
        case .strength:
            return "Strength"
        case .power:
            return "Power"
        case .endurance:
            return "Endurance"
        case .flexibility:
            return "Flexibility"
        case .cardio:
            return "Cardio"
        case .balance:
            return "Balance"
        case .plyometric:
            return "Plyometric"
        }
    }
    
    /// Description of the exercise type
    public var description: String {
        switch self {
        case .strength:
            return "Builds muscle mass and overall strength"
        case .power:
            return "Develops explosive movement and quick muscle contractions"
        case .endurance:
            return "Improves muscular endurance and stamina"
        case .flexibility:
            return "Enhances range of motion and muscle flexibility"
        case .cardio:
            return "Improves cardiovascular health and endurance"
        case .balance:
            return "Develops stability and proprioception"
        case .plyometric:
            return "Explosive exercises for power and athletic performance"
        }
    }
}
