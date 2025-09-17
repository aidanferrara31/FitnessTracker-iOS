import Foundation

/// Service for AI-powered exercise classification and smart suggestions
@Observable
public class ExerciseClassificationService {
    
    // MARK: - Properties
    
    /// Shared instance for global access
    public static let shared = ExerciseClassificationService()
    
    /// Cache for classification results to avoid redundant processing
    private var classificationCache: [String: ExerciseClassification] = [:]
    
    /// Exercise knowledge base for pattern matching
    private let exercisePatterns: [String: ExerciseClassificationPattern] = [:]
    
    // MARK: - Initialization
    
    private init() {
        loadExercisePatterns()
    }
    
    // MARK: - Public Methods
    
    /// Classify an exercise based on its name and optional description
    /// - Parameters:
    ///   - exerciseName: The name of the exercise
    ///   - description: Optional description or instructions
    /// - Returns: Classification result with confidence score
    @MainActor
    public func classifyExercise(
        name exerciseName: String,
        description: String? = nil
    ) async -> ExerciseClassification {
        let cacheKey = "\(exerciseName)|\(description ?? "")"
        
        // Check cache first
        if let cached = classificationCache[cacheKey] {
            return cached
        }
        
        let classification = await performClassification(name: exerciseName, description: description)
        
        // Cache the result
        classificationCache[cacheKey] = classification
        
        return classification
    }
    
    /// Generate smart exercise suggestions based on context
    /// - Parameter context: The context for generating suggestions
    /// - Returns: Array of exercise suggestions ordered by relevance
    @MainActor
    public func generateSuggestions(
        context: SuggestionContext
    ) async -> [ExerciseSuggestion] {
        return await performSuggestionGeneration(context: context)
    }
    
    /// Analyze an existing routine and suggest improvements
    /// - Parameters:
    ///   - exercises: Current exercises in the routine
    ///   - context: User context for personalized suggestions
    /// - Returns: Array of suggestions for routine improvement
    @MainActor
    public func analyzeRoutine(
        exercises: [String],
        context: SuggestionContext
    ) async -> [ExerciseSuggestion] {
        let updatedContext = SuggestionContext(
            goals: context.goals,
            experienceLevel: context.experienceLevel,
            recentExercises: context.recentExercises,
            availableEquipment: context.availableEquipment,
            targetMuscleGroups: context.targetMuscleGroups,
            preferredDuration: context.preferredDuration,
            currentRoutineExercises: exercises,
            aiPersonality: context.aiPersonality
        )
        
        return await performRoutineAnalysis(context: updatedContext)
    }
    
    /// Clear the classification cache
    public func clearCache() {
        classificationCache.removeAll()
    }
    
    // MARK: - Private Methods
    
    /// Load exercise classification patterns from the knowledge base
    private func loadExercisePatterns() {
        // This would typically load from a local knowledge base file
        // For now, we'll implement rule-based classification
    }
    
    /// Perform the actual exercise classification using AI patterns
    private func performClassification(
        name: String,
        description: String?
    ) async -> ExerciseClassification {
        let lowercaseName = name.lowercased()
        let fullText = "\(name) \(description ?? "")".lowercased()
        
        // Analyze muscle groups based on exercise name patterns
        let muscleAnalysis = analyzeMuscleGroups(exerciseName: lowercaseName, fullText: fullText)
        
        // Determine exercise type
        let exerciseType = determineExerciseType(exerciseName: lowercaseName, fullText: fullText)
        
        // Suggest difficulty level
        let difficulty = suggestDifficulty(exerciseName: lowercaseName, exerciseType: exerciseType)
        
        // Suggest equipment
        let equipment = suggestEquipment(exerciseName: lowercaseName, fullText: fullText)
        
        // Generate analysis
        let analysis = generateAnalysis(
            name: name,
            muscleGroups: muscleAnalysis.primary + muscleAnalysis.secondary,
            exerciseType: exerciseType,
            equipment: equipment
        )
        
        // Calculate confidence based on pattern matches
        let confidence = calculateConfidence(
            exerciseName: lowercaseName,
            muscleMatches: muscleAnalysis.confidence,
            typeMatches: exerciseType != .strength || containsStrengthKeywords(lowercaseName)
        )
        
        return ExerciseClassification(
            confidence: confidence,
            primaryMuscleGroups: muscleAnalysis.primary,
            secondaryMuscleGroups: muscleAnalysis.secondary,
            exerciseType: exerciseType,
            suggestedDifficulty: difficulty,
            suggestedEquipment: equipment,
            analysis: analysis
        )
    }
    
    /// Analyze muscle groups involved in an exercise
    private func analyzeMuscleGroups(exerciseName: String, fullText: String) -> (primary: [MuscleGroup], secondary: [MuscleGroup], confidence: Double) {
        var primaryMuscles: [MuscleGroup] = []
        var secondaryMuscles: [MuscleGroup] = []
        var confidence = 0.0
        
        // Define exercise patterns for muscle group detection
        let musclePatterns: [(keywords: [String], primary: [MuscleGroup], secondary: [MuscleGroup])] = [
            // Chest exercises
            (["push", "press", "chest", "pec", "bench"], [.chest], [.triceps, .shoulders]),
            (["pushup", "push-up", "push up"], [.chest], [.triceps, .shoulders, .core]),
            (["dip"], [.chest, .triceps], [.shoulders]),
            (["fly", "flye"], [.chest], [.shoulders]),
            
            // Back exercises
            (["pull", "row", "lat", "back"], [.lats, .upperBack], [.biceps, .rhomboids]),
            (["pullup", "pull-up", "pull up", "chin"], [.lats], [.biceps, .rhomboids]),
            (["deadlift"], [.lowerBack, .glutes, .hamstrings], [.traps, .lats, .core]),
            
            // Shoulder exercises
            (["shoulder", "lateral", "overhead", "military"], [.shoulders], [.triceps, .core]),
            (["shrug"], [.traps], [.shoulders]),
            
            // Arm exercises
            (["curl", "bicep"], [.biceps], [.forearms]),
            (["tricep", "extension", "kickback"], [.triceps], [.shoulders]),
            
            // Leg exercises
            (["squat"], [.quadriceps, .glutes], [.hamstrings, .calves, .core]),
            (["lunge"], [.quadriceps, .glutes], [.hamstrings, .calves, .core]),
            (["leg press"], [.quadriceps], [.glutes, .hamstrings]),
            (["calf"], [.calves], []),
            (["quad"], [.quadriceps], [.glutes]),
            (["hamstring"], [.hamstrings], [.glutes]),
            
            // Core exercises
            (["plank", "ab", "crunch", "core"], [.abs, .core], [.obliques]),
            (["twist", "oblique"], [.obliques], [.abs, .core]),
            
            // Full body exercises
            (["burpee", "thruster", "clean", "snatch"], [.fullBody], []),
            (["mountain climber"], [.core, .shoulders], [.chest, .quadriceps])
        ]
        
        var matchCount = 0
        
        for (keywords, primary, secondary) in musclePatterns {
            let hasMatch = keywords.contains { keyword in
                exerciseName.contains(keyword) || fullText.contains(keyword)
            }
            
            if hasMatch {
                primaryMuscles.append(contentsOf: primary)
                secondaryMuscles.append(contentsOf: secondary)
                matchCount += 1
            }
        }
        
        // Remove duplicates and calculate confidence
        primaryMuscles = Array(Set(primaryMuscles))
        secondaryMuscles = Array(Set(secondaryMuscles))
        
        // Remove secondary muscles that are already primary
        secondaryMuscles = secondaryMuscles.filter { !primaryMuscles.contains($0) }
        
        confidence = min(1.0, Double(matchCount) * 0.3)
        
        // If no matches found, use fallback classification
        if primaryMuscles.isEmpty {
            primaryMuscles = [.fullBody]
            confidence = 0.3
        }
        
        return (primary: primaryMuscles, secondary: secondaryMuscles, confidence: confidence)
    }
    
    /// Determine the type of exercise based on patterns
    private func determineExerciseType(exerciseName: String, fullText: String) -> ExerciseType {
        let typePatterns: [(keywords: [String], type: ExerciseType)] = [
            (["run", "jog", "cycle", "bike", "cardio", "aerobic"], .cardio),
            (["stretch", "yoga", "flexibility", "mobility"], .flexibility),
            (["jump", "hop", "plyometric", "explosive", "box jump"], .plyometric),
            (["balance", "stability", "single leg"], .balance),
            (["endurance", "high rep", "marathon"], .endurance),
            (["power", "explosive", "speed", "sprint"], .power),
            (["strength", "weight", "resistance", "heavy"], .strength)
        ]
        
        for (keywords, type) in typePatterns {
            if keywords.contains(where: { exerciseName.contains($0) || fullText.contains($0) }) {
                return type
            }
        }
        
        return .strength // Default fallback
    }
    
    /// Suggest difficulty level based on exercise characteristics
    private func suggestDifficulty(exerciseName: String, exerciseType: ExerciseType) -> DifficultyLevel {
        let advancedKeywords = ["advanced", "complex", "muscle-up", "handstand", "pistol", "one arm"]
        let intermediateKeywords = ["intermediate", "weighted", "decline", "incline"]
        let beginnerKeywords = ["assisted", "beginner", "basic", "wall"]
        
        if advancedKeywords.contains(where: { exerciseName.contains($0) }) {
            return .advanced
        } else if intermediateKeywords.contains(where: { exerciseName.contains($0) }) {
            return .intermediate
        } else if beginnerKeywords.contains(where: { exerciseName.contains($0) }) {
            return .beginner
        }
        
        // Default based on exercise type
        switch exerciseType {
        case .plyometric, .power:
            return .intermediate
        case .balance, .flexibility:
            return .beginner
        default:
            return .beginner
        }
    }
    
    /// Suggest equipment needed for the exercise
    private func suggestEquipment(exerciseName: String, fullText: String) -> [String] {
        let equipmentPatterns: [(keywords: [String], equipment: String)] = [
            (["barbell", "bar"], "Barbell"),
            (["dumbbell", "db"], "Dumbbells"),
            (["kettlebell", "kb"], "Kettlebell"),
            (["cable"], "Cable Machine"),
            (["machine"], "Machine"),
            (["bench"], "Bench"),
            (["pull-up", "pullup", "chin"], "Pull-up Bar"),
            (["resistance band", "band"], "Resistance Bands"),
            (["ball", "stability"], "Exercise Ball"),
            (["mat"], "Exercise Mat"),
            (["box"], "Plyometric Box")
        ]
        
        var equipment: [String] = []
        
        for (keywords, equipmentName) in equipmentPatterns {
            if keywords.contains(where: { exerciseName.contains($0) || fullText.contains($0) }) {
                equipment.append(equipmentName)
            }
        }
        
        return Array(Set(equipment))
    }
    
    /// Check if exercise name contains strength-related keywords
    private func containsStrengthKeywords(_ exerciseName: String) -> Bool {
        let strengthKeywords = ["press", "curl", "row", "squat", "deadlift", "bench", "military"]
        return strengthKeywords.contains { exerciseName.contains($0) }
    }
    
    /// Calculate confidence score for the classification
    private func calculateConfidence(exerciseName: String, muscleMatches: Double, typeMatches: Bool) -> Double {
        let nameClarity = exerciseName.split(separator: " ").count > 1 ? 0.2 : 0.1
        let muscleConfidence = muscleMatches * 0.5
        let typeConfidence = typeMatches ? 0.3 : 0.1
        
        return min(1.0, nameClarity + muscleConfidence + typeConfidence)
    }
    
    /// Generate AI analysis text for the exercise
    private func generateAnalysis(
        name: String,
        muscleGroups: [MuscleGroup],
        exerciseType: ExerciseType,
        equipment: [String]
    ) -> String {
        let muscleText = muscleGroups.map { $0.displayName }.joined(separator: ", ")
        let equipmentText = equipment.isEmpty ? "no equipment" : equipment.joined(separator: ", ")
        
        return "This \(exerciseType.displayName.lowercased()) exercise primarily targets \(muscleText). " +
               "Equipment needed: \(equipmentText). " +
               "Great for building \(exerciseType.description.lowercased())."
    }
    
    /// Generate exercise suggestions based on context
    private func performSuggestionGeneration(context: SuggestionContext) async -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        
        // Generate suggestions based on target muscle groups
        for muscleGroup in context.targetMuscleGroups {
            let exerciseRecommendations = getExercisesForMuscleGroup(muscleGroup, context: context)
            suggestions.append(contentsOf: exerciseRecommendations)
        }
        
        // Generate goal-based suggestions
        for goal in context.goals {
            let goalSuggestions = getExercisesForGoal(goal, context: context)
            suggestions.append(contentsOf: goalSuggestions)
        }
        
        // Remove duplicates and sort by confidence and priority
        let uniqueSuggestions = Dictionary(grouping: suggestions, by: { $0.exerciseName })
            .values
            .compactMap { $0.max(by: { $0.confidence < $1.confidence }) }
        
        return uniqueSuggestions.sorted { first, second in
            if first.priority != second.priority {
                return first.priority > second.priority
            }
            return first.confidence > second.confidence
        }
    }
    
    /// Get exercise recommendations for a specific muscle group
    private func getExercisesForMuscleGroup(_ muscleGroup: MuscleGroup, context: SuggestionContext) -> [ExerciseSuggestion] {
        let exerciseDatabase: [MuscleGroup: [(name: String, equipment: [String], difficulty: DifficultyLevel)]] = [
            .chest: [
                ("Push-ups", [], .beginner),
                ("Bench Press", ["Barbell", "Bench"], .intermediate),
                ("Dumbbell Flyes", ["Dumbbells", "Bench"], .intermediate)
            ],
            .shoulders: [
                ("Shoulder Press", ["Dumbbells"], .beginner),
                ("Lateral Raises", ["Dumbbells"], .beginner),
                ("Pike Push-ups", [], .intermediate)
            ],
            .lats: [
                ("Pull-ups", ["Pull-up Bar"], .intermediate),
                ("Lat Pulldowns", ["Cable Machine"], .beginner),
                ("Bent-over Rows", ["Dumbbells"], .intermediate)
            ],
            .quadriceps: [
                ("Bodyweight Squats", [], .beginner),
                ("Lunges", [], .beginner),
                ("Leg Press", ["Machine"], .intermediate)
            ],
            .abs: [
                ("Plank", [], .beginner),
                ("Crunches", [], .beginner),
                ("Mountain Climbers", [], .intermediate)
            ]
        ]
        
        guard let exercises = exerciseDatabase[muscleGroup] else { return [] }
        
        return exercises.compactMap { exercise in
            // Check if equipment is available
            let hasRequiredEquipment = exercise.equipment.isEmpty ||
                exercise.equipment.allSatisfy { context.availableEquipment.contains($0) }
            
            if !hasRequiredEquipment { return nil }
            
            // Check if already in current routine
            if context.currentRoutineExercises.contains(exercise.name) { return nil }
            
            let classification = ExerciseClassification(
                confidence: 0.9,
                primaryMuscleGroups: [muscleGroup],
                exerciseType: .strength,
                suggestedDifficulty: exercise.difficulty,
                suggestedEquipment: exercise.equipment,
                analysis: "Excellent exercise for targeting \(muscleGroup.displayName)."
            )
            
            return ExerciseSuggestion(
                exerciseName: exercise.name,
                reason: "Great for targeting \(muscleGroup.displayName)",
                confidence: 0.8,
                classification: classification,
                priority: 2
            )
        }
    }
    
    /// Get exercise recommendations for a specific goal
    private func getExercisesForGoal(_ goal: String, context: SuggestionContext) -> [ExerciseSuggestion] {
        // This would implement goal-specific exercise recommendations
        // For now, return empty array as this is a complex feature
        return []
    }
    
    /// Perform routine analysis and suggest improvements
    private func performRoutineAnalysis(context: SuggestionContext) async -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        
        // Analyze muscle group balance
        let muscleGroupCoverage = analyzeMuscleGroupCoverage(exercises: context.currentRoutineExercises)
        
        // Suggest exercises for underrepresented muscle groups
        for muscleGroup in MuscleGroup.allCases {
            if muscleGroupCoverage[muscleGroup] == nil || muscleGroupCoverage[muscleGroup]! < 1 {
                let muscleGroupSuggestions = getExercisesForMuscleGroup(muscleGroup, context: context)
                suggestions.append(contentsOf: muscleGroupSuggestions.prefix(1)) // Add top suggestion
            }
        }
        
        return suggestions
    }
    
    /// Analyze how well muscle groups are covered in a routine
    private func analyzeMuscleGroupCoverage(exercises: [String]) -> [MuscleGroup: Int] {
        var coverage: [MuscleGroup: Int] = [:]
        
        for exerciseName in exercises {
            Task {
                let classification = await classifyExercise(name: exerciseName)
                for muscle in classification.allMuscleGroups {
                    coverage[muscle, default: 0] += 1
                }
            }
        }
        
        return coverage
    }
}

/// Helper struct for exercise classification patterns
private struct ExerciseClassificationPattern {
    let keywords: [String]
    let primaryMuscles: [MuscleGroup]
    let secondaryMuscles: [MuscleGroup]
    let exerciseType: ExerciseType
    let equipment: [String]
    let difficulty: DifficultyLevel
}
