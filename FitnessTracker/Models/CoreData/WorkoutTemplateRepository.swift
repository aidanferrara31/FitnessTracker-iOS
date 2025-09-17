import Foundation
import CoreData
import SwiftUI

@Observable
class WorkoutTemplateRepository {
    private let context: NSManagedObjectContext
    private(set) var templates: [WorkoutTemplate] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    
    init(context: NSManagedObjectContext) {
        self.context = context
        fetchTemplates()
    }
    
    // MARK: - Fetch Operations
    
    func fetchTemplates() {
        isLoading = true
        error = nil
        
        let request: NSFetchRequest<WorkoutTemplate> = WorkoutTemplate.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \WorkoutTemplate.usageCount, ascending: false),
            NSSortDescriptor(keyPath: \WorkoutTemplate.rating, ascending: false),
            NSSortDescriptor(keyPath: \WorkoutTemplate.createdAt, ascending: false)
        ]
        
        do {
            templates = try context.fetch(request)
            isLoading = false
        } catch {
            self.error = error
            isLoading = false
            print("Error fetching templates: \(error.localizedDescription)")
        }
    }
    
    func searchTemplates(criteria: TemplateSearchCriteria) -> [WorkoutTemplate] {
        return templates.filter { $0.matches(criteria: criteria) }
    }
    
    func filterTemplates(
        by filter: TemplateFilterOption,
        category: WorkoutTemplateCategory? = nil,
        difficulty: DifficultyLevel? = nil
    ) -> [WorkoutTemplate] {
        var filtered = templates
        
        // Apply category filter
        if let category = category {
            filtered = filtered.filter { $0.templateCategory == category }
        }
        
        // Apply difficulty filter
        if let difficulty = difficulty {
            filtered = filtered.filter { $0.difficulty == difficulty }
        }
        
        // Apply main filter
        switch filter {
        case .all:
            break // No additional filtering
        case .favorite:
            // TODO: Implement favorites tracking
            break
        case .myTemplates:
            // Filter by current user (would need user context)
            break
        case .trending:
            filtered = filtered.filter { $0.usageCount > 10 }
                .sorted { $0.usageCount > $1.usageCount }
        case .recent:
            let weekAgo = Calendar.current.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date()
            filtered = filtered.filter { ($0.createdAt ?? Date.distantPast) > weekAgo }
        }
        
        return filtered
    }
    
    func sortTemplates(_ templates: [WorkoutTemplate], by sortOption: TemplateSortOption) -> [WorkoutTemplate] {
        switch sortOption {
        case .newest:
            return templates.sorted { ($0.createdAt ?? Date.distantPast) > ($1.createdAt ?? Date.distantPast) }
        case .oldest:
            return templates.sorted { ($0.createdAt ?? Date.distantPast) < ($1.createdAt ?? Date.distantPast) }
        case .mostUsed:
            return templates.sorted { $0.usageCount > $1.usageCount }
        case .highestRated:
            return templates.sorted { $0.rating > $1.rating }
        case .duration:
            return templates.sorted { $0.estimatedDuration < $1.estimatedDuration }
        case .alphabetical:
            return templates.sorted { $0.safeName < $1.safeName }
        }
    }
    
    // MARK: - CRUD Operations
    
    func createTemplate(
        from context: TemplateCreationContext,
        name: String,
        description: String = ""
    ) -> WorkoutTemplate {
        let template = WorkoutTemplate(context: self.context)
        template.id = UUID()
        template.name = name
        template.templateDescription = description
        template.templateCategory = context.category
        template.difficulty = context.difficultyLevel
        template.estimatedDuration = Int32(context.estimatedDuration)
        template.targetMuscleGroups = context.targetMuscleGroups.map { $0.rawValue }
        template.equipmentRequired = context.selectedEquipment
        template.isPublic = context.isPublic
        template.isPremium = false
        template.usageCount = 0
        template.rating = 0.0
        template.ratingCount = 0
        template.createdAt = Date()
        template.updatedAt = Date()
        
        // If created from a routine, copy its exercises
        if let sourceRoutine = context.sourceRoutine {
            copyExercisesFromRoutine(sourceRoutine, to: template)
        }
        
        saveContext()
        fetchTemplates()
        
        return template
    }
    
    func createTemplateFromRoutine(_ routine: Routine, name: String? = nil, isPublic: Bool = true) -> WorkoutTemplate {
        let template = WorkoutTemplate(context: context)
        template.id = UUID()
        template.name = name ?? "\(routine.safeName) Template"
        template.templateDescription = "Template created from \(routine.safeName)"
        template.templateCategory = WorkoutTemplateCategory.general // TODO: Infer from routine
        template.difficulty = routine.difficulty
        template.estimatedDuration = routine.estimatedDuration
        template.isPublic = isPublic
        template.isPremium = false
        template.usageCount = 0
        template.rating = 0.0
        template.ratingCount = 0
        template.createdAt = Date()
        template.updatedAt = Date()
        
        copyExercisesFromRoutine(routine, to: template)
        
        saveContext()
        fetchTemplates()
        
        return template
    }
    
    func updateTemplate(
        _ template: WorkoutTemplate,
        name: String? = nil,
        description: String? = nil,
        category: WorkoutTemplateCategory? = nil,
        difficulty: DifficultyLevel? = nil,
        duration: Int? = nil,
        isPublic: Bool? = nil
    ) {
        if let name = name {
            template.name = name
        }
        if let description = description {
            template.templateDescription = description
        }
        if let category = category {
            template.templateCategory = category
        }
        if let difficulty = difficulty {
            template.difficulty = difficulty
        }
        if let duration = duration {
            template.estimatedDuration = Int32(duration)
        }
        if let isPublic = isPublic {
            template.isPublic = isPublic
        }
        
        template.updatedAt = Date()
        saveContext()
        fetchTemplates()
    }
    
    func deleteTemplate(_ template: WorkoutTemplate) {
        context.delete(template)
        saveContext()
        fetchTemplates()
    }
    
    func duplicateTemplate(_ template: WorkoutTemplate, newName: String) -> WorkoutTemplate {
        let newTemplate = WorkoutTemplate(context: context)
        newTemplate.id = UUID()
        newTemplate.name = newName
        newTemplate.templateDescription = template.templateDescription
        newTemplate.templateCategory = template.templateCategory
        newTemplate.difficulty = template.difficulty
        newTemplate.estimatedDuration = template.estimatedDuration
        newTemplate.estimatedCalories = template.estimatedCalories
        newTemplate.targetMuscleGroups = template.targetMuscleGroups
        newTemplate.equipmentRequired = template.equipmentRequired
        newTemplate.tags = template.tags
        newTemplate.isPublic = template.isPublic
        newTemplate.isPremium = template.isPremium
        newTemplate.usageCount = 0
        newTemplate.rating = 0.0
        newTemplate.ratingCount = 0
        newTemplate.createdAt = Date()
        newTemplate.updatedAt = Date()
        
        // Copy template exercises
        for templateExercise in template.orderedTemplateExercises {
            addExerciseToTemplate(
                template: newTemplate,
                exercise: templateExercise.exercise!,
                sets: templateExercise.sets,
                reps: templateExercise.reps,
                weight: templateExercise.weight,
                duration: templateExercise.duration,
                restTime: templateExercise.restTime,
                notes: templateExercise.notes,
                orderIndex: templateExercise.orderIndex
            )
        }
        
        saveContext()
        fetchTemplates()
        
        return newTemplate
    }
    
    // MARK: - Exercise Management
    
    func addExerciseToTemplate(
        template: WorkoutTemplate,
        exercise: Exercise,
        sets: Int32 = 3,
        reps: Int32 = 10,
        weight: Double = 0,
        duration: Int32 = 0,
        restTime: Int32 = 60,
        notes: String? = nil,
        orderIndex: Int32? = nil
    ) {
        let templateExercise = TemplateExercise(context: context)
        templateExercise.id = UUID()
        templateExercise.template = template
        templateExercise.exercise = exercise
        templateExercise.sets = sets
        templateExercise.reps = reps
        templateExercise.weight = weight
        templateExercise.duration = duration
        templateExercise.restTime = restTime
        templateExercise.notes = notes
        
        // Set order index
        if let orderIndex = orderIndex {
            templateExercise.orderIndex = orderIndex
        } else {
            templateExercise.orderIndex = Int32(template.exerciseCount)
        }
        
        template.updatedAt = Date()
        saveContext()
        fetchTemplates()
    }
    
    func updateTemplateExercise(
        _ templateExercise: TemplateExercise,
        sets: Int32? = nil,
        reps: Int32? = nil,
        weight: Double? = nil,
        duration: Int32? = nil,
        restTime: Int32? = nil,
        notes: String? = nil
    ) {
        if let sets = sets {
            templateExercise.sets = sets
        }
        if let reps = reps {
            templateExercise.reps = reps
        }
        if let weight = weight {
            templateExercise.weight = weight
        }
        if let duration = duration {
            templateExercise.duration = duration
        }
        if let restTime = restTime {
            templateExercise.restTime = restTime
        }
        if let notes = notes {
            templateExercise.notes = notes
        }
        
        templateExercise.template?.updatedAt = Date()
        saveContext()
        fetchTemplates()
    }
    
    func removeExerciseFromTemplate(_ templateExercise: TemplateExercise) {
        templateExercise.template?.updatedAt = Date()
        context.delete(templateExercise)
        saveContext()
        fetchTemplates()
    }
    
    func reorderTemplateExercises(_ template: WorkoutTemplate, exercises: [TemplateExercise]) {
        for (index, exercise) in exercises.enumerated() {
            exercise.orderIndex = Int32(index)
        }
        
        template.updatedAt = Date()
        saveContext()
        fetchTemplates()
    }
    
    // MARK: - Template Usage & Analytics
    
    func incrementUsageCount(_ template: WorkoutTemplate) {
        template.usageCount += 1
        template.updatedAt = Date()
        saveContext()
    }
    
    func rateTemplate(_ template: WorkoutTemplate, rating: Double) {
        // Update running average
        let totalRating = template.rating * Double(template.ratingCount)
        template.ratingCount += 1
        template.rating = (totalRating + rating) / Double(template.ratingCount)
        
        saveContext()
        fetchTemplates()
    }
    
    func getPopularTemplates(limit: Int = 10) -> [WorkoutTemplate] {
        return templates
            .filter { $0.usageCount > 0 }
            .sorted { $0.usageCount > $1.usageCount }
            .prefix(limit)
            .map { $0 }
    }
    
    func getRecommendedTemplates(for user: User? = nil, limit: Int = 5) -> [WorkoutTemplate] {
        // TODO: Implement recommendation algorithm based on user preferences, history, etc.
        // For now, return highly rated templates
        return templates
            .filter { $0.rating > 4.0 && $0.ratingCount > 5 }
            .sorted { $0.rating > $1.rating }
            .prefix(limit)
            .map { $0 }
    }
    
    // MARK: - Template Export/Import
    
    func exportTemplate(_ template: WorkoutTemplate) -> [String: Any] {
        var templateData: [String: Any] = [
            "id": template.id?.uuidString ?? "",
            "name": template.safeName,
            "description": template.safeDescription,
            "category": template.templateCategory.rawValue,
            "difficulty": template.difficulty.rawValue,
            "estimatedDuration": template.estimatedDuration,
            "estimatedCalories": template.estimatedCalories,
            "targetMuscleGroups": template.safeTargetMuscleGroups,
            "equipmentRequired": template.safeEquipmentRequired,
            "tags": template.safeTags,
            "exerciseCount": template.exerciseCount,
            "rating": template.rating,
            "usageCount": template.usageCount
        ]
        
        let exercisesData = template.orderedTemplateExercises.map { templateExercise in
            return [
                "exerciseId": templateExercise.exercise?.id?.uuidString ?? "",
                "exerciseName": templateExercise.exerciseName,
                "sets": templateExercise.sets,
                "reps": templateExercise.reps,
                "weight": templateExercise.weight,
                "duration": templateExercise.duration,
                "restTime": templateExercise.restTime,
                "notes": templateExercise.safeNotes,
                "orderIndex": templateExercise.orderIndex
            ]
        }
        
        templateData["exercises"] = exercisesData
        return templateData
    }
    
    // MARK: - Helper Methods
    
    private func copyExercisesFromRoutine(_ routine: Routine, to template: WorkoutTemplate) {
        for routineExercise in routine.orderedExercises {
            guard let exercise = routineExercise.exercise else { continue }
            
            addExerciseToTemplate(
                template: template,
                exercise: exercise,
                sets: routineExercise.sets,
                reps: routineExercise.reps,
                weight: routineExercise.weight,
                duration: routineExercise.duration,
                restTime: routineExercise.restTime,
                orderIndex: routineExercise.orderIndex
            )
        }
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            self.error = error
            print("Error saving context: \(error.localizedDescription)")
        }
    }
}
