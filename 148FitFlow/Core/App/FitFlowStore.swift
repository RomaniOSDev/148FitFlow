import Foundation
import Combine

struct WorkoutExercise: Identifiable, Hashable {
    let id: UUID
    var name: String
    /// Sets (number or range as text).
    var sets: String
    /// Reps, duration, or distance (e.g. "12", "45 sec", "400 m").
    var reps: String
    /// Load or "Bodyweight".
    var weight: String
    /// Rest between sets in seconds (text for flexibility).
    var restSeconds: String
    var notes: String

    init(
        id: UUID = UUID(),
        name: String = "",
        sets: String = "3",
        reps: String = "12",
        weight: String = "",
        restSeconds: String = "60",
        notes: String = ""
    ) {
        self.id = id
        self.name = name
        self.sets = sets
        self.reps = reps
        self.weight = weight
        self.restSeconds = restSeconds
        self.notes = notes
    }
}

struct WorkoutPlan: Identifiable, Hashable {
    let id: UUID
    var name: String
    var duration: String
    var calories: String
    var level: String
    var category: String
    var notes: String
    var equipment: String
    /// Target focus, e.g. "Full body", "Legs", "Core".
    var focus: String
    var exercises: [WorkoutExercise]

    init(
        id: UUID = UUID(),
        name: String,
        duration: String,
        calories: String,
        level: String,
        category: String,
        notes: String = "",
        equipment: String = "",
        focus: String = "",
        exercises: [WorkoutExercise] = []
    ) {
        self.id = id
        self.name = name
        self.duration = duration
        self.calories = calories
        self.level = level
        self.category = category
        self.notes = notes
        self.equipment = equipment
        self.focus = focus
        self.exercises = exercises
    }
}

final class FitFlowStore: ObservableObject {
    @Published var savedPlans: Set<UUID> = []
    @Published var completedPlans: Set<UUID> = []
    @Published var darkThemeEnabled = false
    @Published var notificationsEnabled = true

    @Published var favoriteEventIDs: Set<UUID> = []
    @Published var eventOddSelections: [UUID: UUID] = [:]
    @Published var playingEventID: UUID?
    @Published var eventReminders: Set<UUID> = []

    @Published var workoutTargetPerWeek: Int = 4
    @Published var caloriesTargetPerDay: Int = 2200

    /// Live and planned event cards (Home LIVE, Live/Plan).
    @Published var events: [EventCardModel] = EventCardModel.seedEvents

    /// Stable IDs so references from favorites stay valid across launches if we add persistence later.
    @Published var plans: [WorkoutPlan] = WorkoutPlan.seedPlans

    func addWorkout(_ plan: WorkoutPlan) {
        plans.append(plan)
    }

    func updateWorkout(_ plan: WorkoutPlan) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else { return }
        plans[index] = plan
    }

    func deleteWorkout(id: UUID) {
        plans.removeAll { $0.id == id }
        savedPlans.remove(id)
        completedPlans.remove(id)
    }

    func isSaved(_ plan: WorkoutPlan) -> Bool {
        savedPlans.contains(plan.id)
    }

    func toggleSaved(_ plan: WorkoutPlan) {
        if savedPlans.contains(plan.id) {
            savedPlans.remove(plan.id)
        } else {
            savedPlans.insert(plan.id)
        }
    }

    func startAllSaved() {
        completedPlans.formUnion(savedPlans)
        savedPlans.removeAll()
    }

    func toggleEventFavorite(_ eventID: UUID) {
        if favoriteEventIDs.contains(eventID) {
            favoriteEventIDs.remove(eventID)
        } else {
            favoriteEventIDs.insert(eventID)
        }
    }

    func isEventFavorite(_ eventID: UUID) -> Bool {
        favoriteEventIDs.contains(eventID)
    }

    func selectOdd(eventID: UUID, oddID: UUID) {
        eventOddSelections[eventID] = oddID
    }

    func selectedOdd(forEvent eventID: UUID) -> UUID? {
        eventOddSelections[eventID]
    }

    func setPlayingEvent(_ id: UUID?) {
        playingEventID = id
    }

    func toggleEventReminder(_ eventID: UUID) {
        if eventReminders.contains(eventID) {
            eventReminders.remove(eventID)
        } else {
            eventReminders.insert(eventID)
        }
    }

    func addEvent(_ event: EventCardModel) {
        events.append(event)
    }

    func removeEvent(id: UUID) {
        events.removeAll { $0.id == id }
        favoriteEventIDs.remove(id)
        eventOddSelections.removeValue(forKey: id)
        eventReminders.remove(id)
        if playingEventID == id {
            playingEventID = nil
        }
    }
}

extension WorkoutPlan {
    static var seedPlans: [WorkoutPlan] {
        let id1 = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
        let id2 = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let id3 = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

        let c4 = UUID(uuidString: "C4000001-0000-4000-8000-000000000001")!
        let c5 = UUID(uuidString: "C4000001-0000-4000-8000-000000000002")!
        let c6 = UUID(uuidString: "C4000001-0000-4000-8000-000000000003")!
        let c7 = UUID(uuidString: "C4000001-0000-4000-8000-000000000004")!
        let c8 = UUID(uuidString: "C4000001-0000-4000-8000-000000000005")!

        let s4 = UUID(uuidString: "A5400001-0000-4000-8000-000000000001")!
        let s5 = UUID(uuidString: "A5400001-0000-4000-8000-000000000002")!
        let s6 = UUID(uuidString: "A5400001-0000-4000-8000-000000000003")!
        let s7 = UUID(uuidString: "A5400001-0000-4000-8000-000000000004")!
        let s8 = UUID(uuidString: "A5400001-0000-4000-8000-000000000005")!

        let r4 = UUID(uuidString: "B5400001-0000-4000-8000-000000000001")!
        let r5 = UUID(uuidString: "B5400001-0000-4000-8000-000000000002")!
        let r6 = UUID(uuidString: "B5400001-0000-4000-8000-000000000003")!
        let r7 = UUID(uuidString: "B5400001-0000-4000-8000-000000000004")!
        let r8 = UUID(uuidString: "B5400001-0000-4000-8000-000000000005")!

        return [
            WorkoutPlan(
                id: id1,
                name: "HIIT Burner",
                duration: "28 min",
                calories: "340 kcal",
                level: "Hard",
                category: "Cardio",
                notes: "Warm up 5 min before. Keep intensity high; rest only as listed.",
                equipment: "Mat, timer",
                focus: "Full body · cardio",
                exercises: [
                    WorkoutExercise(name: "Jumping jacks", sets: "3", reps: "45 sec", weight: "", restSeconds: "30", notes: ""),
                    WorkoutExercise(name: "Burpees", sets: "4", reps: "10", weight: "", restSeconds: "45", notes: "Full extension at top"),
                    WorkoutExercise(name: "High knees", sets: "3", reps: "30 sec", weight: "", restSeconds: "30", notes: "Drive knees to hip height")
                ]
            ),
            WorkoutPlan(
                id: c4,
                name: "Road tempo run",
                duration: "35 min",
                calories: "380 kcal",
                level: "Medium",
                category: "Cardio",
                notes: "Easy warm-up, steady tempo block, cool-down jog. Adjust pace to feel slightly breathless but controlled.",
                equipment: "Running shoes",
                focus: "Running · endurance",
                exercises: [
                    WorkoutExercise(name: "Walk / jog warm-up", sets: "1", reps: "8 min", weight: "", restSeconds: "0", notes: "Gradually increase pace"),
                    WorkoutExercise(name: "Tempo run", sets: "1", reps: "18 min", weight: "", restSeconds: "0", notes: "Comfortably hard, conversation difficult"),
                    WorkoutExercise(name: "Easy jog cool-down", sets: "1", reps: "9 min", weight: "", restSeconds: "0", notes: "Bring heart rate down")
                ]
            ),
            WorkoutPlan(
                id: c5,
                name: "Spin surge",
                duration: "40 min",
                calories: "420 kcal",
                level: "Hard",
                category: "Cardio",
                notes: "Indoor bike or outdoor ride. Match resistance so cadence stays controlled on hard blocks.",
                equipment: "Bike or trainer",
                focus: "Cycling · intervals",
                exercises: [
                    WorkoutExercise(name: "Easy spin", sets: "1", reps: "10 min", weight: "", restSeconds: "0", notes: "Low resistance"),
                    WorkoutExercise(name: "Seated climb repeats", sets: "5", reps: "3 min hard", weight: "", restSeconds: "90", notes: "Moderate cadence"),
                    WorkoutExercise(name: "Fast spin flush", sets: "1", reps: "5 min", weight: "", restSeconds: "0", notes: "Light gear, high cadence")
                ]
            ),
            WorkoutPlan(
                id: c6,
                name: "Stair climb blast",
                duration: "22 min",
                calories: "260 kcal",
                level: "Hard",
                category: "Cardio",
                notes: "Use stairs or machine. Hold the rail only for balance if needed.",
                equipment: "Stairs or step machine",
                focus: "Legs · conditioning",
                exercises: [
                    WorkoutExercise(name: "March warm-up", sets: "1", reps: "3 min", weight: "", restSeconds: "0", notes: "Easy steps"),
                    WorkoutExercise(name: "Power steps", sets: "6", reps: "2 min", weight: "", restSeconds: "60", notes: "Drive through heels"),
                    WorkoutExercise(name: "Side step-up switches", sets: "3", reps: "12 each", weight: "", restSeconds: "45", notes: "Controlled landing")
                ]
            ),
            WorkoutPlan(
                id: c7,
                name: "Jump rope circuit",
                duration: "24 min",
                calories: "290 kcal",
                level: "Medium",
                category: "Cardio",
                notes: "Sub marching or shadow boxing if rope isn’t available.",
                equipment: "Jump rope (optional)",
                focus: "Coordination · cardio",
                exercises: [
                    WorkoutExercise(name: "Basic bounce", sets: "4", reps: "45 sec", weight: "", restSeconds: "30", notes: "Soft knees"),
                    WorkoutExercise(name: "High knees skip", sets: "4", reps: "30 sec", weight: "", restSeconds: "30", notes: "Or high knees without rope"),
                    WorkoutExercise(name: "Boxer shuffle", sets: "3", reps: "60 sec", weight: "", restSeconds: "30", notes: "Stay light on feet")
                ]
            ),
            WorkoutPlan(
                id: c8,
                name: "Aqua cardio primer",
                duration: "30 min",
                calories: "240 kcal",
                level: "Easy",
                category: "Cardio",
                notes: "Pool lane work — build smooth strokes before harder swim sets.",
                equipment: "Pool",
                focus: "Swimming · aerobic base",
                exercises: [
                    WorkoutExercise(name: "Easy freestyle", sets: "1", reps: "8 min", weight: "", restSeconds: "0", notes: "Long strokes"),
                    WorkoutExercise(name: "Kick board laps", sets: "4", reps: "50 m", weight: "", restSeconds: "30", notes: "Strong flutter kick"),
                    WorkoutExercise(name: "Pull buoy steady state", sets: "1", reps: "10 min", weight: "", restSeconds: "0", notes: "Focus on rotation")
                ]
            ),

            WorkoutPlan(
                id: id2,
                name: "Core Focus",
                duration: "20 min",
                calories: "220 kcal",
                level: "Medium",
                category: "Strength",
                notes: "Control tempo; exhale on exertion.",
                equipment: "Mat only",
                focus: "Core · stability",
                exercises: [
                    WorkoutExercise(name: "Plank", sets: "3", reps: "45 sec", weight: "Bodyweight", restSeconds: "45", notes: "Neutral spine"),
                    WorkoutExercise(name: "Russian twists", sets: "3", reps: "20", weight: "Bodyweight", restSeconds: "40", notes: "Slow rotation"),
                    WorkoutExercise(name: "Leg raises", sets: "3", reps: "12", weight: "", restSeconds: "45", notes: "Lower with control")
                ]
            ),
            WorkoutPlan(
                id: s4,
                name: "Upper push day",
                duration: "38 min",
                calories: "310 kcal",
                level: "Medium",
                category: "Strength",
                notes: "Adjust loads so the last reps feel challenging but clean.",
                equipment: "Dumbbells or barbell, bench optional",
                focus: "Chest · shoulders · triceps",
                exercises: [
                    WorkoutExercise(name: "Bench or floor press", sets: "4", reps: "8", weight: "Moderate", restSeconds: "90", notes: "Full range"),
                    WorkoutExercise(name: "Overhead press", sets: "3", reps: "10", weight: "Light–moderate", restSeconds: "75", notes: "Brace core"),
                    WorkoutExercise(name: "Incline push-ups", sets: "3", reps: "12", weight: "Bodyweight", restSeconds: "60", notes: "Hands elevated if needed"),
                    WorkoutExercise(name: "Triceps dips", sets: "3", reps: "10", weight: "Bodyweight", restSeconds: "60", notes: "Shoulders down and back")
                ]
            ),
            WorkoutPlan(
                id: s5,
                name: "Leg day builder",
                duration: "42 min",
                calories: "360 kcal",
                level: "Hard",
                category: "Strength",
                notes: "Warm up hips and ankles with bodyweight squats first.",
                equipment: "Dumbbells or kettlebell",
                focus: "Quads · glutes · hamstrings",
                exercises: [
                    WorkoutExercise(name: "Goblet squat", sets: "4", reps: "10", weight: "Moderate", restSeconds: "90", notes: "Depth you own"),
                    WorkoutExercise(name: "Romanian deadlift", sets: "4", reps: "8", weight: "Moderate", restSeconds: "90", notes: "Hinge pattern"),
                    WorkoutExercise(name: "Walking lunges", sets: "3", reps: "10 each", weight: "Light", restSeconds: "75", notes: "Tall torso"),
                    WorkoutExercise(name: "Calf raises", sets: "3", reps: "15", weight: "Light", restSeconds: "45", notes: "Pause at top")
                ]
            ),
            WorkoutPlan(
                id: s6,
                name: "Back & shoulders pull",
                duration: "36 min",
                calories: "300 kcal",
                level: "Medium",
                category: "Strength",
                notes: "Pull shoulder blades together on every row variation.",
                equipment: "Dumbbells, pull-up bar optional",
                focus: "Back · rear delts · biceps",
                exercises: [
                    WorkoutExercise(name: "Bent-over row", sets: "4", reps: "10", weight: "Moderate", restSeconds: "75", notes: "Flat back"),
                    WorkoutExercise(name: "Single-arm row", sets: "3", reps: "10 each", weight: "Moderate", restSeconds: "60", notes: "No torso twist"),
                    WorkoutExercise(name: "Face pull or band pull-apart", sets: "3", reps: "15", weight: "Band/light", restSeconds: "45", notes: "External rotation"),
                    WorkoutExercise(name: "Hammer curls", sets: "3", reps: "12", weight: "Light", restSeconds: "45", notes: "Control negative")
                ]
            ),
            WorkoutPlan(
                id: s7,
                name: "Power kettlebell session",
                duration: "32 min",
                calories: "340 kcal",
                level: "Hard",
                category: "Strength",
                notes: "Stop if grip or form breaks — reset between rounds.",
                equipment: "Kettlebell",
                focus: "Full body · power",
                exercises: [
                    WorkoutExercise(name: "Kettlebell swings", sets: "5", reps: "15", weight: "Moderate", restSeconds: "60", notes: "Hip snap"),
                    WorkoutExercise(name: "Goblet squat", sets: "4", reps: "10", weight: "Same KB", restSeconds: "75", notes: "Elbows inside knees"),
                    WorkoutExercise(name: "Single-arm carry", sets: "4", reps: "30 m each", weight: "Heavy", restSeconds: "60", notes: "Walk tall"),
                    WorkoutExercise(name: "Turkish get-up practice", sets: "2", reps: "3 each", weight: "Light", restSeconds: "90", notes: "Slow and precise")
                ]
            ),
            WorkoutPlan(
                id: s8,
                name: "Bodyweight strength circuit",
                duration: "26 min",
                calories: "240 kcal",
                level: "Medium",
                category: "Strength",
                notes: "Move straight through the circuit; rest 60 s between rounds.",
                equipment: "Mat, sturdy chair",
                focus: "Full body · no gym",
                exercises: [
                    WorkoutExercise(name: "Air squat", sets: "4", reps: "15", weight: "Bodyweight", restSeconds: "0", notes: "Circuit round"),
                    WorkoutExercise(name: "Push-up", sets: "4", reps: "12", weight: "Bodyweight", restSeconds: "0", notes: "Knees ok"),
                    WorkoutExercise(name: "Inverted row", sets: "4", reps: "10", weight: "Bodyweight", restSeconds: "0", notes: "Table or bar"),
                    WorkoutExercise(name: "Glute bridge march", sets: "4", reps: "12 each", weight: "Bodyweight", restSeconds: "0", notes: "Squeeze glutes")
                ]
            ),

            WorkoutPlan(
                id: id3,
                name: "Morning Mobility",
                duration: "15 min",
                calories: "110 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Breathe deeply; never force a stretch into pain.",
                equipment: "Mat",
                focus: "Hips · spine · shoulders",
                exercises: [
                    WorkoutExercise(name: "Cat-cow", sets: "2", reps: "10", weight: "", restSeconds: "15", notes: "Sync with breath"),
                    WorkoutExercise(name: "Hip circles", sets: "2", reps: "10 each", weight: "", restSeconds: "20", notes: "Standing, slow circles"),
                    WorkoutExercise(name: "Shoulder rolls", sets: "2", reps: "15", weight: "", restSeconds: "15", notes: "Forward and back")
                ]
            ),
            WorkoutPlan(
                id: r4,
                name: "Sunset yoga flow",
                duration: "28 min",
                calories: "180 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Flow slowly; each pose 4–6 breaths unless noted.",
                equipment: "Mat, optional blocks",
                focus: "Yoga · mobility",
                exercises: [
                    WorkoutExercise(name: "Sun salutation A", sets: "3", reps: "5 rounds", weight: "", restSeconds: "0", notes: "Smooth transitions"),
                    WorkoutExercise(name: "Warrior II series", sets: "2", reps: "60 sec each side", weight: "", restSeconds: "0", notes: "Hips low"),
                    WorkoutExercise(name: "Pigeon pose hold", sets: "2", reps: "90 sec each", weight: "", restSeconds: "0", notes: "Support with blocks"),
                    WorkoutExercise(name: "Savasana", sets: "1", reps: "5 min", weight: "", restSeconds: "0", notes: "Full release")
                ]
            ),
            WorkoutPlan(
                id: r5,
                name: "Pool recovery drills",
                duration: "32 min",
                calories: "210 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Low intensity; focus on clean technique and relaxed breathing.",
                equipment: "Pool, kickboard",
                focus: "Swimming · technique",
                exercises: [
                    WorkoutExercise(name: "Drill: fingertip drag", sets: "4", reps: "25 m", weight: "", restSeconds: "20", notes: "High elbow"),
                    WorkoutExercise(name: "Easy backstroke", sets: "3", reps: "50 m", weight: "", restSeconds: "30", notes: "Continuous rotation"),
                    WorkoutExercise(name: "Breaststroke kick with board", sets: "4", reps: "25 m", weight: "", restSeconds: "25", notes: "Heels to glutes"),
                    WorkoutExercise(name: "Cool-down choice stroke", sets: "1", reps: "100 m", weight: "", restSeconds: "0", notes: "Very easy")
                ]
            ),
            WorkoutPlan(
                id: r6,
                name: "Deep stretch reset",
                duration: "22 min",
                calories: "120 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Hold stretches; no bouncing.",
                equipment: "Mat, strap optional",
                focus: "Flexibility · hips · hamstrings",
                exercises: [
                    WorkoutExercise(name: "Seated forward fold", sets: "2", reps: "60 sec", weight: "", restSeconds: "0", notes: "Soft knees if needed"),
                    WorkoutExercise(name: "Figure-four stretch", sets: "2", reps: "60 sec each", weight: "", restSeconds: "0", notes: "On back"),
                    WorkoutExercise(name: "Side-lying quad stretch", sets: "2", reps: "45 sec each", weight: "", restSeconds: "0", notes: "Knee aligned with hip"),
                    WorkoutExercise(name: "Thread the needle", sets: "2", reps: "45 sec each", weight: "", restSeconds: "0", notes: "Open thoracic spine")
                ]
            ),
            WorkoutPlan(
                id: r7,
                name: "Breath & balance",
                duration: "18 min",
                calories: "85 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Nasal breathing where comfortable.",
                equipment: "Mat",
                focus: "Yoga · breathwork",
                exercises: [
                    WorkoutExercise(name: "Box breathing", sets: "3", reps: "2 min", weight: "", restSeconds: "0", notes: "4-4-4-4 pattern"),
                    WorkoutExercise(name: "Tree pose", sets: "3", reps: "45 sec each", weight: "", restSeconds: "30", notes: "Soft gaze"),
                    WorkoutExercise(name: "Standing figure-eight arms", sets: "2", reps: "90 sec", weight: "", restSeconds: "0", notes: "Fluid shoulders"),
                    WorkoutExercise(name: "Legs-up-the-wall", sets: "1", reps: "6 min", weight: "", restSeconds: "0", notes: "Relax diaphragm")
                ]
            ),
            WorkoutPlan(
                id: r8,
                name: "Foam roll & release",
                duration: "20 min",
                calories: "95 kcal",
                level: "Easy",
                category: "Recovery",
                notes: "Spend extra time on sore spots without sharp pain.",
                equipment: "Foam roller or tennis ball",
                focus: "Myofascial · recovery",
                exercises: [
                    WorkoutExercise(name: "Calves roll", sets: "2", reps: "90 sec each", weight: "", restSeconds: "0", notes: "Cross legs for pressure"),
                    WorkoutExercise(name: "Thoracic extension on roller", sets: "2", reps: "10 slow", weight: "", restSeconds: "0", notes: "Hands behind head"),
                    WorkoutExercise(name: "Glute roll", sets: "2", reps: "90 sec each", weight: "", restSeconds: "0", notes: "Figure-four position"),
                    WorkoutExercise(name: "Breathing in child's pose", sets: "1", reps: "3 min", weight: "", restSeconds: "0", notes: "Wide knees option")
                ]
            )
        ]
    }
}
