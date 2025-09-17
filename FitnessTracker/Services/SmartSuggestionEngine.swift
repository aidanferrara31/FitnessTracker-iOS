import Foundation
import CoreData

/// Advanced AI-powered suggestion engine for exercises and routines
@Observable
public class SmartSuggestionEngine {
    
    // MARK: - Properties
    
    /// Shared instance for global access
    static let shared = SmartSuggestionEngine()
    
    /// Classification service for AI analysis
    private let classificationService = ExerciseClassificationService.shared
    
    /// Cache for user preference analysis
    private var userPreferenceCache: [String: UserPreferenceProfile] = [:]
    
    // MARK: - Initialization
    
    private init() {
        // No initialization needed
    }
    
    // MARK: - Public Methods
    
    /// Generate smart exercise suggestions for routine building
    /// - Parameters:
    ///   - exerciseRepository: Repository for accessing exercise data
    ///   - currentExercises: Exercises already in the routine
    ///   - targetMuscleGroups: Specific muscle groups to target
    ///   - userGoals: User's fitness goals
    ///   - availableEquipment: Equipment available to the user
    ///   - workoutDuration: Target workout duration in minutes
    ///   - userExperienceLevel: User's experience level
    /// - Returns: Array of smart exercise suggestions
    @MainActor
    func generateRoutineSuggestions(
        exerciseRepository: ExerciseRepository,
        currentExercises: [Exercise],
        targetMuscleGroups: [MuscleGroup] = [],
        userGoals: [String] = [],
        availableEquipment: [String] = [],
        workoutDuration: Int? = nil,
        userExperienceLevel: String = "beginner"
    ) async -> [ExerciseSuggestion] {
        
        let context = buildSuggestionContext(
            currentExercises: currentExercises,
            targetMuscleGroups: targetMuscleGroups,
            userGoals: userGoals,
            availableEquipment: availableEquipment,
            workoutDuration: workoutDuration,
            userExperienceLevel: userExperienceLevel
        )
        
        var suggestions: [ExerciseSuggestion] = []
        
        // 1. Analyze muscle group balance
        let balanceSuggestions = await generateBalanceSuggestions(exerciseRepository: exerciseRepository, context: context)
        suggestions.append(contentsOf: balanceSuggestions)
        
        // 2. Generate complementary exercise suggestions
        let complementarySuggestions = await generateComplementarySuggestions(exerciseRepository: exerciseRepository, context: context)
        suggestions.append(contentsOf: complementarySuggestions)
        
        // 3. Generate progressive overload suggestions
        let progressionSuggestions = await generateProgressionSuggestions(exerciseRepository: exerciseRepository, context: context)
        suggestions.append(contentsOf: progressionSuggestions)
        
        // 4. Generate equipment-optimized suggestions
        let equipmentSuggestions = await generateEquipmentOptimizedSuggestions(exerciseRepository: exerciseRepository, context: context)
        suggestions.append(contentsOf: equipmentSuggestions)
        
        // Remove duplicates and rank suggestions
        return rankAndFilterSuggestions(suggestions, context: context)
    }
    
    /// Generate suggestions to replace or improve existing exercises
    /// - Parameters:
    ///   - exerciseRepository: Repository for accessing exercise data
    ///   - exercise: The exercise to analyze for improvements
    ///   - userContext: User's context and preferences
    /// - Returns: Array of replacement or improvement suggestions
    @MainActor
    func generateExerciseImprovements(
        exerciseRepository: ExerciseRepository,
        for exercise: Exercise,
        userContext: SuggestionContext
    ) async -> [ExerciseSuggestion] {
        
        let classification = await classificationService.classifyExercise(
            name: exercise.displayName,
            description: exercise.safeInstructions
        )
        
        var suggestions: [ExerciseSuggestion] = []
        
        // Find alternative exercises that target the same muscle groups
        let alternatives = await findAlternativeExercises(
            exerciseRepository: exerciseRepository,
            primaryMuscles: classification.primaryMuscleGroups,
            exerciseType: classification.exerciseType,
            currentExercise: exercise.displayName,
            context: userContext
        )
        
        // Find progression exercises (easier/harder variations)
        let progressions = await findProgressionExercises(
            exerciseRepository: exerciseRepository,
            baseExercise: exercise,
            classification: classification,
            context: userContext
        )
        
        suggestions.append(contentsOf: alternatives)
        suggestions.append(contentsOf: progressions)
        
        return suggestions.sorted { $0.confidence > $1.confidence }
    }
    
    /// Generate workout completion suggestions based on user's session
    /// - Parameters:
    ///   - completedExercises: Exercises completed in the current session
    ///   - targetMuscleGroups: Originally targeted muscle groups
    ///   - remainingTime: Remaining workout time in minutes
    /// - Returns: Array of suggestions to complete the workout
    @MainActor
    func generateWorkoutCompletionSuggestions(
        completedExercises: [String],
        targetMuscleGroups: [MuscleGroup],
        remainingTime: Int
    ) async -> [ExerciseSuggestion] {
        
        // Analyze what muscle groups haven't been adequately worked
        let missedMuscleGroups = await analyzeMissedMuscleGroups(
            completedExercises: completedExercises,
            targetMuscleGroups: targetMuscleGroups
        )
        
        var suggestions: [ExerciseSuggestion] = []
        
        for muscleGroup in missedMuscleGroups {
            let quickExercises = await findQuickExercisesForMuscleGroup(
                muscleGroup: muscleGroup,
                maxDuration: remainingTime
            )
            suggestions.append(contentsOf: quickExercises)
        }
        
        return suggestions.prefix(3).map { $0 } // Limit to top 3 suggestions
    }
    
    // MARK: - Private Methods
    
    /// Build suggestion context from parameters
    private func buildSuggestionContext(
        currentExercises: [Exercise],
        targetMuscleGroups: [MuscleGroup],
        userGoals: [String],
        availableEquipment: [String],
        workoutDuration: Int?,
        userExperienceLevel: String
    ) -> SuggestionContext {
        
        let currentExerciseNames = currentExercises.map { $0.displayName }
        
        return SuggestionContext(
            goals: userGoals,
            experienceLevel: userExperienceLevel,
            recentExercises: [], // Would come from workout history
            availableEquipment: availableEquipment,
            targetMuscleGroups: targetMuscleGroups,
            preferredDuration: workoutDuration,
            currentRoutineExercises: currentExerciseNames,
            aiPersonality: .supportive // Default, could be user preference
        )
    }
    
    /// Generate suggestions to balance muscle group coverage
    private func generateBalanceSuggestions(exerciseRepository: ExerciseRepository, context: SuggestionContext) async -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        
        // Analyze current muscle group coverage
        let currentCoverage = analyzeMuscleGroupCoverage(exercises: context.currentRoutineExercises)
        
        // Identify underrepresented muscle groups
        let underrepresented = findUnderrepresentedMuscleGroups(coverage: currentCoverage)
        
        for muscleGroup in underrepresented {
            if let suggestion = await createMuscleGroupSuggestion(
                exerciseRepository: exerciseRepository,
                muscleGroup: muscleGroup,
                context: context,
                reason: "Balance your routine by targeting \(muscleGroup.displayName)"
            ) {
                suggestions.append(suggestion)
            }
        }
        
        return suggestions
    }
    
    /// Generate complementary exercise suggestions
    private func generateComplementarySuggestions(exerciseRepository: ExerciseRepository, context: SuggestionContext) async -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        
        // Find exercises that complement existing ones
        for exerciseName in context.currentRoutineExercises {
            let classification = await classificationService.classifyExercise(name: exerciseName)
            
            // Suggest antagonist muscle exercises
            let antagonists = findAntagonistMuscles(for: classification.primaryMuscleGroups)
            
            for antagonist in antagonists {
                if let suggestion = await createMuscleGroupSuggestion(
                    exerciseRepository: exerciseRepository,
                    muscleGroup: antagonist,
                    context: context,
                    reason: "Complement \(exerciseName) with \(antagonist.displayName) work"
                ) {
                    suggestions.append(suggestion)
                }
            }
        }
        
        return suggestions
    }
    
    /// Generate progression-based suggestions
    private func generateProgressionSuggestions(exerciseRepository: ExerciseRepository, context: SuggestionContext) async -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        
        let difficultyLevel = DifficultyLevel(rawValue: context.experienceLevel) ?? .beginner
        
        // Suggest exercises that match or slightly challenge the user's level
        let targetDifficulty: DifficultyLevel = difficultyLevel == .expert ? .expert : 
            DifficultyLevel(rawValue: difficultyLevel.rawValue) ?? .intermediate
        
        let availableExercises = exerciseRepository.exercises.filter { exercise in
            exercise.difficulty == targetDifficulty &&
            !context.currentRoutineExercises.contains(exercise.displayName) &&
            (context.availableEquipment.isEmpty || 
             exercise.equipment.allSatisfy { context.availableEquipment.contains($0) })
        }
        
        for exercise in availableExercises.prefix(3) {
            let classification = await classificationService.classifyExercise(
                name: exercise.displayName,
                description: exercise.safeInstructions
            )
            
            let suggestion = ExerciseSuggestion(
                exerciseName: exercise.displayName,
                reason: "Progression exercise matching your \(difficultyLevel.displayName.lowercased()) level",
                confidence: 0.8,
                classification: classification,
                priority: 2
            )
            
            suggestions.append(suggestion)
        }
        
        return suggestions
    }
    
    /// Generate equipment-optimized suggestions
    private func generateEquipmentOptimizedSuggestions(exerciseRepository: ExerciseRepository, context: SuggestionContext) async -> [ExerciseSuggestion] {
        guard !context.availableEquipment.isEmpty else { return [] }
        
        var suggestions: [ExerciseSuggestion] = []
        
        // Find exercises that efficiently use available equipment
        let efficientExercises = exerciseRepository.exercises.filter { exercise in
            !context.currentRoutineExercises.contains(exercise.displayName) &&
            !exercise.equipment.isEmpty &&
            exercise.equipment.allSatisfy { context.availableEquipment.contains($0) } &&
            exercise.equipment.count <= 2 // Prefer exercises that don't require too much equipment
        }
        
        for exercise in efficientExercises.prefix(2) {
            let classification = await classificationService.classifyExercise(
                name: exercise.displayName,
                description: exercise.safeInstructions
            )
            
            let equipmentText = exercise.equipment.joined(separator: ", ")
            let suggestion = ExerciseSuggestion(
                exerciseName: exercise.displayName,
                reason: "Efficiently uses your available equipment: \(equipmentText)",
                confidence: 0.7,
                classification: classification,
                priority: 1
            )
            
            suggestions.append(suggestion)
        }
        
        return suggestions
    }
    
    /// Find alternative exercises for the same muscle groups
    private func findAlternativeExercises(
        exerciseRepository: ExerciseRepository,
        primaryMuscles: [MuscleGroup],
        exerciseType: ExerciseType,
        currentExercise: String,
        context: SuggestionContext
    ) async -> [ExerciseSuggestion] {
        
        let alternatives = exerciseRepository.exercises.filter { exercise in
            exercise.displayName != currentExercise &&
            exercise.type == exerciseType &&
            !Set(exercise.primaryMuscles).isDisjoint(with: Set(primaryMuscles)) &&
            (context.availableEquipment.isEmpty || 
             exercise.equipment.allSatisfy { context.availableEquipment.contains($0) })
        }
        
        var suggestions: [ExerciseSuggestion] = []
        
        for alternative in alternatives.prefix(3) {
            let classification = await classificationService.classifyExercise(
                name: alternative.displayName,
                description: alternative.safeInstructions
            )
            
            let muscleText = primaryMuscles.map { $0.displayName }.joined(separator: ", ")
            let suggestion = ExerciseSuggestion(
                exerciseName: alternative.displayName,
                reason: "Alternative exercise for \(muscleText)",
                confidence: 0.85,
                classification: classification,
                isReplacement: true,
                replacesExercise: currentExercise,
                priority: 2
            )
            
            suggestions.append(suggestion)
        }
        
        return suggestions
    }
    
    /// Find progression exercises (easier/harder variations)
    private func findProgressionExercises(
        exerciseRepository: ExerciseRepository,
        baseExercise: Exercise,
        classification: ExerciseClassification,
        context: SuggestionContext
    ) async -> [ExerciseSuggestion] {
        
        let currentDifficulty = baseExercise.difficulty
        let targetDifficulties: [DifficultyLevel] = {
            switch currentDifficulty {
            case .beginner:
                return [.intermediate]
            case .intermediate:
                return [.beginner, .advanced]
            case .advanced:
                return [.intermediate, .expert]
            case .expert:
                return [.advanced]
            }
        }()
        
        var suggestions: [ExerciseSuggestion] = []
        
        for targetDifficulty in targetDifficulties {
            let progressions = exerciseRepository.exercises.filter { exercise in
                exercise.displayName != baseExercise.displayName &&
                exercise.difficulty == targetDifficulty &&
                !Set(exercise.primaryMuscles).isDisjoint(with: Set(classification.primaryMuscleGroups)) &&
                exercise.type == classification.exerciseType
            }
            
            for progression in progressions.prefix(2) {
                let progressionClassification = await classificationService.classifyExercise(
                    name: progression.displayName,
                    description: progression.safeInstructions
                )
                
                let difficultyChange = targetDifficulty.rawValue > currentDifficulty.rawValue ? "harder" : "easier"
                let suggestion = ExerciseSuggestion(
                    exerciseName: progression.displayName,
                    reason: "\(difficultyChange.capitalized) variation of \(baseExercise.displayName)",
                    confidence: 0.8,
                    classification: progressionClassification,
                    isReplacement: true,
                    replacesExercise: baseExercise.displayName,
                    priority: 2
                )
                
                suggestions.append(suggestion)
            }
        }
        
        return suggestions
    }
    
    /// Analyze muscle group coverage in current routine
    private func analyzeMuscleGroupCoverage(exercises: [String]) -> [MuscleGroup: Int] {
        var coverage: [MuscleGroup: Int] = [:]
        
        for exerciseName in exercises {
            Task {
                let classification = await classificationService.classifyExercise(name: exerciseName)
                for muscle in classification.primaryMuscleGroups {
                    coverage[muscle, default: 0] += 2 // Primary muscles count more
                }
                for muscle in classification.secondaryMuscleGroups {
                    coverage[muscle, default: 0] += 1
                }
            }
        }
        
        return coverage
    }
    
    /// Find underrepresented muscle groups
    private func findUnderrepresentedMuscleGroups(coverage: [MuscleGroup: Int]) -> [MuscleGroup] {
        let majorMuscleGroups: [MuscleGroup] = [.chest, .lats, .shoulders, .quadriceps, .hamstrings, .glutes, .abs]
        
        return majorMuscleGroups.filter { muscleGroup in
            (coverage[muscleGroup] ?? 0) < 2 // Less than 2 points of coverage
        }
    }
    
    /// Create a suggestion for a specific muscle group
    private func createMuscleGroupSuggestion(
        exerciseRepository: ExerciseRepository,
        muscleGroup: MuscleGroup,
        context: SuggestionContext,
        reason: String
    ) async -> ExerciseSuggestion? {
        
        let suitableExercises = exerciseRepository.exercises.filter { exercise in
            exercise.primaryMuscles.contains(muscleGroup) &&
            !context.currentRoutineExercises.contains(exercise.displayName) &&
            (context.availableEquipment.isEmpty || 
             exercise.equipment.allSatisfy { context.availableEquipment.contains($0) })
        }
        
        guard let selectedExercise = suitableExercises.first else { return nil }
        
        let classification = await classificationService.classifyExercise(
            name: selectedExercise.displayName,
            description: selectedExercise.safeInstructions
        )
        
        return ExerciseSuggestion(
            exerciseName: selectedExercise.displayName,
            reason: reason,
            confidence: 0.8,
            classification: classification,
            priority: 3
        )
    }
    
    /// Find antagonist muscles for balance
    private func findAntagonistMuscles(for muscles: [MuscleGroup]) -> [MuscleGroup] {
        let antagonistPairs: [MuscleGroup: MuscleGroup] = [
            .chest: .upperBack,
            .upperBack: .chest,
            .biceps: .triceps,
            .triceps: .biceps,
            .quadriceps: .hamstrings,
            .hamstrings: .quadriceps,
            .abs: .lowerBack,
            .lowerBack: .abs
        ]
        
        return muscles.compactMap { antagonistPairs[$0] }
    }
    
    /// Analyze missed muscle groups in workout
    private func analyzeMissedMuscleGroups(
        completedExercises: [String],
        targetMuscleGroups: [MuscleGroup]
    ) async -> [MuscleGroup] {
        
        var workedMuscles: Set<MuscleGroup> = []
        
        for exerciseName in completedExercises {
            let classification = await classificationService.classifyExercise(name: exerciseName)
            workedMuscles.formUnion(Set(classification.allMuscleGroups))
        }
        
        return targetMuscleGroups.filter { !workedMuscles.contains($0) }
    }
    
    /// Find quick exercises for specific muscle groups
    private func findQuickExercisesForMuscleGroup(
        muscleGroup: MuscleGroup,
        maxDuration: Int
    ) async -> [ExerciseSuggestion] {
        
        // Quick bodyweight exercises that can be done in limited time
        let quickExercises: [MuscleGroup: [(name: String, duration: Int)]] = [
            .abs: [("Plank", 1), ("Crunches", 2), ("Mountain Climbers", 3)],
            .chest: [("Push-ups", 3), ("Wall Push-ups", 2)],
            .quadriceps: [("Bodyweight Squats", 3), ("Lunges", 4)],
            .shoulders: [("Arm Circles", 1), ("Pike Push-ups", 3)]
        ]
        
        guard let exercises = quickExercises[muscleGroup] else { return [] }
        
        let suitableExercises = exercises.filter { $0.duration <= maxDuration }
        
        var suggestions: [ExerciseSuggestion] = []
        
        for (exerciseName, _) in suitableExercises.prefix(2) {
            let classification = await classificationService.classifyExercise(name: exerciseName)
            
            let suggestion = ExerciseSuggestion(
                exerciseName: exerciseName,
                reason: "Quick finisher for \(muscleGroup.displayName)",
                confidence: 0.9,
                classification: classification,
                priority: 2
            )
            
            suggestions.append(suggestion)
        }
        
        return suggestions
    }
    
    /// Rank and filter suggestions based on relevance and quality
    private func rankAndFilterSuggestions(
        _ suggestions: [ExerciseSuggestion],
        context: SuggestionContext
    ) -> [ExerciseSuggestion] {
        
        // Remove duplicates
        let uniqueSuggestions = Dictionary(grouping: suggestions, by: { $0.exerciseName })
            .values
            .compactMap { $0.max(by: { $0.confidence < $1.confidence }) }
        
        // Sort by priority and confidence
        let sorted = uniqueSuggestions.sorted { first, second in
            if first.priority != second.priority {
                return first.priority > second.priority
            }
            return first.confidence > second.confidence
        }
        
        // Limit to top suggestions
        return Array(sorted.prefix(8))
    }
}

/// User preference profile for personalized suggestions
private struct UserPreferenceProfile {
    let preferredExerciseTypes: [ExerciseType]
    let preferredMuscleGroups: [MuscleGroup]
    let equipmentPreferences: [String]
    let difficultyPreference: DifficultyLevel
    let workoutFrequency: Int
}
