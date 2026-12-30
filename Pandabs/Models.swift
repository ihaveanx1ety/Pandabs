// Project author: Sid Reddy

import Foundation

// MARK: Food

struct Macros: Codable, Hashable {
    var kcal = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0
    static func + (a: Macros, b: Macros) -> Macros {
        Macros(kcal: a.kcal + b.kcal, protein: a.protein + b.protein, carbs: a.carbs + b.carbs, fat: a.fat + b.fat)
    }
    static func * (a: Macros, n: Double) -> Macros {
        Macros(kcal: a.kcal * n, protein: a.protein * n, carbs: a.carbs * n, fat: a.fat * n)
    }
}

/// One serving of something. `grams` lets "150 g rice" be converted to servings.
struct Food: Codable, Identifiable, Hashable {
    var id = UUID().uuidString
    var name: String
    var aliases: [String] = []
    var serving: String
    var grams: Double?
    var macros: Macros

    func cleaned() -> Food {
        func c(_ v: Double, _ hi: Double) -> Double { v.isFinite ? min(hi, max(0, v)) : 0 }
        var f = self
        f.id = String(id.prefix(100)); f.name = String(name.prefix(200)); f.serving = String(serving.prefix(80))
        f.aliases = aliases.prefix(20).map { String($0.prefix(80)) }
        f.grams = grams.flatMap { $0.isFinite && $0 > 0 ? min($0, 10000) : nil }
        f.macros = Macros(kcal: c(macros.kcal, 20000), protein: c(macros.protein, 5000), carbs: c(macros.carbs, 5000), fat: c(macros.fat, 5000))
        return f
    }
}

enum Meal: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack
    var id: String { rawValue }
    var title: String { self == .snack ? "Snacks" : rawValue.capitalized }
    var symbol: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.stars.fill"
        case .snack: "carrot.fill"
        }
    }
    static func now(_ date: Date = .now) -> Meal {
        switch Calendar.current.component(.hour, from: date) {
        case 4..<11: .breakfast
        case 11..<15: .lunch
        case 17..<22: .dinner
        default: .snack
        }
    }
}

struct FoodEntry: Codable, Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var meal: Meal
    var food: Food
    var qty: Double
    var total: Macros { food.macros * qty }
}

// MARK: Training

enum Muscle: String, Codable, CaseIterable, Identifiable {
    case chest, back, shoulders, biceps, triceps, quads, hamstrings, glutes, calves, hips, core, neck, cardio
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct Exercise: Codable, Identifiable, Hashable {
    var id = UUID().uuidString
    var name: String
    var primary: Muscle
    var secondary: [Muscle] = []
    var equipment: String
    /// Cardio sets count minutes in place of reps, and have no weight.
    var timed: Bool { primary == .cardio }
}

struct RoutineItem: Codable, Identifiable, Hashable {
    var id = UUID()
    var exerciseID: String
    var sets = 3
    var reps = 10
    /// Superset: go straight into the next exercise with no rest.
    var linked = false
    var note = ""
}

struct Routine: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var items: [RoutineItem]
}

/// A named set of workouts to rotate through.
struct Split: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var about = ""
    var routines: [Routine]
}

struct WorkoutSet: Codable, Identifiable, Hashable {
    var id = UUID()
    var kg = 0.0
    var reps = 10
    var rpe: Double?
    var done = false
    /// Epley estimate. Only meaningful for loaded sets of 12 reps or fewer.
    var oneRepMax: Double? {
        guard done, kg > 0, (1...12).contains(reps) else { return nil }
        return reps == 1 ? kg : kg * (1 + Double(reps) / 30)
    }
}

struct WorkoutExercise: Codable, Identifiable, Hashable {
    var id = UUID()
    var exerciseID: String
    var sets: [WorkoutSet]
    var linked = false
    var note = ""
}

struct Workout: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var start: Date
    var end: Date?
    var exercises: [WorkoutExercise]
    var doneSets: Int { exercises.flatMap(\.sets).filter(\.done).count }
    var volume: Double { exercises.flatMap(\.sets).filter(\.done).reduce(0) { $0 + $1.kg * Double($1.reps) } }
}

// MARK: Profile

struct WeighIn: Codable, Identifiable, Hashable {
    var id = UUID()
    var date: Date
    var kg: Double
}

enum Goal: String, Codable, CaseIterable, Identifiable {
    case lose, maintain, gain
    var id: String { rawValue }
    var title: String {
        switch self {
        case .lose: "Cut"
        case .maintain: "Stay steady"
        case .gain: "Build up"
        }
    }
}

enum BodyFormula: String, Codable, CaseIterable, Identifiable {
    case female, male, average
    var id: String { rawValue }
    var offset: Double {
        switch self {
        case .female: -161
        case .male: 5
        case .average: -78
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case desk, light, active, very
    var id: String { rawValue }
    var title: String {
        switch self {
        case .desk: "Mostly sitting"
        case .light: "On my feet some"
        case .active: "Moving a lot"
        case .very: "Physical job"
        }
    }
    var factor: Double {
        switch self {
        case .desk: 1.3
        case .light: 1.45
        case .active: 1.6
        case .very: 1.8
        }
    }
}

struct Profile: Codable, Hashable {
    var age = 25
    var heightCm = 170.0
    var formula = BodyFormula.average
    var activity = ActivityLevel.light
    var goal = Goal.lose
    /// Calories below maintenance while cutting.
    var deficit = 500.0
    var useLb = true
    var restSeconds = 90
    var targetKcal = 2200.0
    var proteinTarget = 120.0

    var carbTarget: Double { max(0, (targetKcal - proteinTarget * 4 - fatTarget * 9) / 4) }
    var fatTarget: Double { targetKcal * 0.28 / 9 }
}

/// Something to work toward: a bodyweight, or an estimated max on a lift.
struct Target: Codable, Identifiable, Hashable {
    var id = UUID()
    /// nil means bodyweight.
    var exerciseID: String?
    var startKg: Double
    var goalKg: Double
    func progress(_ now: Double) -> Double {
        guard goalKg != startKg else { return now >= goalKg ? 1 : 0 }
        return min(1, max(0, (now - startKg) / (goalKg - startKg)))
    }
}

struct AppData: Codable {
    var onboarded = false
    var profile = Profile()
    var entries: [FoodEntry] = []
    var myFoods: [Food] = []
    var weighIns: [WeighIn] = []
    var exercises: [Exercise] = []
    var splits: [Split] = [Library.mySplit]
    var splitID: UUID?
    var workouts: [Workout] = []
    var active: Workout?
    var restEnd: Date?
    var lastAdjusted: Date?
    var targets: [Target] = []

    /// Forces everything into sane ranges. Used on anything that came from outside the app.
    func cleaned() -> AppData {
        func c(_ v: Double, _ lo: Double, _ hi: Double) -> Double { v.isFinite ? min(hi, max(lo, v)) : lo }
        func text(_ s: String) -> String { String(s.prefix(200)) }
        func food(_ f: Food) -> Food { f.cleaned() }
        func item(_ i: RoutineItem) -> RoutineItem { var i = i; i.sets = min(50, max(1, i.sets)); i.reps = min(999, max(1, i.reps)); i.note = text(i.note); return i }
        func workout(_ w: Workout) -> Workout {
            var w = w
            w.name = text(w.name)
            w.exercises = w.exercises.prefix(100).map { e in
                var e = e
                e.note = text(e.note)
                e.sets = e.sets.prefix(100).map { s in var s = s; s.kg = c(s.kg, 0, 2000); s.reps = min(999, max(0, s.reps)); s.rpe = s.rpe.map { c($0, 1, 10) }; return s }
                return e
            }
            return w
        }
        var d = self
        d.profile.age = min(100, max(13, profile.age))
        d.profile.heightCm = c(profile.heightCm, 100, 250)
        d.profile.deficit = c(profile.deficit, 200, 800)
        d.profile.restSeconds = min(900, max(5, profile.restSeconds))
        d.profile.targetKcal = c(profile.targetKcal, 1000, 10000)
        d.profile.proteinTarget = c(profile.proteinTarget, 0, 500)
        d.entries = entries.map { var e = $0; e.qty = c(e.qty, 0, 10000); e.food = food(e.food); return e }
        d.myFoods = myFoods.map(food)
        d.weighIns = weighIns.map { var w = $0; w.kg = c(w.kg, 20, 500); return w }
        d.exercises = exercises.map { var x = $0; x.name = text(x.name); x.equipment = text(x.equipment); return x }
        d.splits = splits.map { s in var s = s; s.name = text(s.name); s.about = text(s.about); s.routines = s.routines.map { r in var r = r; r.name = text(r.name); r.items = r.items.prefix(100).map(item); return r }; return s }
        d.workouts = workouts.map(workout)
        d.active = active.map(workout)
        if let r = restEnd, r.timeIntervalSinceNow > 900 { d.restEnd = nil }
        d.targets = targets.map { var t = $0; t.startKg = c(t.startKg, 0, 2000); t.goalKg = c(t.goalKg, 0, 2000); return t }
        return d
    }

    var splitIndex: Int? { splits.firstIndex { $0.id == splitID } ?? (splits.isEmpty ? nil : 0) }
    /// Workouts in the split being followed now.
    var routines: [Routine] {
        get { splitIndex.map { splits[$0].routines } ?? [] }
        set { if let i = splitIndex { splits[i].routines = newValue } }
    }
}

extension Profile {
    /// Missing fields fall back to defaults, so a newer app version can always open an older log.
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        age = try c.decodeIfPresent(type(of: age), forKey: .age) ?? age
        heightCm = try c.decodeIfPresent(type(of: heightCm), forKey: .heightCm) ?? heightCm
        formula = try c.decodeIfPresent(type(of: formula), forKey: .formula) ?? formula
        activity = try c.decodeIfPresent(type(of: activity), forKey: .activity) ?? activity
        goal = try c.decodeIfPresent(type(of: goal), forKey: .goal) ?? goal
        deficit = try c.decodeIfPresent(type(of: deficit), forKey: .deficit) ?? deficit
        useLb = try c.decodeIfPresent(type(of: useLb), forKey: .useLb) ?? useLb
        restSeconds = try c.decodeIfPresent(type(of: restSeconds), forKey: .restSeconds) ?? restSeconds
        targetKcal = try c.decodeIfPresent(type(of: targetKcal), forKey: .targetKcal) ?? targetKcal
        proteinTarget = try c.decodeIfPresent(type(of: proteinTarget), forKey: .proteinTarget) ?? proteinTarget
    }
}

extension AppData {
    /// Missing fields fall back to defaults, so a newer app version can always open an older log.
    init(from decoder: Decoder) throws {
        self.init()
        let c = try decoder.container(keyedBy: CodingKeys.self)
        onboarded = try c.decodeIfPresent(type(of: onboarded), forKey: .onboarded) ?? onboarded
        profile = try c.decodeIfPresent(type(of: profile), forKey: .profile) ?? profile
        entries = try c.decodeIfPresent(type(of: entries), forKey: .entries) ?? entries
        myFoods = try c.decodeIfPresent(type(of: myFoods), forKey: .myFoods) ?? myFoods
        weighIns = try c.decodeIfPresent(type(of: weighIns), forKey: .weighIns) ?? weighIns
        exercises = try c.decodeIfPresent(type(of: exercises), forKey: .exercises) ?? exercises
        splits = try c.decodeIfPresent(type(of: splits), forKey: .splits) ?? splits
        splitID = try c.decodeIfPresent(UUID.self, forKey: .splitID)
        workouts = try c.decodeIfPresent(type(of: workouts), forKey: .workouts) ?? workouts
        active = try c.decodeIfPresent(Workout.self, forKey: .active)
        restEnd = try c.decodeIfPresent(Date.self, forKey: .restEnd)
        lastAdjusted = try c.decodeIfPresent(Date.self, forKey: .lastAdjusted)
        targets = try c.decodeIfPresent(type(of: targets), forKey: .targets) ?? targets
    }
}
