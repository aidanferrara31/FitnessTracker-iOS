import Foundation
import CoreData
import SwiftUI

@Observable
class RoutineRepository {
    private let context: NSManagedObjectContext
    private(set) var routines: [Routine] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    
    init(context: NSManagedObjectContext) {
        self.context = context
        fetchRoutines()
    }
    
    // MARK: - Fetch Operations
    
    func fetchRoutines() {
        isLoading = true
        error = nil
        
        let request: NSFetchRequest<Routine> = Routine.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \Routine.updatedAt, ascending: false),
            NSSortDescriptor(keyPath: \Routine.name, ascending: true)
        ]
        
        do {
            routines = try context.fetch(request)
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            print("Error fetching routines: \(error.localizedDescription)")
        }
    }
    
    func searchRoutines(query: String) -> [Routine] {
        return routines.filter { routine in
            routine.safeName.localizedCaseInsensitiveContains(query) ||
            routine.safePrimaryFocus.localizedCaseInsensitiveContains(query)
        }
    }
    
    func filterRoutines(
        difficulty: DifficultyLevel? = nil,
        customOnly: Bool = false
    ) -> [Routine] {
        return routines.filter { routine in
            // Filter by difficulty
            if let difficulty = difficulty {
                guard routine.difficulty == difficulty else { return false }
            }
            
            // Filter by custom status
            if customOnly {
                guard routine.isCustom else { return false }
            }
            
            return true
        }
    }
    
    // MARK: - CRUD Operations
    
    func createRoutine(
        name: String,
        primaryFocus: String? = nil,
        estimatedDuration: Int32 = 60,
        difficultyLevel: DifficultyLevel = .beginner
    ) -> Routine {
        let routine = Routine(context: context)
        routine.id = UUID()
        routine.name = name
        routine.primaryFocus = primaryFocus
        routine.estimatedDuration = estimatedDuration
        routine.difficulty = difficultyLevel
        routine.isCustom = true
        routine.createdAt = Date()
        routine.updatedAt = Date()
        
        saveContext()
        fetchRoutines()
        
        return routine
    }
    
    func updateRoutine(
        _ routine: Routine,
        name: String? = nil,
        primaryFocus: String? = nil,
        estimatedDuration: Int32? = nil,
        difficultyLevel: DifficultyLevel? = nil
    ) {
        if let name = name {
            routine.name = name
        }
        if let primaryFocus = primaryFocus {
            routine.primaryFocus = primaryFocus
        }
        if let estimatedDuration = estimatedDuration {
            routine.estimatedDuration = estimatedDuration
        }
        if let difficultyLevel = difficultyLevel {
            routine.difficulty = difficultyLevel
        }
        
        routine.updatedAt = Date()
        saveContext()
        fetchRoutines()
    }
    
    func deleteRoutine(_ routine: Routine) {
        context.delete(routine)
        saveContext()
        fetchRoutines()
    }
    
    func duplicateRoutine(_ routine: Routine, newName: String) -> Routine {
        let newRoutine = createRoutine(
            name: newName,
            primaryFocus: routine.primaryFocus,
            estimatedDuration: routine.estimatedDuration,
            difficultyLevel: routine.difficulty
        )
        
        // Copy exercises
        for routineExercise in routine.orderedExercises {
            addExerciseToRoutine(
                routine: newRoutine,
                exercise: routineExercise.exercise!,
                sets: routineExercise.sets,
                reps: routineExercise.reps,
                weight: routineExercise.weight,
                duration: routineExercise.duration,
                restTime: routineExercise.restTime,
                orderIndex: routineExercise.orderIndex
            )
        }
        
        return newRoutine
    }
    
    // MARK: - Exercise Management
    
    func addExerciseToRoutine(
        routine: Routine,
        exercise: Exercise,
        sets: Int32 = 3,
        reps: Int32 = 10,
        weight: Double = 0,
        duration: Int32 = 0,
        restTime: Int32 = 60,
        orderIndex: Int32? = nil
    ) {
        let routineExercise = RoutineExercise(context: context)
        routineExercise.id = UUID()
        routineExercise.routine = routine
        routineExercise.exercise = exercise
        routineExercise.sets = sets
        routineExercise.reps = reps
        routineExercise.weight = weight
        routineExercise.duration = duration
        routineExercise.restTime = restTime
        
        // Set order index
        if let orderIndex = orderIndex {
            routineExercise.orderIndex = orderIndex
        } else {
            routineExercise.orderIndex = Int32(routine.exerciseCount)
        }
        
        routine.updatedAt = Date()
        saveContext()
        fetchRoutines()
    }
    
    func updateRoutineExercise(
        _ routineExercise: RoutineExercise,
        sets: Int32? = nil,
        reps: Int32? = nil,
        weight: Double? = nil,
        duration: Int32? = nil,
        restTime: Int32? = nil
    ) {
        if let sets = sets {
            routineExercise.sets = sets
        }
        if let reps = reps {
            routineExercise.reps = reps
        }
        if let weight = weight {
            routineExercise.weight = weight
        }
        if let duration = duration {
            routineExercise.duration = duration
        }
        if let restTime = restTime {
            routineExercise.restTime = restTime
        }
        
        routineExercise.routine?.updatedAt = Date()
        saveContext()
        fetchRoutines()
    }
    
    func removeExerciseFromRoutine(routineExercise: RoutineExercise) {
        let routine = routineExercise.routine
        context.delete(routineExercise)
        
        // Reorder remaining exercises
        if let routine = routine {
            reorderExercises(in: routine)
        }
        
        routine?.updatedAt = Date()
        saveContext()
        fetchRoutines()
    }
    
    func moveExercise(in routine: Routine, from source: Int, to destination: Int) {
        let exercises = routine.orderedExercises
        guard source < exercises.count && destination < exercises.count else { return }
        
        // Update order indices
        if source < destination {
            for i in source...destination {
                if i == source {
                    exercises[i].orderIndex = Int32(destination)
                } else {
                    exercises[i].orderIndex = Int32(i - 1)
                }
            }
        } else {
            for i in destination...source {
                if i == source {
                    exercises[i].orderIndex = Int32(destination)
                } else {
                    exercises[i].orderIndex = Int32(i + 1)
                }
            }
        }
        
        routine.updatedAt = Date()
        saveContext()
        fetchRoutines()
    }
    
    private func reorderExercises(in routine: Routine) {
        let exercises = routine.orderedExercises
        for (index, exercise) in exercises.enumerated() {
            exercise.orderIndex = Int32(index)
        }
    }
    
    // MARK: - Templates and Sharing
    
    func getTemplateRoutines() -> [Routine] {
        return routines.filter { !$0.isCustom }
    }
    
    func exportRoutine(_ routine: Routine) -> [String: Any] {
        var routineData: [String: Any] = [
            "name": routine.safeName,
            "primaryFocus": routine.safePrimaryFocus,
            "estimatedDuration": routine.estimatedDuration,
            "difficultyLevel": routine.difficultyLevel,
            "exerciseCount": routine.exerciseCount
        ]
        
        let exercisesData = routine.orderedExercises.map { routineExercise in
            return [
                "exerciseName": routineExercise.exerciseName,
                "sets": routineExercise.sets,
                "reps": routineExercise.reps,
                "weight": routineExercise.weight,
                "duration": routineExercise.duration,
                "restTime": routineExercise.restTime,
                "orderIndex": routineExercise.orderIndex
            ]
        }
        
        routineData["exercises"] = exercisesData
        return routineData
    }
    
    // MARK: - Private Helpers
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            self.error = error
            print("Error saving context: \(error.localizedDescription)")
        }
    }
}
