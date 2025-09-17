import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()
    
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        result.generateSampleData()
        return result
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "FitnessTracker")
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Configure for CloudKit if not in memory
        if !inMemory {
            container.persistentStoreDescriptions.forEach { storeDescription in
                storeDescription.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
                storeDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            }
        }
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    /// Save the Core Data context
    func save() {
        let context = container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    /// Generate comprehensive fitness data for development and preview
    func generateSampleData() {
        let context = container.viewContext
        
        // Check if data already exists
        let exerciseRequest: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        let existingExercises = try? context.fetch(exerciseRequest)
        
        if let exercises = existingExercises, exercises.count > 20 {
            return // Comprehensive data already exists
        }
        
        print("🏋️‍♂️ Generating comprehensive fitness data...")
        
        // Generate comprehensive exercise database
        let exercises = ComprehensiveFitnessData.generateExercises(context: context)
        print("✅ Generated \(exercises.count) exercises")
        
        // Generate workout templates
        let templates = ComprehensiveFitnessData.generateWorkoutTemplates(context: context, exercises: exercises)
        print("✅ Generated \(templates.count) workout templates")
        
        // Create sample user if none exists
        let userRequest: NSFetchRequest<User> = User.fetchRequest()
        let existingUsers = try? context.fetch(userRequest)
        
        if existingUsers?.isEmpty != false {
            let sampleUser = createSampleUser(context: context)
            
            // Create sample routines from templates
            createSampleRoutines(context: context, user: sampleUser, exercises: exercises)
            
            // Create sample workout sessions
            createSampleWorkoutSessions(context: context, user: sampleUser)
        }
        
        // Save the context
        save()
        
        print("🎉 Comprehensive fitness data generated successfully!")
        print("📊 Database now contains:")
        print("   • \(exercises.count) exercises across all categories")
        print("   • \(templates.count) professional workout templates") 
        print("   • Sample user with routines and workout history")
    }
    
    // MARK: - Helper Methods for Sample Data Generation
    
    /// Create a sample user
    private func createSampleUser(context: NSManagedObjectContext) -> User {
        let sampleUser = User(context: context)
        sampleUser.setValue(UUID(), forKey: "id")
        sampleUser.name = "Fitness Enthusiast"
        sampleUser.aiCoachPersonality = AICoachPersonality.supportive.rawValue
        sampleUser.preferredUnits = "metric"
        sampleUser.experienceLevel = DifficultyLevel.intermediate.rawValue
        sampleUser.goals = ["Build Strength", "Lose Weight", "Improve Endurance", "Gain Muscle"]
        sampleUser.availableEquipment = ["Dumbbells", "Barbell", "Pull-up Bar", "Bench", "Kettlebell"]
        sampleUser.preferredWorkoutDuration = 45
        sampleUser.workoutFrequency = 4
        sampleUser.hasCompletedOnboarding = true
        sampleUser.createdAt = Date()
        sampleUser.updatedAt = Date()
        
        return sampleUser
    }
    
    /// Create sample routines from templates
    private func createSampleRoutines(context: NSManagedObjectContext, user: User, exercises: [Exercise]) {
        let routineData = [
            ("My Upper Body Routine", "Upper/Lower Split A", ["Bench Press", "Pull-ups", "Overhead Press", "Bent-Over Barbell Row", "Dips"]),
            ("My Lower Body Routine", "Upper/Lower Split B", ["Back Squats", "Romanian Deadlifts", "Lunges", "Calf Raises", "Hip Thrusts"]),
            ("Quick Morning Workout", "15-Minute Express", ["Burpees", "Jump Squats", "Push-ups", "Mountain Climbers", "Plank"])
        ]
        
        for (routineName, templateName, exerciseNames) in routineData {
            let routine = Routine(context: context)
            routine.setValue(UUID(), forKey: "id")
            routine.name = routineName
            routine.primaryFocus = templateName.contains("Upper") ? "Upper Body" : (templateName.contains("Lower") ? "Lower Body" : "Full Body")
            routine.estimatedDuration = templateName.contains("15-Minute") ? 15 : 45
            routine.difficultyLevel = DifficultyLevel.intermediate.rawValue
            routine.isCustom = true
            routine.createdAt = Date()
            routine.updatedAt = Date()
            routine.user = user
            
            // Add exercises to routine
            for (index, exerciseName) in exerciseNames.enumerated() {
                if let exercise = exercises.first(where: { $0.name == exerciseName }) {
                    let routineExercise = RoutineExercise(context: context)
                    routineExercise.setValue(UUID(), forKey: "id")
                    routineExercise.orderIndex = Int32(index)
                    routineExercise.sets = 3
                    routineExercise.reps = exercise.exerciseType == "endurance" ? 15 : 10
                    routineExercise.weight = exercise.exerciseType == "strength" ? Double(20 + index * 5) : 0.0
                    routineExercise.restTime = 60
                    routineExercise.routine = routine
                    routineExercise.exercise = exercise
                }
            }
        }
    }
    
    /// Create sample workout sessions
    private func createSampleWorkoutSessions(context: NSManagedObjectContext, user: User) {
        let sessionData = [
            ("Great upper body session!", "2024-01-10", 45, true),
            ("Solid leg workout", "2024-01-08", 50, true),
            ("Quick morning energy boost", "2024-01-06", 15, true),
            ("Challenging but rewarding", "2024-01-04", 40, true),
            ("Perfect way to start the week", "2024-01-01", 35, true)
        ]
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        for (notes, dateString, duration, completed) in sessionData {
            let session = WorkoutSession(context: context)
            session.setValue(UUID(), forKey: "id")
            
            if let date = dateFormatter.date(from: dateString) {
                session.startTime = date
                session.endTime = Calendar.current.date(byAdding: .minute, value: duration, to: date)
            } else {
                session.startTime = Calendar.current.date(byAdding: .day, value: -Int.random(in: 1...14), to: Date()) ?? Date()
                session.endTime = Calendar.current.date(byAdding: .minute, value: duration, to: session.startTime!)
            }
            
            session.totalDuration = Int32(duration * 60) // Convert to seconds
            session.notes = notes
            session.aiSummary = generateAISummary(for: notes, duration: duration)
            session.isCompleted = completed
            session.createdAt = session.startTime
            session.user = user
        }
    }
    
    /// Generate AI summary for workout sessions
    private func generateAISummary(for notes: String, duration: Int) -> String {
        let summaries = [
            "Excellent performance! You completed all sets with good form. Consider increasing weight by 5% next time.",
            "Great consistency! Your endurance is improving. Try adding 2-3 more reps next session.",
            "Solid workout! Focus on controlled movements and full range of motion.",
            "Outstanding effort! Your strength gains are evident. Time to progress to the next level.",
            "Well executed session! Maintain this intensity and you'll see continued progress."
        ]
        return summaries.randomElement() ?? summaries[0]
    }
}
