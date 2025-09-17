import Foundation
import CoreData

/// Comprehensive fitness data generator for exercises, templates, and equipment
struct ComprehensiveFitnessData {
    
    // MARK: - Exercise Data
    
    /// Generate comprehensive exercise database
    static func generateExercises(context: NSManagedObjectContext) -> [Exercise] {
        let exerciseData: [(name: String, primary: [String], secondary: [String], type: String, difficulty: String, equipment: [String], instructions: String)] = [
            
            // MARK: - Upper Body Push Exercises
            ("Push-ups", ["chest", "triceps"], ["shoulders"], "strength", "beginner", [], "Start in plank position, lower body to ground, push back up with control"),
            ("Incline Push-ups", ["chest", "triceps"], ["shoulders"], "strength", "beginner", ["Bench"], "Hands elevated on bench, perform push-up motion"),
            ("Diamond Push-ups", ["triceps", "chest"], ["shoulders"], "strength", "intermediate", [], "Form diamond with hands, perform push-up emphasizing triceps"),
            ("Pike Push-ups", ["shoulders", "triceps"], ["chest"], "strength", "intermediate", [], "In downward dog position, lower head toward ground"),
            ("Archer Push-ups", ["chest", "triceps"], ["shoulders"], "strength", "advanced", [], "One-armed push-up variation shifting weight side to side"),
            
            ("Bench Press", ["chest", "triceps"], ["shoulders"], "strength", "intermediate", ["Barbell", "Bench"], "Lie on bench, lower bar to chest, press up explosively"),
            ("Incline Bench Press", ["upper chest", "triceps"], ["shoulders"], "strength", "intermediate", ["Barbell", "Incline Bench"], "30-45 degree incline, press barbell from chest"),
            ("Decline Bench Press", ["lower chest", "triceps"], ["shoulders"], "strength", "intermediate", ["Barbell", "Decline Bench"], "Head lower than feet, press barbell from chest"),
            ("Dumbbell Bench Press", ["chest", "triceps"], ["shoulders"], "strength", "intermediate", ["Dumbbells", "Bench"], "Independent arm movement, full range of motion"),
            ("Dumbbell Flyes", ["chest"], ["shoulders"], "strength", "intermediate", ["Dumbbells", "Bench"], "Arc motion bringing weights together above chest"),
            
            ("Overhead Press", ["shoulders", "triceps"], ["chest", "core"], "strength", "intermediate", ["Barbell"], "Press barbell from shoulders overhead, keep core tight"),
            ("Dumbbell Shoulder Press", ["shoulders", "triceps"], ["chest"], "strength", "beginner", ["Dumbbells"], "Press dumbbells overhead simultaneously or alternating"),
            ("Lateral Raises", ["shoulders"], ["traps"], "strength", "beginner", ["Dumbbells"], "Raise weights to sides until parallel with ground"),
            ("Front Raises", ["shoulders"], ["chest"], "strength", "beginner", ["Dumbbells"], "Raise weights in front to shoulder height"),
            ("Rear Delt Flyes", ["shoulders", "rhomboids"], ["traps"], "strength", "beginner", ["Dumbbells"], "Bent over, raise weights in reverse fly motion"),
            
            ("Dips", ["triceps", "chest"], ["shoulders"], "strength", "intermediate", ["Parallel Bars"], "Lower body between bars, push up to starting position"),
            ("Tricep Dips", ["triceps"], ["shoulders"], "strength", "beginner", ["Bench"], "Hands on bench behind you, lower and raise body"),
            ("Close-Grip Bench Press", ["triceps", "chest"], ["shoulders"], "strength", "intermediate", ["Barbell", "Bench"], "Narrow grip, emphasis on tricep development"),
            ("Overhead Tricep Extension", ["triceps"], ["shoulders"], "strength", "beginner", ["Dumbbell"], "Lower weight behind head, extend back to starting position"),
            ("Tricep Pushdowns", ["triceps"], ["shoulders"], "strength", "beginner", ["Cable Machine"], "Push cable attachment down, isolating triceps"),
            
            // MARK: - Upper Body Pull Exercises
            ("Pull-ups", ["lats", "upper back"], ["biceps"], "strength", "intermediate", ["Pull-up Bar"], "Hang from bar, pull body up until chin clears bar"),
            ("Chin-ups", ["biceps", "lats"], ["upper back"], "strength", "intermediate", ["Pull-up Bar"], "Underhand grip, pull body up emphasizing biceps"),
            ("Wide-Grip Pull-ups", ["lats", "upper back"], ["biceps"], "strength", "advanced", ["Pull-up Bar"], "Wide grip targeting outer lats"),
            ("Negative Pull-ups", ["lats", "upper back"], ["biceps"], "strength", "beginner", ["Pull-up Bar"], "Start at top, slowly lower body down"),
            ("Assisted Pull-ups", ["lats", "upper back"], ["biceps"], "strength", "beginner", ["Resistance Band", "Pull-up Bar"], "Use band assistance to complete movement"),
            
            ("Bent-Over Barbell Row", ["lats", "rhomboids"], ["biceps", "traps"], "strength", "intermediate", ["Barbell"], "Bent at hips, row barbell to lower chest"),
            ("T-Bar Row", ["lats", "rhomboids"], ["biceps"], "strength", "intermediate", ["T-Bar"], "V-handle attachment, row weight to chest"),
            ("Dumbbell Row", ["lats", "rhomboids"], ["biceps"], "strength", "beginner", ["Dumbbells", "Bench"], "One knee on bench, row dumbbell to hip"),
            ("Seated Cable Row", ["lats", "rhomboids"], ["biceps"], "strength", "beginner", ["Cable Machine"], "Seated position, pull handle to abdomen"),
            ("Chest-Supported Row", ["lats", "rhomboids"], ["biceps"], "strength", "beginner", ["Incline Bench", "Dumbbells"], "Chest supported, eliminates cheating"),
            
            ("Lat Pulldowns", ["lats", "upper back"], ["biceps"], "strength", "beginner", ["Cable Machine"], "Pull bar down to upper chest, squeeze shoulder blades"),
            ("Wide-Grip Lat Pulldowns", ["lats"], ["biceps"], "strength", "beginner", ["Cable Machine"], "Wide grip, focus on lat width"),
            ("Close-Grip Lat Pulldowns", ["lats", "rhomboids"], ["biceps"], "strength", "beginner", ["Cable Machine"], "Narrow grip, focus on lat thickness"),
            ("Reverse Flyes", ["rhomboids", "traps"], ["shoulders"], "strength", "beginner", ["Dumbbells"], "Bent over, reverse fly motion targeting rear delts"),
            ("Face Pulls", ["rhomboids", "traps"], ["shoulders"], "strength", "beginner", ["Cable Machine"], "Pull rope to face, external rotation"),
            
            ("Bicep Curls", ["biceps"], ["forearms"], "strength", "beginner", ["Dumbbells"], "Curl weights up, squeeze biceps at top"),
            ("Hammer Curls", ["biceps", "forearms"], [], "strength", "beginner", ["Dumbbells"], "Neutral grip, curl weights maintaining hand position"),
            ("Preacher Curls", ["biceps"], ["forearms"], "strength", "intermediate", ["Preacher Bench", "Barbell"], "Arms supported, isolated bicep movement"),
            ("Cable Curls", ["biceps"], ["forearms"], "strength", "beginner", ["Cable Machine"], "Constant tension throughout range of motion"),
            ("21s (Bicep Curls)", ["biceps"], ["forearms"], "strength", "intermediate", ["Barbell"], "7 bottom half, 7 top half, 7 full range reps"),
            
            // MARK: - Lower Body Push Exercises
            ("Bodyweight Squats", ["quadriceps", "glutes"], ["hamstrings", "core"], "strength", "beginner", [], "Feet shoulder-width apart, lower body as if sitting in chair"),
            ("Jump Squats", ["quadriceps", "glutes"], ["hamstrings", "core"], "plyometric", "intermediate", [], "Explosive squat with jump at top"),
            ("Pistol Squats", ["quadriceps", "glutes"], ["hamstrings", "core"], "strength", "expert", [], "Single-leg squat, other leg extended forward"),
            ("Bulgarian Split Squats", ["quadriceps", "glutes"], ["hamstrings"], "strength", "intermediate", ["Bench"], "Rear foot elevated, single leg squat"),
            ("Wall Sits", ["quadriceps", "glutes"], ["hamstrings"], "endurance", "beginner", [], "Back against wall, hold squat position"),
            
            ("Back Squats", ["quadriceps", "glutes"], ["hamstrings", "core"], "strength", "intermediate", ["Barbell", "Squat Rack"], "Bar on upper back, squat down and up"),
            ("Front Squats", ["quadriceps", "glutes"], ["core"], "strength", "intermediate", ["Barbell", "Squat Rack"], "Bar on front shoulders, emphasizes quads and core"),
            ("Goblet Squats", ["quadriceps", "glutes"], ["hamstrings"], "strength", "beginner", ["Dumbbell"], "Hold weight at chest, perform squat"),
            ("Overhead Squats", ["quadriceps", "glutes"], ["shoulders", "core"], "strength", "advanced", ["Barbell"], "Bar overhead throughout squat movement"),
            ("Hack Squats", ["quadriceps"], ["glutes"], "strength", "intermediate", ["Hack Squat Machine"], "Machine-supported squat variation"),
            
            ("Lunges", ["quadriceps", "glutes"], ["hamstrings"], "strength", "beginner", [], "Step forward, lower back knee toward ground"),
            ("Reverse Lunges", ["quadriceps", "glutes"], ["hamstrings"], "strength", "beginner", [], "Step backward into lunge position"),
            ("Walking Lunges", ["quadriceps", "glutes"], ["hamstrings"], "strength", "intermediate", [], "Continuous forward stepping lunges"),
            ("Lateral Lunges", ["quadriceps", "glutes"], ["adductors"], "strength", "intermediate", [], "Step to side, lower into lateral lunge"),
            ("Curtsy Lunges", ["quadriceps", "glutes"], ["adductors"], "strength", "intermediate", [], "Step behind and across, lower into lunge"),
            
            ("Leg Press", ["quadriceps", "glutes"], ["hamstrings"], "strength", "beginner", ["Leg Press Machine"], "Push weight away with legs, controlled movement"),
            ("Leg Extensions", ["quadriceps"], [], "strength", "beginner", ["Leg Extension Machine"], "Extend legs from seated position, isolates quads"),
            ("Calf Raises", ["calves"], [], "strength", "beginner", [], "Rise up on toes, hold briefly, lower slowly"),
            ("Seated Calf Raises", ["calves"], [], "strength", "beginner", ["Seated Calf Raise Machine"], "Seated position, raise up on toes"),
            ("Box Step-ups", ["quadriceps", "glutes"], ["hamstrings"], "strength", "beginner", ["Box"], "Step up onto box, step down with control"),
            
            // MARK: - Lower Body Pull Exercises
            ("Conventional Deadlifts", ["hamstrings", "glutes", "lower back"], ["traps", "core"], "strength", "intermediate", ["Barbell"], "Hip hinge movement, lift weight from ground to standing"),
            ("Romanian Deadlifts", ["hamstrings", "glutes"], ["lower back"], "strength", "intermediate", ["Barbell"], "Hip hinge with slight knee bend, emphasizes hamstrings"),
            ("Sumo Deadlifts", ["hamstrings", "glutes"], ["quadriceps", "adductors"], "strength", "intermediate", ["Barbell"], "Wide stance, hands inside legs"),
            ("Single-Leg Deadlifts", ["hamstrings", "glutes"], ["core"], "strength", "intermediate", ["Dumbbells"], "Balance on one leg, hinge at hip"),
            ("Stiff-Leg Deadlifts", ["hamstrings"], ["glutes", "lower back"], "strength", "intermediate", ["Dumbbells"], "Minimal knee bend, maximum hamstring stretch"),
            
            ("Good Mornings", ["hamstrings", "glutes", "lower back"], ["core"], "strength", "intermediate", ["Barbell"], "Bar on shoulders, hip hinge movement"),
            ("Leg Curls", ["hamstrings"], [], "strength", "beginner", ["Leg Curl Machine"], "Lying or seated, curl heels toward glutes"),
            ("Nordic Curls", ["hamstrings"], ["glutes"], "strength", "advanced", [], "Kneel and lower body forward, eccentric hamstring strengthening"),
            ("Glute Ham Raises", ["hamstrings", "glutes"], ["lower back"], "strength", "advanced", ["GHD Machine"], "Hip extension and knee flexion combined"),
            ("Hip Thrusts", ["glutes"], ["hamstrings"], "strength", "intermediate", ["Barbell", "Bench"], "Shoulders on bench, drive hips up with weight"),
            
            // MARK: - Core Exercises
            ("Plank", ["core", "abs"], ["shoulders"], "endurance", "beginner", [], "Hold static position on forearms and toes, body straight"),
            ("Side Plank", ["obliques", "core"], ["shoulders"], "endurance", "beginner", [], "Side position, hold body straight on one forearm"),
            ("Plank Up-Downs", ["core", "shoulders"], ["triceps"], "strength", "intermediate", [], "Transition from plank to push-up position"),
            ("Plank Jacks", ["core", "abs"], ["shoulders"], "cardio", "intermediate", [], "Jump feet apart and together while in plank"),
            ("Mountain Climbers", ["core", "abs"], ["shoulders"], "cardio", "intermediate", [], "Alternate driving knees to chest in plank position"),
            
            ("Crunches", ["abs"], [], "strength", "beginner", [], "Lift shoulders off ground, contract abdominals"),
            ("Bicycle Crunches", ["abs", "obliques"], [], "strength", "intermediate", [], "Alternating elbow to knee while crunching"),
            ("Dead Bug", ["core"], [], "strength", "beginner", [], "Lying on back, extend opposite arm and leg"),
            ("Russian Twists", ["obliques", "abs"], [], "strength", "intermediate", [], "Seated, lean back, rotate torso side to side"),
            ("Hanging Knee Raises", ["abs"], ["lats"], "strength", "intermediate", ["Pull-up Bar"], "Hang from bar, raise knees to chest"),
            
            ("Ab Wheel Rollouts", ["abs", "core"], ["shoulders"], "strength", "advanced", ["Ab Wheel"], "Roll wheel forward, return to starting position"),
            ("Dragon Flags", ["abs", "core"], [], "strength", "expert", ["Bench"], "Horizontal body position, lower legs while keeping core rigid"),
            ("L-Sits", ["abs", "core"], ["shoulders"], "endurance", "advanced", ["Parallel Bars"], "Hold body in L-shape with straight legs"),
            ("Hollow Body Hold", ["abs", "core"], [], "endurance", "intermediate", [], "Lie on back, hold body in curved position"),
            ("V-Ups", ["abs"], [], "strength", "intermediate", [], "Simultaneous lifting of chest and legs to form V-shape"),
            
            // MARK: - Cardio Exercises
            ("Running", ["full body"], ["calves"], "cardio", "beginner", [], "Continuous rhythmic movement, moderate to high intensity"),
            ("Walking", ["full body"], ["calves"], "cardio", "beginner", [], "Low-impact cardiovascular exercise"),
            ("Jogging", ["full body"], ["calves"], "cardio", "beginner", [], "Moderate pace running, sustainable intensity"),
            ("Sprints", ["full body"], ["calves"], "cardio", "intermediate", [], "High-intensity short-distance running"),
            ("Hill Runs", ["full body"], ["calves"], "cardio", "intermediate", [], "Running uphill for increased intensity"),
            
            ("Jumping Jacks", ["full body"], [], "cardio", "beginner", [], "Jump feet apart while raising arms overhead"),
            ("High Knees", ["quadriceps", "calves"], ["core"], "cardio", "beginner", [], "Run in place lifting knees high"),
            ("Butt Kickers", ["hamstrings", "calves"], [], "cardio", "beginner", [], "Run in place kicking heels to glutes"),
            ("Burpees", ["full body"], [], "cardio", "intermediate", [], "Squat, jump back to plank, jump forward, jump up"),
            ("Bear Crawls", ["shoulders", "core"], ["full body"], "cardio", "intermediate", [], "Crawl forward on hands and feet"),
            
            ("Rowing Machine", ["lats", "legs"], ["biceps", "core"], "cardio", "beginner", ["Rowing Machine"], "Pull handle to chest, extend legs"),
            ("Cycling", ["quadriceps", "glutes"], ["calves"], "cardio", "beginner", ["Bike"], "Pedal at steady or varying intensities"),
            ("Elliptical", ["full body"], [], "cardio", "beginner", ["Elliptical Machine"], "Low-impact total body movement"),
            ("Stair Climbing", ["quadriceps", "glutes"], ["calves"], "cardio", "beginner", ["Stairs"], "Climb stairs at steady pace"),
            ("Battle Ropes", ["shoulders", "core"], ["full body"], "cardio", "intermediate", ["Battle Ropes"], "Wave ropes in various patterns"),
            
            // MARK: - Plyometric Exercises
            ("Box Jumps", ["quadriceps", "glutes"], ["calves"], "plyometric", "intermediate", ["Box"], "Jump up onto box, step down"),
            ("Depth Jumps", ["quadriceps", "glutes"], ["calves"], "plyometric", "advanced", ["Box"], "Step off box, immediately jump upon landing"),
            ("Broad Jumps", ["quadriceps", "glutes"], ["hamstrings"], "plyometric", "intermediate", [], "Horizontal jump for maximum distance"),
            ("Lateral Jumps", ["quadriceps", "glutes"], ["adductors"], "plyometric", "intermediate", [], "Jump side to side over object"),
            ("Single-Leg Hops", ["quadriceps", "glutes"], ["calves"], "plyometric", "intermediate", [], "Hop forward on one leg"),
            
            ("Plyometric Push-ups", ["chest", "triceps"], ["shoulders"], "plyometric", "advanced", [], "Explosive push-up with hands leaving ground"),
            ("Medicine Ball Slams", ["shoulders", "core"], ["full body"], "plyometric", "intermediate", ["Medicine Ball"], "Lift ball overhead, slam down explosively"),
            ("Kettlebell Swings", ["hamstrings", "glutes"], ["core", "shoulders"], "power", "intermediate", ["Kettlebell"], "Explosive hip hinge movement swinging kettlebell to shoulder height"),
            ("Clean and Press", ["full body"], [], "power", "advanced", ["Barbell"], "Explosive lift from ground to overhead in one motion"),
            ("Snatch", ["full body"], [], "power", "expert", ["Barbell"], "Single explosive movement from ground to overhead"),
            
            // MARK: - Flexibility & Mobility
            ("Downward Dog", ["shoulders", "hamstrings"], ["calves"], "flexibility", "beginner", [], "Inverted V-shape, stretch shoulders and hamstrings"),
            ("Child's Pose", ["lower back"], ["shoulders"], "flexibility", "beginner", [], "Kneel and sit back on heels, arms extended forward"),
            ("Cat-Cow Stretch", ["lower back"], ["abs"], "flexibility", "beginner", [], "Alternate between arching and rounding spine"),
            ("Pigeon Pose", ["hip flexors", "glutes"], [], "flexibility", "intermediate", [], "Hip opener, one leg forward, one back"),
            ("Cobra Stretch", ["abs", "hip flexors"], ["chest"], "flexibility", "beginner", [], "Lie prone, push upper body up"),
            
            ("Hip Flexor Stretch", ["hip flexors"], [], "flexibility", "beginner", [], "Lunge position, stretch front of hip"),
            ("Hamstring Stretch", ["hamstrings"], [], "flexibility", "beginner", [], "Reach toward toes, stretch back of legs"),
            ("Quad Stretch", ["quadriceps"], [], "flexibility", "beginner", [], "Pull heel to glutes, stretch front of thigh"),
            ("Shoulder Rolls", ["shoulders"], [], "flexibility", "beginner", [], "Roll shoulders in circular motion"),
            ("Neck Stretches", ["neck"], [], "flexibility", "beginner", [], "Gentle side-to-side and forward-back movements"),
            
            // MARK: - Functional Movements
            ("Turkish Get-ups", ["full body"], [], "strength", "advanced", ["Kettlebell"], "Complex movement from lying to standing with weight"),
            ("Farmer's Walk", ["forearms", "traps"], ["core"], "strength", "beginner", ["Dumbbells"], "Walk while carrying heavy weights"),
            ("Suitcase Carry", ["core", "forearms"], ["obliques"], "strength", "intermediate", ["Dumbbell"], "Walk carrying weight on one side"),
            ("Overhead Carry", ["shoulders", "core"], [], "strength", "intermediate", ["Kettlebell"], "Walk with weight held overhead"),
            ("Bear Hug Carry", ["core", "arms"], [], "strength", "intermediate", ["Sandbag"], "Carry weight hugged to chest")
        ]
        
        var exercises: [Exercise] = []
        
        for data in exerciseData {
            let exercise = Exercise(context: context)
            exercise.setValue(UUID(), forKey: "id")
            exercise.name = data.name
            exercise.primaryMuscleGroups = data.primary
            exercise.secondaryMuscleGroups = data.secondary
            exercise.exerciseType = data.type
            exercise.difficultyLevel = data.difficulty
            exercise.equipmentRequired = data.equipment
            exercise.instructions = data.instructions
            exercise.isCustom = false
            exercise.createdAt = Date()
            exercise.updatedAt = Date()
            
            exercises.append(exercise)
        }
        
        return exercises
    }
    
    // MARK: - Workout Template Data
    
    /// Generate professional workout templates
    static func generateWorkoutTemplates(context: NSManagedObjectContext, exercises: [Exercise]) -> [WorkoutTemplate] {
        let templateData: [(name: String, description: String, category: String, difficulty: String, duration: Int, exercises: [String], muscleGroups: [String])] = [
            
            // MARK: - Beginner Templates
            ("Full Body Basics", "Perfect introduction to strength training with fundamental movements", "strength", "beginner", 30, 
             ["Bodyweight Squats", "Push-ups", "Plank", "Glute Ham Raises"], 
             ["quadriceps", "glutes", "chest", "triceps", "core"]),
            
            ("Bodyweight Starter", "No equipment needed - build strength using your body weight", "bodyweight", "beginner", 25,
             ["Bodyweight Squats", "Push-ups", "Lunges", "Plank", "Jumping Jacks"],
             ["full_body"]),
            
            ("Cardio Kickstart", "Heart-pumping workout to build cardiovascular endurance", "cardio", "beginner", 20,
             ["Jumping Jacks", "High Knees", "Butt Kickers", "Mountain Climbers", "Walking"],
             ["full_body"]),
            
            // MARK: - Intermediate Templates  
            ("Upper/Lower Split A", "Focus on upper body strength with compound movements", "strength", "intermediate", 45,
             ["Bench Press", "Bent-Over Barbell Row", "Overhead Press", "Pull-ups", "Dips"],
             ["chest", "lats", "shoulders", "triceps", "biceps"]),
            
            ("Upper/Lower Split B", "Lower body power and strength development", "strength", "intermediate", 45,
             ["Back Squats", "Romanian Deadlifts", "Lunges", "Leg Press", "Calf Raises"],
             ["quadriceps", "hamstrings", "glutes", "calves"]),
            
            ("Push Day Power", "Target all pushing muscles in one intensive session", "strength", "intermediate", 50,
             ["Bench Press", "Overhead Press", "Dips", "Lateral Raises", "Tricep Pushdowns"],
             ["chest", "shoulders", "triceps"]),
            
            ("Pull Day Strength", "Complete pulling movement workout", "strength", "intermediate", 50,
             ["Pull-ups", "Bent-Over Barbell Row", "Lat Pulldowns", "Bicep Curls", "Face Pulls"],
             ["lats", "rhomboids", "biceps", "traps"]),
            
            ("Leg Day Intense", "Comprehensive lower body strength and power", "strength", "intermediate", 55,
             ["Back Squats", "Conventional Deadlifts", "Bulgarian Split Squats", "Hip Thrusts", "Calf Raises"],
             ["quadriceps", "hamstrings", "glutes", "calves"]),
            
            ("HIIT Burner", "High-intensity interval training for maximum results", "hiit", "intermediate", 30,
             ["Burpees", "Jump Squats", "Mountain Climbers", "Battle Ropes", "Box Jumps"],
             ["full_body"]),
            
            // MARK: - Advanced Templates
            ("Powerlifting Focus", "Competition-style powerlifting movements", "powerlifting", "advanced", 75,
             ["Back Squats", "Bench Press", "Conventional Deadlifts", "Overhead Press", "Bent-Over Barbell Row"],
             ["quadriceps", "chest", "hamstrings", "shoulders", "lats"]),
            
            ("Athletic Performance", "Sport-specific movements for athletic development", "crosstraining", "advanced", 60,
             ["Clean and Press", "Box Jumps", "Battle Ropes", "Turkish Get-ups", "Broad Jumps"],
             ["full_body"]),
            
            ("Bodybuilding Split - Chest", "Hypertrophy-focused chest development", "strength", "advanced", 60,
             ["Bench Press", "Incline Bench Press", "Dumbbell Flyes", "Dips", "Push-ups"],
             ["chest", "triceps", "shoulders"]),
            
            ("Bodybuilding Split - Back", "Complete back development for mass and width", "strength", "advanced", 60,
             ["Pull-ups", "Bent-Over Barbell Row", "Lat Pulldowns", "T-Bar Row", "Reverse Flyes"],
             ["lats", "rhomboids", "traps", "biceps"]),
            
            // MARK: - Specialized Templates
            ("Yoga Flow Basics", "Gentle introduction to yoga movements and stretches", "yoga", "beginner", 35,
             ["Downward Dog", "Child's Pose", "Cat-Cow Stretch", "Cobra Stretch", "Pigeon Pose"],
             ["full_body"]),
            
            ("Mobility & Recovery", "Focus on flexibility and movement quality", "stretching", "beginner", 25,
             ["Hip Flexor Stretch", "Hamstring Stretch", "Shoulder Rolls", "Cat-Cow Stretch", "Pigeon Pose"],
             ["full_body"]),
            
            ("Core Crusher", "Intensive core strengthening workout", "strength", "intermediate", 20,
             ["Plank", "Dead Bug", "Russian Twists", "Hanging Knee Raises", "Mountain Climbers"],
             ["abs", "obliques", "core"]),
            
            ("Functional Fitness", "Real-world movement patterns for daily life", "crosstraining", "intermediate", 40,
             ["Turkish Get-ups", "Farmer's Walk", "Kettlebell Swings", "Lunges", "Bear Crawls"],
             ["full_body"]),
            
            ("Plyometric Power", "Explosive movements for athletic power development", "plyometric", "advanced", 35,
             ["Box Jumps", "Plyometric Push-ups", "Medicine Ball Slams", "Broad Jumps", "Depth Jumps"],
             ["full_body"]),
            
            // MARK: - Quick Workouts
            ("15-Minute Express", "Quick but effective full-body workout", "general", "intermediate", 15,
             ["Burpees", "Jump Squats", "Push-ups", "Mountain Climbers", "Plank"],
             ["full_body"]),
            
            ("Lunch Break Blast", "Perfect for a midday energy boost", "hiit", "intermediate", 12,
             ["Jumping Jacks", "Bodyweight Squats", "Push-ups", "High Knees", "Plank"],
             ["full_body"]),
            
            ("Morning Energizer", "Start your day with movement and energy", "general", "beginner", 10,
             ["Jumping Jacks", "Bodyweight Squats", "Shoulder Rolls", "Cat-Cow Stretch", "Walking"],
             ["full_body"])
        ]
        
        var templates: [WorkoutTemplate] = []
        
        for data in templateData {
            let template = WorkoutTemplate(context: context)
            template.setValue(UUID(), forKey: "id")
            template.name = data.name
            template.templateDescription = data.description
            template.category = data.category
            template.difficultyLevel = data.difficulty
            template.estimatedDuration = Int32(data.duration)
            template.targetMuscleGroups = data.muscleGroups
            template.isPublic = true
            template.createdAt = Date()
            template.updatedAt = Date()
            
            // Find and add exercises
            for exerciseName in data.exercises {
                if let exercise = exercises.first(where: { $0.name == exerciseName }) {
                    let templateExercise = TemplateExercise(context: context)
                    templateExercise.setValue(UUID(), forKey: "id")
                    templateExercise.exercise = exercise
                    templateExercise.template = template
                    templateExercise.orderIndex = Int32(data.exercises.firstIndex(of: exerciseName) ?? 0)
                    templateExercise.sets = data.difficulty == "beginner" ? 2 : (data.difficulty == "advanced" ? 4 : 3)
                    templateExercise.reps = exercise.exerciseType == "endurance" ? 20 : (exercise.exerciseType == "strength" ? 10 : 12)
                    templateExercise.weight = exercise.exerciseType == "strength" ? 50.0 : 0.0
                    templateExercise.restTime = exercise.exerciseType == "cardio" ? 30 : 60
                }
            }
            
            templates.append(template)
        }
        
        return templates
    }
    
    // MARK: - Equipment Data
    
    /// Generate comprehensive equipment database  
    static func generateEquipmentCategories() -> [String: [String]] {
        return [
            "Bodyweight": [
                "No Equipment"
            ],
            "Free Weights": [
                "Barbell",
                "Dumbbells", 
                "Kettlebell",
                "Medicine Ball",
                "Weight Plates"
            ],
            "Machines": [
                "Cable Machine",
                "Leg Press Machine",
                "Leg Extension Machine", 
                "Leg Curl Machine",
                "Lat Pulldown Machine",
                "Seated Calf Raise Machine",
                "Hack Squat Machine",
                "Rowing Machine",
                "Elliptical Machine"
            ],
            "Cardio": [
                "Treadmill",
                "Bike", 
                "Rowing Machine",
                "Elliptical Machine",
                "Stair Climber"
            ],
            "Functional": [
                "Battle Ropes",
                "Suspension Trainer",
                "Resistance Bands",
                "Agility Ladder",
                "Speed Rope",
                "Foam Roller"
            ],
            "Accessories": [
                "Bench",
                "Incline Bench", 
                "Decline Bench",
                "Squat Rack",
                "Pull-up Bar",
                "Parallel Bars",
                "Preacher Bench",
                "Box",
                "Ab Wheel",
                "Yoga Mat"
            ],
            "Specialty": [
                "T-Bar",
                "GHD Machine", 
                "Sandbag",
                "Chains",
                "Bands"
            ]
        ]
    }
}
