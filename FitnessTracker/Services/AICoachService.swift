import Foundation
import CoreData
import SwiftUI

/// AI Coach service that provides personalized coaching, motivation, and feedback
@Observable
public class AICoachService {
    
    // MARK: - Properties
    
    /// Shared instance for global access
    static let shared = AICoachService()
    
    /// Current user's selected AI coach personality
    private(set) var currentPersonality: AICoachPersonality = .supportive
    
    /// Cache for user context and preferences
    private var userContext: UserCoachingContext?
    
    /// Classification service for exercise analysis
    private let classificationService = ExerciseClassificationService.shared
    
    // MARK: - Initialization
    
    private init() {
        // Private initialization for singleton
    }
    
    // MARK: - User Configuration
    
    /// Set the user's preferred AI coach personality
    /// - Parameters:
    ///   - personality: The chosen AI coach personality
    ///   - context: Core Data context for saving preferences
    @MainActor
    func setCoachPersonality(_ personality: AICoachPersonality, context: NSManagedObjectContext) {
        currentPersonality = personality
        
        // Save to user preferences if user exists
        if let user = fetchOrCreateUser(context: context) {
            user.aiCoachPersonality = personality.rawValue
            saveContext(context)
        }
    }
    
    /// Load user's coach personality from Core Data
    /// - Parameter context: Core Data context
    /// - Returns: The user's preferred personality or default
    @MainActor
    func loadUserCoachPersonality(context: NSManagedObjectContext) -> AICoachPersonality {
        if let user = fetchOrCreateUser(context: context),
           let personalityString = user.aiCoachPersonality,
           let personality = AICoachPersonality(rawValue: personalityString) {
            currentPersonality = personality
            return personality
        }
        
        return .supportive // Default personality
    }
    
    // MARK: - Motivational Messaging
    
    /// Generate context-aware motivational message
    /// - Parameters:
    ///   - context: Current workout or user context
    ///   - messageType: Type of motivational message needed
    /// - Returns: Personalized motivational message
    func generateMotivationalMessage(
        for context: MotivationalContext,
        type messageType: MotivationalMessageType
    ) -> String {
        
        switch messageType {
        case .workoutStart:
            return generateWorkoutStartMessage(context: context)
        case .exerciseEncouragement:
            return generateExerciseEncouragementMessage(context: context)
        case .restPeriod:
            return generateRestPeriodMessage(context: context)
        case .workoutCompletion:
            return generateWorkoutCompletionMessage(context: context)
        case .progressCelebration:
            return generateProgressCelebrationMessage(context: context)
        case .motivationalPush:
            return generateMotivationalPushMessage(context: context)
        case .recoveryReminder:
            return generateRecoveryReminderMessage(context: context)
        }
    }
    
    /// Generate workout summary with AI analysis and feedback
    /// - Parameters:
    ///   - session: Completed workout session
    ///   - context: Core Data context
    /// - Returns: Comprehensive workout summary with AI insights
    @MainActor
    func generateWorkoutSummary(for session: WorkoutSession, context: NSManagedObjectContext) async -> AIWorkoutSummary {
        
        let exercises = session.exerciseArray
        let totalDuration = TimeInterval(session.totalDuration)
        let completedExercises = exercises.filter { $0.isCompleted }
        
        // Calculate performance metrics
        let performanceAnalysis = await analyzeWorkoutPerformance(exercises: exercises)
        
        // Generate personality-specific feedback
        let feedback = generatePersonalizedFeedback(
            performance: performanceAnalysis,
            duration: totalDuration,
            completedExercises: completedExercises.count,
            totalExercises: exercises.count
        )
        
        // Generate recommendations for next workout
        let recommendations = await generateNextWorkoutRecommendations(
            session: session,
            performance: performanceAnalysis,
            context: context
        )
        
        let summary = AIWorkoutSummary(
            sessionId: session.id ?? UUID(),
            personalityUsed: currentPersonality,
            overallRating: calculateOverallRating(performance: performanceAnalysis),
            primaryFeedback: feedback.primary,
            detailedAnalysis: feedback.detailed,
            strengthsIdentified: performanceAnalysis.strengthsIdentified,
            areasForImprovement: performanceAnalysis.areasForImprovement,
            nextWorkoutRecommendations: recommendations,
            motivationalMessage: generateWorkoutCompletionMessage(
                context: MotivationalContext(
                    exerciseCount: exercises.count,
                    completionRate: Double(completedExercises.count) / Double(exercises.count),
                    workoutDuration: totalDuration,
                    difficultyLevel: session.routine?.difficulty ?? .beginner,
                    userExperienceLevel: fetchUserExperienceLevel(context: context)
                )
            ),
            generatedAt: Date()
        )
        
        // Save AI summary to Core Data
        await saveAISummaryToCoreData(summary: summary, session: session, context: context)
        
        return summary
    }
    
    /// Generate progress-based recommendations
    /// - Parameters:
    ///   - sessions: Recent workout sessions for analysis
    ///   - context: Core Data context
    /// - Returns: Personalized progress recommendations
    @MainActor
    func generateProgressRecommendations(
        basedOn sessions: [WorkoutSession],
        context: NSManagedObjectContext
    ) async -> [ProgressRecommendation] {
        
        guard !sessions.isEmpty else {
            return getBeginnerRecommendations()
        }
        
        let progressAnalysis = analyzeProgressTrends(sessions: sessions)
        var recommendations: [ProgressRecommendation] = []
        
        // Frequency recommendations
        if let frequencyRec = generateFrequencyRecommendation(analysis: progressAnalysis) {
            recommendations.append(frequencyRec)
        }
        
        // Intensity recommendations
        if let intensityRec = generateIntensityRecommendation(analysis: progressAnalysis) {
            recommendations.append(intensityRec)
        }
        
        // Variety recommendations
        if let varietyRec = generateVarietyRecommendation(analysis: progressAnalysis) {
            recommendations.append(varietyRec)
        }
        
        // Recovery recommendations
        if let recoveryRec = generateRecoveryRecommendation(analysis: progressAnalysis) {
            recommendations.append(recoveryRec)
        }
        
        return recommendations.sorted { $0.priority > $1.priority }
    }
    
    // MARK: - Private Methods - Message Generation
    
    private func generateWorkoutStartMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "You've got this! Today's workout is a great opportunity to grow stronger. Take it one exercise at a time and remember - every rep counts! 💪"
            
        case .drillSergeant:
            return "Time to work! No excuses, no shortcuts. This workout is going to push you, and you're going to push back harder. Show me what you're made of!"
            
        case .dataAnalyst:
            return "Workout initiated. Today's session targets \(context.exerciseCount) exercises with an estimated \(Int(context.workoutDuration/60)) minute duration. Optimal performance parameters loaded."
            
        case .zenMaster:
            return "Welcome to your practice. Breathe deeply and set your intention. This workout is not just about physical strength, but mental clarity. Be present in each movement. 🧘‍♀️"
        }
    }
    
    private func generateExerciseEncouragementMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "Great form! You're doing amazing. Focus on the quality of each rep - your body is getting stronger with every movement. Keep it up!"
            
        case .drillSergeant:
            return "Push through it! I know you've got more in the tank. This is where champions are made - when it gets tough and you keep going anyway!"
            
        case .dataAnalyst:
            return "Maintaining optimal exercise execution. Current performance metrics indicate good form consistency. Continue with controlled movement patterns."
            
        case .zenMaster:
            return "Feel the strength flowing through you. Each movement is a meditation in motion. Listen to your body and honor its wisdom."
        }
    }
    
    private func generateRestPeriodMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "Perfect time to breathe and prepare for your next set. You're doing great! Use this rest to visualize your success. 🌟"
            
        case .drillSergeant:
            return "Rest earned, but don't get comfortable! Next set is coming up. Stay focused, stay hungry!"
            
        case .dataAnalyst:
            return "Rest period optimal for muscle recovery. Heart rate normalization in progress. Next set parameters ready for execution."
            
        case .zenMaster:
            return "Rest is as important as movement. Use this time to center yourself and connect with your breath. Find your peaceful strength."
        }
    }
    
    private func generateWorkoutCompletionMessage(context: MotivationalContext) -> String {
        let completionRate = context.completionRate
        
        switch currentPersonality {
        case .supportive:
            if completionRate >= 0.9 {
                return "Outstanding workout! You completed \(Int(completionRate * 100))% of your exercises. Your dedication is truly inspiring! 🌟"
            } else {
                return "Great effort today! You gave it your all and that's what matters. Every workout makes you stronger! 💪"
            }
            
        case .drillSergeant:
            if completionRate >= 0.9 {
                return "Mission accomplished! You pushed through and delivered results. This is the discipline that builds champions!"
            } else {
                return "Solid effort! Next time, we're going to push even harder. I know you've got more in you!"
            }
            
        case .dataAnalyst:
            return "Workout session completed. Performance data logged: \(Int(completionRate * 100))% completion rate, \(Int(context.workoutDuration/60)) minutes duration. Progress metrics updated."
            
        case .zenMaster:
            return "Your practice is complete. Feel the strength you've cultivated, both in body and spirit. Carry this energy with you throughout your day. 🙏"
        }
    }
    
    private func generateProgressCelebrationMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "Look at how far you've come! Your consistency and hard work are paying off beautifully. I'm so proud of your progress! 🎉"
            
        case .drillSergeant:
            return "Now THAT'S what I'm talking about! You're crushing your goals and proving what dedication looks like. Keep dominating!"
            
        case .dataAnalyst:
            return "Significant progress detected across multiple performance metrics. Trend analysis confirms optimal adaptation to training stimulus."
            
        case .zenMaster:
            return "Your journey of growth is beautiful to witness. Each step forward is a testament to your inner strength and commitment to your well-being."
        }
    }
    
    private func generateMotivationalPushMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "I believe in you! You've overcome challenges before, and you can do it again. One more rep, one more breath. You've got this!"
            
        case .drillSergeant:
            return "This is it! This is where you prove your worth! Push through the burn - that's your strength being forged!"
            
        case .dataAnalyst:
            return "Current exertion level indicates optimal training zone. Muscular adaptation occurs during these challenging moments. Maintain effort."
            
        case .zenMaster:
            return "Breathe through the challenge. Your strength comes not from force, but from finding peace within the storm. You are more capable than you know."
        }
    }
    
    private func generateRecoveryReminderMessage(context: MotivationalContext) -> String {
        switch currentPersonality {
        case .supportive:
            return "Remember, rest is when your muscles grow stronger! Take care of yourself - proper recovery is just as important as your workouts. 💤"
            
        case .drillSergeant:
            return "Even warriors need to recharge! Get your rest, fuel your body right, and come back stronger. Recovery is part of the battle plan!"
            
        case .dataAnalyst:
            return "Recovery protocols essential for optimal adaptation. Adequate sleep, nutrition, and rest periods maximize training effectiveness."
            
        case .zenMaster:
            return "Honor your body's need for restoration. In stillness, we find strength. In rest, we find renewal. Balance is the way."
        }
    }
    
    // MARK: - Private Methods - Analysis and Feedback
    
    private func analyzeWorkoutPerformance(exercises: [SessionExercise]) async -> WorkoutPerformanceAnalysis {
        var strengths: [String] = []
        var improvements: [String] = []
        var completionRate: Double = 0
        var consistencyScore: Double = 0
        
        let completedExercises = exercises.filter { $0.isCompleted }
        completionRate = Double(completedExercises.count) / Double(exercises.count)
        
        // Analyze completion rate
        if completionRate >= 0.9 {
            strengths.append("Excellent workout completion")
        } else if completionRate >= 0.7 {
            strengths.append("Good workout consistency")
        } else {
            improvements.append("Focus on completing more exercises")
        }
        
        // Analyze set completion consistency
        let setCompletionRates = completedExercises.map { exercise in
            // Use actual performance count or default to 3 sets as a baseline
            let expectedSets = exercise.actualPerformance?.count ?? 3
            return Double(exercise.setsCompleted) / Double(max(expectedSets, 1))
        }
        
        if !setCompletionRates.isEmpty {
            consistencyScore = setCompletionRates.reduce(0, +) / Double(setCompletionRates.count)
            
            if consistencyScore >= 0.9 {
                strengths.append("Consistent set completion")
            } else if consistencyScore < 0.7 {
                improvements.append("Work on completing planned sets")
            }
        }
        
        // Analyze muscle group coverage
        let muscleGroups = Set(completedExercises.compactMap { $0.exercise?.primaryMuscles }.flatMap { $0 })
        if muscleGroups.count >= 3 {
            strengths.append("Good muscle group variety")
        } else {
            improvements.append("Consider targeting more muscle groups")
        }
        
        return WorkoutPerformanceAnalysis(
            completionRate: completionRate,
            consistencyScore: consistencyScore,
            strengthsIdentified: strengths,
            areasForImprovement: improvements,
            muscleGroupsCovered: muscleGroups.count,
            totalVolume: calculateTotalVolume(exercises: completedExercises)
        )
    }
    
    private func generatePersonalizedFeedback(
        performance: WorkoutPerformanceAnalysis,
        duration: TimeInterval,
        completedExercises: Int,
        totalExercises: Int
    ) -> (primary: String, detailed: String) {
        
        let completionPercentage = Int(performance.completionRate * 100)
        let durationMinutes = Int(duration / 60)
        
        let primary = switch currentPersonality {
        case .supportive:
            "Amazing work today! You completed \(completedExercises) exercises in \(durationMinutes) minutes. Your effort is truly inspiring! 🌟"
        case .drillSergeant:
            "Mission status: \(completionPercentage)% completion in \(durationMinutes) minutes. You showed up and delivered results!"
        case .dataAnalyst:
            "Performance summary: \(completionPercentage)% completion rate, \(durationMinutes) minute duration, \(performance.muscleGroupsCovered) muscle groups targeted."
        case .zenMaster:
            "Your practice today covered \(completedExercises) exercises with mindful intention. Time invested in your well-being: \(durationMinutes) minutes."
        }
        
        let detailed = generateDetailedAnalysis(performance: performance)
        
        return (primary: primary, detailed: detailed)
    }
    
    private func generateDetailedAnalysis(performance: WorkoutPerformanceAnalysis) -> String {
        var analysis = "Workout Analysis:\n\n"
        
        analysis += "Strengths:\n"
        for strength in performance.strengthsIdentified {
            analysis += "• \(strength)\n"
        }
        
        if !performance.areasForImprovement.isEmpty {
            analysis += "\nAreas for Growth:\n"
            for improvement in performance.areasForImprovement {
                analysis += "• \(improvement)\n"
            }
        }
        
        analysis += "\nKey Metrics:\n"
        analysis += "• Completion Rate: \(Int(performance.completionRate * 100))%\n"
        analysis += "• Consistency Score: \(Int(performance.consistencyScore * 100))%\n"
        analysis += "• Muscle Groups Targeted: \(performance.muscleGroupsCovered)\n"
        
        return analysis
    }
    
    private func calculateOverallRating(performance: WorkoutPerformanceAnalysis) -> Double {
        let completionWeight = 0.4
        let consistencyWeight = 0.4
        let varietyWeight = 0.2
        
        let varietyScore = min(Double(performance.muscleGroupsCovered) / 4.0, 1.0) // Max score at 4 muscle groups
        
        return (performance.completionRate * completionWeight) +
               (performance.consistencyScore * consistencyWeight) +
               (varietyScore * varietyWeight)
    }
    
    private func calculateTotalVolume(exercises: [SessionExercise]) -> Double {
        return exercises.reduce(0) { total, exercise in
            let exerciseVolume = exercise.actualPerformance?.reduce(0) { setTotal, setPerformance in
                let weight = setPerformance.weight ?? 0
                let reps = Double(setPerformance.reps)
                return setTotal + (weight * reps)
            } ?? 0
            return total + exerciseVolume
        }
    }
    
    // MARK: - Private Methods - Recommendations
    
    private func generateNextWorkoutRecommendations(
        session: WorkoutSession,
        performance: WorkoutPerformanceAnalysis,
        context: NSManagedObjectContext
    ) async -> [String] {
        
        var recommendations: [String] = []
        
        // Completion-based recommendations
        if performance.completionRate < 0.8 {
            recommendations.append("Consider reducing workout volume or extending rest periods")
        } else if performance.completionRate >= 0.95 {
            recommendations.append("Ready for increased intensity or additional exercises")
        }
        
        // Consistency-based recommendations
        if performance.consistencyScore < 0.8 {
            recommendations.append("Focus on completing all planned sets before progressing")
        }
        
        // Muscle group balance recommendations
        if performance.muscleGroupsCovered < 3 {
            recommendations.append("Add exercises targeting different muscle groups for balance")
        }
        
        // Progressive overload recommendations
        let recentSessions = fetchRecentSessions(context: context, limit: 3)
        if let progressionRec = analyzeProgressionOpportunities(recentSessions: recentSessions) {
            recommendations.append(progressionRec)
        }
        
        return recommendations
    }
    
    // MARK: - Progress Analysis Methods
    
    private func analyzeProgressTrends(sessions: [WorkoutSession]) -> ProgressAnalysis {
        let sortedSessions = sessions.sorted { ($0.startTime ?? Date.distantPast) < ($1.startTime ?? Date.distantPast) }
        
        // Calculate frequency
        let frequency = calculateWorkoutFrequency(sessions: sortedSessions)
        
        // Calculate consistency trends
        let consistencyTrend = calculateConsistencyTrend(sessions: sortedSessions)
        
        // Calculate volume trends
        let volumeTrend = calculateVolumeTrend(sessions: sortedSessions)
        
        return ProgressAnalysis(
            workoutFrequency: frequency,
            consistencyTrend: consistencyTrend,
            volumeTrend: volumeTrend,
            recentPerformance: analyzeRecentPerformance(sessions: Array(sortedSessions.suffix(5)))
        )
    }
    
    private func calculateWorkoutFrequency(sessions: [WorkoutSession]) -> Double {
        guard sessions.count >= 2 else { return 0 }
        
        let first = sessions.first?.startTime ?? Date()
        let last = sessions.last?.startTime ?? Date()
        let daysBetween = Calendar.current.dateComponents([.day], from: first, to: last).day ?? 1
        
        return Double(sessions.count) / Double(max(daysBetween, 1)) * 7 // Workouts per week
    }
    
    private func calculateConsistencyTrend(sessions: [WorkoutSession]) -> Double {
        guard !sessions.isEmpty else { return 0 }
        
        let completionRates = sessions.map { session in
            let total = session.exercises?.count ?? 0
            let completed = session.exerciseArray.filter { $0.isCompleted }.count
            return total > 0 ? Double(completed) / Double(total) : 0
        }
        
        return completionRates.reduce(0, +) / Double(completionRates.count)
    }
    
    private func calculateVolumeTrend(sessions: [WorkoutSession]) -> Double {
        guard sessions.count >= 2 else { return 0 }
        
        let volumes = sessions.compactMap { session -> Double? in
            let exercises = session.exerciseArray
            return calculateTotalVolume(exercises: exercises)
        }
        
        guard volumes.count >= 2 else { return 0 }
        
        let recentVolume = volumes.suffix(3).reduce(0, +) / Double(volumes.suffix(3).count)
        let earlierVolume = volumes.prefix(3).reduce(0, +) / Double(volumes.prefix(3).count)
        
        return (recentVolume - earlierVolume) / earlierVolume
    }
    
    private func analyzeRecentPerformance(sessions: [WorkoutSession]) -> RecentPerformanceMetrics {
        let completedSessions = sessions.filter { $0.isCompleted }
        let averageDuration = completedSessions.reduce(0) { $0 + TimeInterval($1.totalDuration) } / Double(max(completedSessions.count, 1))
        
        let totalExercises = completedSessions.reduce(0) { $0 + ($1.exercises?.count ?? 0) }
        let completedExercises = completedSessions.reduce(0) { total, session in
            total + session.exerciseArray.filter { $0.isCompleted }.count
        }
        
        let averageCompletionRate = totalExercises > 0 ? Double(completedExercises) / Double(totalExercises) : 0
        
        return RecentPerformanceMetrics(
            averageDuration: averageDuration,
            averageCompletionRate: averageCompletionRate,
            workoutCount: completedSessions.count
        )
    }
    
    // MARK: - Recommendation Generation
    
    private func generateFrequencyRecommendation(analysis: ProgressAnalysis) -> ProgressRecommendation? {
        if analysis.workoutFrequency < 2 {
            return ProgressRecommendation(
                type: .frequency,
                title: "Increase Workout Frequency",
                description: "Try to workout at least 2-3 times per week for better results",
                priority: 3,
                personalityMessage: getPersonalitySpecificMessage(for: .frequency)
            )
        } else if analysis.workoutFrequency > 6 {
            return ProgressRecommendation(
                type: .frequency,
                title: "Consider Rest Days",
                description: "Your body needs time to recover. Consider adding more rest days",
                priority: 2,
                personalityMessage: getPersonalitySpecificMessage(for: .recovery)
            )
        }
        return nil
    }
    
    private func generateIntensityRecommendation(analysis: ProgressAnalysis) -> ProgressRecommendation? {
        if analysis.consistencyTrend > 0.9 && analysis.volumeTrend < 0.1 {
            return ProgressRecommendation(
                type: .intensity,
                title: "Ready for Progressive Overload",
                description: "Your consistency is excellent! Time to increase weights or add more challenging exercises",
                priority: 3,
                personalityMessage: getPersonalitySpecificMessage(for: .intensity)
            )
        }
        return nil
    }
    
    private func generateVarietyRecommendation(analysis: ProgressAnalysis) -> ProgressRecommendation? {
        // This would be enhanced with actual exercise variety analysis
        return ProgressRecommendation(
            type: .variety,
            title: "Add Exercise Variety",
            description: "Try incorporating new exercises to challenge different muscle groups",
            priority: 2,
            personalityMessage: getPersonalitySpecificMessage(for: .variety)
        )
    }
    
    private func generateRecoveryRecommendation(analysis: ProgressAnalysis) -> ProgressRecommendation? {
        if analysis.workoutFrequency > 5 {
            return ProgressRecommendation(
                type: .recovery,
                title: "Focus on Recovery",
                description: "Make sure you're getting adequate rest and nutrition",
                priority: 2,
                personalityMessage: getPersonalitySpecificMessage(for: .recovery)
            )
        }
        return nil
    }
    
    private func getBeginnerRecommendations() -> [ProgressRecommendation] {
        return [
            ProgressRecommendation(
                type: .frequency,
                title: "Start with 2-3 Workouts per Week",
                description: "Begin with a consistent schedule to build the habit",
                priority: 3,
                personalityMessage: "Welcome to your fitness journey! Consistency is more important than intensity when starting out."
            ),
            ProgressRecommendation(
                type: .intensity,
                title: "Focus on Form Over Weight",
                description: "Master the movement patterns before adding heavy resistance",
                priority: 3,
                personalityMessage: "Quality movements build quality results. Take time to learn proper form."
            )
        ]
    }
    
    private func getPersonalitySpecificMessage(for type: RecommendationType) -> String {
        switch (currentPersonality, type) {
        case (.supportive, .frequency):
            return "You're building such great habits! Every workout counts toward your goals."
        case (.supportive, .intensity):
            return "You've proven you're ready for the next level. I believe in your strength!"
        case (.drillSergeant, .frequency):
            return "Consistency is what separates winners from wishers. Show up and do the work!"
        case (.drillSergeant, .intensity):
            return "Time to level up! Your body is ready to be pushed harder!"
        case (.dataAnalyst, .frequency):
            return "Optimal training frequency correlates with improved adaptation responses."
        case (.dataAnalyst, .intensity):
            return "Performance metrics indicate readiness for progressive overload protocols."
        case (.zenMaster, .frequency):
            return "Regular practice creates harmony between mind and body."
        case (.zenMaster, .intensity):
            return "Growth comes from gently challenging our limits while respecting our body's wisdom."
        default:
            return "Continue focusing on your fitness journey with mindful progression."
        }
    }
    
    // MARK: - Core Data Helpers
    
    @MainActor
    private func saveAISummaryToCoreData(
        summary: AIWorkoutSummary,
        session: WorkoutSession,
        context: NSManagedObjectContext
    ) async {
        let summaryData = encodeSummaryToJSON(summary: summary)
        session.aiSummary = summaryData
        saveContext(context)
    }
    
    private func encodeSummaryToJSON(summary: AIWorkoutSummary) -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let data = try encoder.encode(summary)
            return String(data: data, encoding: .utf8) ?? ""
        } catch {
            print("Error encoding AI summary: \(error)")
            return ""
        }
    }
    
    @MainActor
    private func fetchOrCreateUser(context: NSManagedObjectContext) -> User? {
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.fetchLimit = 1
        
        do {
            let users = try context.fetch(request)
            if let user = users.first {
                return user
            } else {
                // Create new user
                let user = User(context: context)
                user.id = UUID()
                user.aiCoachPersonality = AICoachPersonality.supportive.rawValue
                user.experienceLevel = DifficultyLevel.beginner.rawValue
                user.createdAt = Date()
                user.updatedAt = Date()
                saveContext(context)
                return user
            }
        } catch {
            print("Error fetching user: \(error)")
            return nil
        }
    }
    
    @MainActor
    private func fetchUserExperienceLevel(context: NSManagedObjectContext) -> String {
        if let user = fetchOrCreateUser(context: context),
           let experienceLevel = user.experienceLevel {
            return experienceLevel
        }
        return DifficultyLevel.beginner.rawValue
    }
    
    private func fetchRecentSessions(context: NSManagedObjectContext, limit: Int) -> [WorkoutSession] {
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == YES")
        request.sortDescriptors = [NSSortDescriptor(key: "startTime", ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching recent sessions: \(error)")
            return []
        }
    }
    
    private func analyzeProgressionOpportunities(recentSessions: [WorkoutSession]) -> String? {
        // Analyze if user is ready for progression based on recent performance
        guard recentSessions.count >= 2 else { return nil }
        
        let completionRates = recentSessions.map { session in
            let total = session.exercises?.count ?? 0
            let completed = session.exerciseArray.filter { $0.isCompleted }.count
            return total > 0 ? Double(completed) / Double(total) : 0
        }
        
        let averageCompletion = completionRates.reduce(0, +) / Double(completionRates.count)
        
        if averageCompletion >= 0.9 {
            return "Consider increasing weights or reps - your completion rate suggests you're ready for progression"
        } else if averageCompletion < 0.7 {
            return "Focus on completing current workout volume before adding more intensity"
        }
        
        return nil
    }
    
    private func saveContext(_ context: NSManagedObjectContext) {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
}

// MARK: - Supporting Types

/// Context for generating motivational messages
public struct MotivationalContext {
    let exerciseCount: Int
    let completionRate: Double
    let workoutDuration: TimeInterval
    let difficultyLevel: DifficultyLevel
    let userExperienceLevel: String
    let currentExercise: String?
    let setNumber: Int?
    let muscleGroupsTargeted: [MuscleGroup]?
    
    init(
        exerciseCount: Int = 0,
        completionRate: Double = 0,
        workoutDuration: TimeInterval = 0,
        difficultyLevel: DifficultyLevel = .beginner,
        userExperienceLevel: String = "beginner",
        currentExercise: String? = nil,
        setNumber: Int? = nil,
        muscleGroupsTargeted: [MuscleGroup]? = nil
    ) {
        self.exerciseCount = exerciseCount
        self.completionRate = completionRate
        self.workoutDuration = workoutDuration
        self.difficultyLevel = difficultyLevel
        self.userExperienceLevel = userExperienceLevel
        self.currentExercise = currentExercise
        self.setNumber = setNumber
        self.muscleGroupsTargeted = muscleGroupsTargeted
    }
}

/// Types of motivational messages
public enum MotivationalMessageType {
    case workoutStart
    case exerciseEncouragement
    case restPeriod
    case workoutCompletion
    case progressCelebration
    case motivationalPush
    case recoveryReminder
}

/// Comprehensive workout performance analysis
public struct WorkoutPerformanceAnalysis {
    let completionRate: Double
    let consistencyScore: Double
    let strengthsIdentified: [String]
    let areasForImprovement: [String]
    let muscleGroupsCovered: Int
    let totalVolume: Double
}

/// AI-generated workout summary
public struct AIWorkoutSummary: Codable {
    let sessionId: UUID
    let personalityUsed: AICoachPersonality
    let overallRating: Double
    let primaryFeedback: String
    let detailedAnalysis: String
    let strengthsIdentified: [String]
    let areasForImprovement: [String]
    let nextWorkoutRecommendations: [String]
    let motivationalMessage: String
    let generatedAt: Date
}

/// Progress analysis for recommendations
public struct ProgressAnalysis {
    let workoutFrequency: Double
    let consistencyTrend: Double
    let volumeTrend: Double
    let recentPerformance: RecentPerformanceMetrics
}

/// Recent performance metrics
public struct RecentPerformanceMetrics {
    let averageDuration: TimeInterval
    let averageCompletionRate: Double
    let workoutCount: Int
}

/// Progress recommendation
public struct ProgressRecommendation {
    let type: RecommendationType
    let title: String
    let description: String
    let priority: Int
    let personalityMessage: String
}

/// Types of recommendations
public enum RecommendationType {
    case frequency
    case intensity
    case variety
    case recovery
}

/// User coaching context for personalization
private struct UserCoachingContext {
    let experienceLevel: DifficultyLevel
    let goals: [String]
    let preferredPersonality: AICoachPersonality
    let workoutHistory: [WorkoutSession]
}
