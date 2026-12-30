// Project author: Sid Reddy

/// Well-known splits to start from. Each can be edited once added.
extension Library {
    static let popularSplits: [Split] = [
        Split(name: "PPL x Upper Lower", about: "Five days with legs twice and two rest days.", routines: [
            day("Push", [("Incline Smith press", 2, 8), ("Machine chest press", 2, 8), ("Pec deck", 2, 12), ("Lateral raise", 2, 12), ("Triceps pushdown", 2, 12)]),
            day("Pull", [("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Reverse pec deck", 2, 12), ("Seated incline curl", 2, 12), ("Hammer curl", 2, 12)]),
            day("Legs", [("Hack squat", 2, 8), ("Romanian deadlift", 2, 8), ("Leg curl", 2, 12), ("Leg extension", 2, 12), ("Calf raise", 2, 12)]),
            day("Upper", [("Incline Smith press", 2, 8), ("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Lateral raise", 2, 12), ("Preacher curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Lower", [("Leg press", 2, 8), ("Romanian deadlift", 2, 8), ("Leg extension", 2, 12), ("Leg curl", 2, 12), ("Calf raise", 2, 12)]),
        ]),
        Split(name: "PPL x Arnold", about: "Six days with extra shoulder and arm work.", routines: [
            day("Push", [("Incline Smith press", 2, 8), ("Machine chest press", 2, 8), ("Pec deck", 2, 12), ("Lateral raise", 2, 12), ("Triceps pushdown", 2, 12)]),
            day("Pull", [("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Reverse pec deck", 2, 12), ("Seated incline curl", 2, 12), ("Hammer curl", 2, 12)]),
            day("Legs A", [("Hack squat", 2, 8), ("Romanian deadlift", 2, 8), ("Leg curl", 2, 12), ("Leg extension", 2, 12), ("Calf raise", 2, 12)]),
            day("Chest and back", [("Incline Smith press", 2, 8), ("Chest-supported row", 2, 8), ("Machine chest press", 2, 8), ("Lat pulldown", 2, 8), ("Cable fly", 2, 12)]),
            day("Shoulders and arms", [("Dumbbell shoulder press", 2, 8), ("Lateral raise", 2, 12), ("Reverse pec deck", 2, 12), ("Preacher curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Legs B", [("Leg press", 2, 8), ("Romanian deadlift", 2, 8), ("Leg extension", 2, 12), ("Leg curl", 2, 12), ("Calf raise", 2, 12)]),
        ]),
        Split(name: "Upper lower", about: "Four days that hit each muscle twice. Good for most lifters.", routines: [
            day("Upper A", [("Bench press", 3, 8), ("Barbell row", 3, 8), ("Dumbbell shoulder press", 3, 10), ("Lat pulldown", 3, 10), ("Dumbbell curl", 2, 12), ("Triceps pushdown", 2, 12)]),
            day("Lower A", [("Back squat", 3, 8), ("Romanian deadlift", 3, 8), ("Leg press", 3, 10), ("Leg curl", 3, 12), ("Calf raise", 3, 15), ("Cable crunch", 3, 12)]),
            day("Upper B", [("Incline dumbbell press", 3, 10), ("Seated cable row", 3, 10), ("Overhead press", 3, 8), ("Pull-up", 3, 6), ("Hammer curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Lower B", [("Deadlift", 3, 5), ("Walking lunge", 3, 10), ("Leg extension", 3, 12), ("Hip thrust", 3, 10), ("Calf raise", 3, 15), ("Hanging knee raise", 3, 12)]),
        ]),
        Split(name: "Full body", about: "Three days a week for beginners or busy schedules.", routines: [
            day("Full body A", [("Back squat", 3, 8), ("Bench press", 3, 8), ("Seated cable row", 3, 10), ("Lateral raise", 2, 15), ("Leg curl", 2, 12), ("Cable crunch", 2, 12)]),
            day("Full body B", [("Romanian deadlift", 3, 8), ("Overhead press", 3, 8), ("Lat pulldown", 3, 10), ("Goblet squat", 3, 10), ("Push-up", 2, 12), ("Dumbbell curl", 2, 12)]),
            day("Full body C", [("Leg press", 3, 10), ("Incline dumbbell press", 3, 10), ("Dumbbell row", 3, 10), ("Hip thrust", 3, 10), ("Triceps pushdown", 2, 12), ("Hanging knee raise", 2, 12)]),
        ]),
        Split(name: "Arnold split", about: "Six high volume days for lifters with time to recover.", routines: [
            day("Chest and back", [("Bench press", 3, 8), ("Barbell row", 3, 8), ("Incline dumbbell press", 3, 10), ("Pull-up", 3, 8), ("Cable fly", 3, 12), ("Lat pullover", 3, 12)]),
            day("Shoulders and arms", [("Overhead press", 3, 8), ("Lateral raise", 3, 15), ("Reverse pec deck", 3, 15), ("Barbell curl", 3, 10), ("Skullcrusher", 3, 10), ("Hammer curl", 2, 12), ("Triceps pushdown", 2, 12)]),
            day("Legs and core", [("Back squat", 3, 8), ("Romanian deadlift", 3, 8), ("Walking lunge", 3, 10), ("Leg curl", 3, 12), ("Calf raise", 4, 15), ("Hanging knee raise", 3, 12)]),
        ]),
        Split(name: "Glute focus", about: "For building glutes and legs while still training upper body.", routines: [
            day("Glutes and hamstrings", [("Hip thrust", 4, 8), ("Romanian deadlift", 3, 10), ("Leg curl", 3, 12), ("Walking lunge", 3, 10), ("Outer thigh machine", 3, 15)]),
            day("Upper body", [("Lat pulldown", 3, 10), ("Dumbbell shoulder press", 3, 10), ("Seated cable row", 3, 10), ("Incline dumbbell press", 3, 10), ("Lateral raise", 2, 15), ("Face pull", 2, 15)]),
            day("Glutes and quads", [("Back squat", 3, 8), ("Hip thrust", 3, 12), ("Leg press", 3, 12), ("Leg extension", 2, 12), ("Inner thigh machine", 2, 15), ("Outer thigh machine", 3, 15)]),
        ]),
        Split(name: "4-2-1", about: "Four lifting, two cardio and one easy day for balanced fitness.", routines: [
            day("Upper push", [("Bench press", 3, 8), ("Dumbbell shoulder press", 3, 10), ("Incline dumbbell press", 3, 10), ("Lateral raise", 3, 15), ("Triceps pushdown", 3, 12)]),
            day("Lower squat", [("Back squat", 3, 8), ("Leg press", 3, 10), ("Walking lunge", 3, 10), ("Leg extension", 2, 12), ("Calf raise", 3, 15)]),
            day("Upper pull", [("Lat pulldown", 3, 10), ("Barbell row", 3, 8), ("Seated cable row", 3, 10), ("Face pull", 2, 15), ("Dumbbell curl", 3, 12)]),
            day("Lower hinge", [("Romanian deadlift", 3, 8), ("Hip thrust", 3, 10), ("Leg curl", 3, 12), ("Goblet squat", 2, 12), ("Calf raise", 3, 15)]),
            day("Cardio and core", [("Incline walk", 1, 30), ("Cable crunch", 3, 12), ("Russian twist", 2, 20), ("Leg raise", 2, 12)]),
            day("Easy day", [("Incline walk", 1, 20), ("Push-up", 2, 10), ("Goblet squat", 2, 10), ("Leg raise", 2, 10)]),
        ]),
        Split(name: "Bro split", about: "One muscle group a day for people who like five gym visits.", routines: [
            day("Chest day", [("Bench press", 3, 8), ("Incline press", 3, 10), ("Pec deck", 3, 12), ("Cable fly", 3, 12), ("Dip", 2, 10)]),
            day("Back day", [("Deadlift", 3, 5), ("Pull-up", 3, 8), ("Barbell row", 3, 10), ("Lat pulldown", 3, 10), ("Lat pullover", 2, 12)]),
            day("Shoulder day", [("Overhead press", 3, 8), ("Lateral raise", 3, 15), ("Rope lateral raise", 2, 15), ("Reverse pec deck", 3, 15), ("Shoulder shrug", 3, 12)]),
            day("Leg day", [("Back squat", 3, 8), ("Leg press", 3, 10), ("Romanian deadlift", 3, 10), ("Leg extension", 3, 12), ("Leg curl", 3, 12), ("Calf raise", 4, 15)]),
            day("Arm day", [("Barbell curl", 3, 10), ("Skullcrusher", 3, 10), ("Seated incline curl", 3, 12), ("Overhead triceps extension", 3, 12), ("Hammer curl", 2, 12), ("Triceps pushdown", 2, 12)]),
        ]),
        Split(name: "Arnold x Upper Lower", about: "Five days mixing focused arm work with full upper days.", routines: [
            day("Chest and back", [("Incline Smith press", 2, 8), ("Chest-supported row", 2, 8), ("Machine chest press", 2, 8), ("Lat pulldown", 2, 8), ("Cable fly", 2, 12)]),
            day("Shoulders and arms", [("Dumbbell shoulder press", 2, 8), ("Lateral raise", 2, 12), ("Reverse pec deck", 2, 12), ("Preacher curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Legs", [("Hack squat", 2, 8), ("Romanian deadlift", 2, 8), ("Leg curl", 2, 12), ("Leg extension", 2, 12), ("Calf raise", 2, 12)]),
            day("Upper", [("Incline Smith press", 2, 8), ("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Lateral raise", 2, 12), ("Preacher curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Lower", [("Leg press", 2, 8), ("Romanian deadlift", 2, 8), ("Leg extension", 2, 12), ("Leg curl", 2, 12), ("Calf raise", 2, 12)]),
        ]),
        Split(name: "Torso limbs", about: "Four days. Arms get trained fresh, on leg day.", routines: [
            day("Torso", [("Incline Smith press", 2, 8), ("Chest-supported row", 2, 8), ("Lat pulldown", 2, 8), ("Lateral raise", 2, 12), ("Pec deck", 2, 12), ("Cable crunch", 2, 12)]),
            day("Limbs", [("Hack squat", 2, 8), ("Leg curl", 2, 12), ("Leg extension", 2, 12), ("Calf raise", 2, 12), ("Dumbbell curl", 2, 12), ("Triceps pushdown", 2, 12)]),
        ]),
        Split(name: "Front back", about: "Four days. Front of the body, then the back.", routines: [
            day("Front", [("Leg press", 2, 8), ("Leg extension", 2, 12), ("Incline Smith press", 2, 8), ("Dumbbell shoulder press", 2, 8), ("Cable crunch", 2, 12)]),
            day("Back", [("Romanian deadlift", 2, 8), ("Leg curl", 2, 12), ("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Reverse pec deck", 2, 12), ("Calf raise", 2, 12)]),
        ]),
        Split(name: "PHUL", about: "Four days. Heavy first, then higher reps.", routines: [
            day("Upper strength", [("Bench press", 3, 5), ("Barbell row", 3, 5), ("Overhead press", 2, 6), ("Lat pulldown", 2, 12)]),
            day("Lower strength", [("Back squat", 3, 5), ("Romanian deadlift", 3, 6), ("Leg curl", 2, 12), ("Calf raise", 2, 12)]),
            day("Upper size", [("Incline Smith press", 2, 8), ("Lat pulldown", 2, 8), ("Chest-supported row", 2, 8), ("Lateral raise", 2, 12), ("Preacher curl", 2, 12), ("Overhead triceps extension", 2, 12)]),
            day("Lower size", [("Leg press", 2, 8), ("Romanian deadlift", 2, 8), ("Leg extension", 2, 12), ("Leg curl", 2, 12), ("Calf raise", 2, 12)]),
        ]),
    ]
    private static func day(_ name: String, _ items: [(String, Int, Int)]) -> Routine {
        Routine(name: name, items: items.map { RoutineItem(exerciseID: $0.0, sets: $0.1, reps: $0.2, note: $0.0 == "Incline walk" ? walk : "") })
    }
}
