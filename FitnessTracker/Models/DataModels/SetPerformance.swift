import Foundation

/// Represents the performance data for a single set within an exercise
@objc(SetPerformance)
public class SetPerformance: NSObject, Codable, NSSecureCoding {
    public static var supportsSecureCoding: Bool = true
    
    public let reps: Int
    public let weight: Double?
    public let duration: TimeInterval?
    public let restTime: TimeInterval?
    public let completedAt: Date
    public let notes: String?
    
    public init(reps: Int, weight: Double? = nil, duration: TimeInterval? = nil, restTime: TimeInterval? = nil, notes: String? = nil) {
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.restTime = restTime
        self.completedAt = Date()
        self.notes = notes
        super.init()
    }
    
    // MARK: - NSSecureCoding
    
    public func encode(with coder: NSCoder) {
        coder.encode(reps, forKey: "reps")
        coder.encode(weight, forKey: "weight")
        coder.encode(duration, forKey: "duration")
        coder.encode(restTime, forKey: "restTime")
        coder.encode(completedAt, forKey: "completedAt")
        coder.encode(notes, forKey: "notes")
    }
    
    public required init?(coder: NSCoder) {
        self.reps = coder.decodeInteger(forKey: "reps")
        self.weight = coder.decodeObject(forKey: "weight") as? Double
        self.duration = coder.decodeObject(forKey: "duration") as? TimeInterval
        self.restTime = coder.decodeObject(forKey: "restTime") as? TimeInterval
        self.completedAt = coder.decodeObject(forKey: "completedAt") as? Date ?? Date()
        self.notes = coder.decodeObject(forKey: "notes") as? String
        super.init()
    }
}
