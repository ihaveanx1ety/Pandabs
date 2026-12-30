// Project author: Sid Reddy

import Foundation
import SwiftUI
#if os(iOS)
import UserNotifications
#endif

@MainActor
final class Store: ObservableObject {
    @Published var data: AppData { didSet { scheduleSave(); syncLive() } }
    @Published var toast: Toast?
    /// Bumped each time something is logged, so the panda can do a little hop.
    @Published var cheer = 0

    struct Toast: Identifiable { let id = UUID(); var text: String; var undo: (() -> Void)? }

    private let url: URL?
    private var saveTask: Task<Void, Never>?
    /// The file exists but iOS wouldn't let us read it yet. Saving now would wipe it.
    private var unread = false

    /// Pass nil to keep everything in memory.
    init(url: URL?) {
        self.url = url
        data = AppData()
        load()
    }

    /// Ticks the next set, but only if it's still the one the button was showing.
    func tickNext(ifStill id: String) {
        guard let n = nextSet, n.exercise.sets[n.index].id.uuidString == id else { return }
        toggle(set: n.exercise.sets[n.index].id, in: n.exercise.id)
    }

    /// Safe to call often: does nothing unless the first read failed.
    func retryLoad() { if unread { load() } }

    private func load() {
        defer { syncLive() }
        guard let url, FileManager.default.fileExists(atPath: url.path) else { unread = false; return }
        guard let raw = try? Data(contentsOf: url) else { unread = true; return }
        unread = false
        if let d = try? Self.decoder.decode(AppData.self, from: raw) { data = d } else {
            // Never overwrite a file we couldn't understand: set it aside instead.
            try? FileManager.default.moveItem(at: url, to: url.deletingPathExtension().appendingPathExtension("unreadable-\(Int(Date.now.timeIntervalSince1970)).json"))
        }
    }

    static var defaultURL: URL {
        let dir = URL.applicationSupportDirectory
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appending(path: "mugful.json")
    }
    static let encoder = JSONEncoder.log()
    static let decoder: JSONDecoder = { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }()

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            if !Task.isCancelled { self?.save(wait: false) }
        }
    }
    /// Finishes before returning. For when the app is about to be suspended.
    func saveNow() { saveTask?.cancel(); save(wait: true) }

    /// Encoding a long history takes a moment, so it stays off the main thread. The queue is serial: older saves can't land last.
    private let disk = DispatchQueue(label: "save", qos: .utility)
    private func save(wait: Bool) {
        guard let url, !unread else { return }
        let copy = data
        let work: @Sendable () -> Void = { [weak self] in
            do { try JSONEncoder.log().encode(copy).write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen]) }
            catch { DispatchQueue.main.async { self?.toast = Toast(text: "Couldn't save. Is your phone full?") } }
        }
        if wait { disk.sync(execute: work) } else { disk.async(execute: work) }
    }

    func say(_ text: String, undo: (() -> Void)? = nil) {
        withAnimation(.cozy) { toast = Toast(text: text, undo: undo) }
    }

    // MARK: Food

    var allFoods: [Food] { data.myFoods + Library.foods }

    func entries(on day: Date) -> [FoodEntry] {
        data.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }.sorted { $0.date < $1.date }
    }
    func total(on day: Date) -> Macros { entries(on: day).reduce(Macros()) { $0 + $1.total } }

    /// Most recent distinct foods, each with the amount last eaten.
    var recents: [FoodEntry] {
        var seen = Set<String>()
        return Array(data.entries.sorted { $0.date > $1.date }.filter { seen.insert($0.food.name).inserted }.prefix(12))
    }

    func log(_ items: [(Food, Double)], meal: Meal, day: Date) {
        guard !items.isEmpty else { return }
        let cal = Calendar.current
        let t = cal.dateComponents([.hour, .minute, .second], from: .now)
        let date = cal.isDateInToday(day) ? Date.now : cal.date(bySettingHour: t.hour!, minute: t.minute!, second: t.second!, of: day) ?? day
        let new = items.map { FoodEntry(date: date, meal: meal, food: $0.0, qty: $0.1) }
        withAnimation(.cozy) { data.entries += new; cheer += 1 }
        let ids = Set(new.map(\.id))
        say(new.count == 1 ? "\(new[0].food.name) added" : "\(new.count) foods added") { [weak self] in
            self?.data.entries.removeAll { ids.contains($0.id) }
        }
    }

    func delete(_ e: FoodEntry) {
        withAnimation(.cozy) { data.entries.removeAll { $0.id == e.id } }
        say("\(e.food.name) removed") { [weak self] in self?.data.entries.append(e) }
    }

    func copyDay(before day: Date) {
        let prev = Calendar.current.date(byAdding: .day, value: -1, to: day)!
        let new = entries(on: prev).compactMap { e -> FoodEntry? in
            guard let d = Calendar.current.date(byAdding: .day, value: 1, to: e.date) else { return nil }
            return FoodEntry(date: d, meal: e.meal, food: e.food, qty: e.qty)
        }
        guard !new.isEmpty else { say("Nothing logged the day before"); return }
        withAnimation(.cozy) { data.entries += new; cheer += 1 }
        let ids = Set(new.map(\.id))
        say("Copied \(new.count) foods") { [weak self] in self?.data.entries.removeAll { ids.contains($0.id) } }
    }

    // MARK: Weight

    var weight: Double? { data.weighIns.max { $0.date < $1.date }?.kg }

    func weighIn(_ kg: Double) {
        withAnimation(.cozy) {
            data.weighIns.removeAll { Calendar.current.isDateInToday($0.date) }
            data.weighIns.append(WeighIn(date: .now, kg: kg))
        }
        say("Weight saved")
    }

    /// Where a goal stands today, in kg.
    func now(_ t: Target) -> Double { (t.exerciseID.map { best($0) ?? 0 } ?? weight) ?? t.startKg }

    // MARK: Units

    var unit: String { data.profile.useLb ? "lb" : "kg" }
    func shown(_ kg: Double) -> Double { data.profile.useLb ? kg * 2.2046226 : kg }
    func stored(_ v: Double) -> Double { data.profile.useLb ? v / 2.2046226 : v }
    func weightText(_ kg: Double) -> String { shown(kg).tidy }

    // MARK: Training

    var allExercises: [Exercise] { data.exercises + Library.exercises }
    func exercise(_ id: String) -> Exercise {
        allExercises.first { $0.id == id } ?? Exercise(id: id, name: "Deleted exercise", primary: .core, equipment: "")
    }

    func lastSets(_ id: String) -> [WorkoutSet] {
        for w in data.workouts.sorted(by: { $0.start > $1.start }) {
            let s = w.exercises.filter { $0.exerciseID == id }.flatMap(\.sets).filter(\.done)
            if !s.isEmpty { return s }
        }
        return []
    }

    func prefilled(_ id: String, sets: Int, reps: Int) -> [WorkoutSet] {
        let last = lastSets(id)
        return (0..<max(1, sets)).map { i in
            let l = i < last.count ? last[i] : last.last
            return WorkoutSet(kg: l?.kg ?? 0, reps: l?.reps ?? reps)
        }
    }

    /// The routine after the last one done, looping round the split.
    var nextUp: Routine? {
        let names = data.routines.map(\.name)
        guard let last = data.workouts.sorted(by: { $0.start > $1.start }).first(where: { names.contains($0.name) }),
              let i = names.firstIndex(of: last.name) else { return data.routines.first }
        return data.routines[(i + 1) % data.routines.count]
    }

    /// The first unticked set, wherever it is.
    var nextSet: (exercise: WorkoutExercise, index: Int)? {
        for e in data.active?.exercises ?? [] { if let i = e.sets.firstIndex(where: { !$0.done }) { return (e, i) } }
        return nil
    }

    func setText(_ s: WorkoutSet, _ x: Exercise) -> String {
        x.timed ? "\(s.reps) min" : s.kg > 0 ? "\(weightText(s.kg)) \(unit) × \(s.reps)" : "\(s.reps) reps"
    }

    func syncLive() {
        #if os(iOS)
        // The log can't be read while the phone is locked. That isn't the same as having no workout.
        if unread { return }
        guard let w = data.active else { LiveTimer.shared.show(nil, name: "", start: .now); return }
        var s = WorkoutActivity.ContentState(exercise: "All sets done", detail: "Finish when you're ready", restEnd: data.restEnd, done: w.doneSets, total: w.exercises.reduce(0) { $0 + $1.sets.count })
        if let n = nextSet {
            let x = exercise(n.exercise.exerciseID)
            s.exercise = x.name
            s.next = n.exercise.sets[n.index].id.uuidString
            s.detail = "Set \(n.index + 1) of \(n.exercise.sets.count) · \(setText(n.exercise.sets[n.index], x))"
        }
        LiveTimer.shared.show(s, name: w.name, start: w.start)
        #endif
    }

    func start(_ r: Routine?) {
        withAnimation(.cozy) {
            data.active = Workout(name: r?.name ?? "Open workout", start: .now, exercises: (r?.items ?? []).map {
                WorkoutExercise(exerciseID: $0.exerciseID, sets: prefilled($0.exerciseID, sets: $0.sets, reps: $0.reps), linked: $0.linked, note: $0.note)
            })
            data.restEnd = nil
        }
    }

    func toggle(set: UUID, in ex: UUID) {
        #if os(iOS)
        // Ticking a set means typing is over: put the keypad away.
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        #endif
        guard var w = data.active, let i = w.exercises.firstIndex(where: { $0.id == ex }),
              let j = w.exercises[i].sets.firstIndex(where: { $0.id == set }) else { return }
        w.exercises[i].sets[j].done.toggle()
        let done = w.exercises[i].sets[j].done
        // Carry a changed weight forward to the sets still to come.
        if done {
            let s = w.exercises[i].sets[j]
            for k in w.exercises[i].sets.indices where k > j && !w.exercises[i].sets[k].done { w.exercises[i].sets[k].kg = s.kg }
        }
        let superset = w.exercises[i].linked && i + 1 < w.exercises.count
        withAnimation(.cozy) { data.active = w }
        let timed = exercise(w.exercises[i].exerciseID).timed
        if done && !superset && !timed { rest(Double(data.profile.restSeconds)) } else if !done { rest(nil) }
    }

    func rest(_ seconds: Double?) {
        withAnimation(.cozy) { data.restEnd = seconds.map { Date.now.addingTimeInterval($0) } }
        #if os(iOS)
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["rest"])
        guard let seconds, seconds > 0 else { return }
        Task {
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            // Rest may have been skipped while the permission prompt was up.
            guard let left = data.restEnd?.timeIntervalSinceNow, left > 0.5 else { return }
            let c = UNMutableNotificationContent()
            c.title = "Rest's over"
            c.body = "Ready when you are."
            c.sound = .default
            try? await center.add(UNNotificationRequest(identifier: "rest", content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: left, repeats: false)))
        }
        #endif
    }

    /// Returns the saved workout, or nil if no set was ticked.
    func finish() -> Workout? {
        guard var w = data.active else { return nil }
        rest(nil)
        w.end = .now
        w.exercises = w.exercises.map { e in var e = e; e.sets.removeAll { !$0.done }; return e }.filter { !$0.sets.isEmpty }
        withAnimation(.cozy) {
            data.active = nil
            if !w.exercises.isEmpty { data.workouts.append(w); cheer += 1 }
        }
        return w.exercises.isEmpty ? nil : w
    }
    func discard() { rest(nil); withAnimation(.cozy) { data.active = nil } }

    func best(_ id: String, before: Date = .distantFuture) -> Double? {
        data.workouts.filter { $0.start < before }.flatMap(\.exercises).filter { $0.exerciseID == id }.flatMap(\.sets).compactMap(\.oneRepMax).max()
    }
    /// Exercises whose estimated max beat every earlier session.
    func records(in w: Workout) -> [String] {
        w.exercises.compactMap { e in
            guard let now = e.sets.compactMap(\.oneRepMax).max(), let old = best(e.exerciseID, before: w.start), now > old + 0.01 else { return nil }
            return exercise(e.exerciseID).name
        }
    }
    func trained(on day: Date) -> Bool { data.workouts.contains { Calendar.current.isDate($0.start, inSameDayAs: day) } }

    /// The panda copies the first lift.
    func move(_ ids: [String]) -> PandaMove { .of(ids.first.map { exercise($0).primary }) }

    /// Working sets per muscle over the last 7 days. Secondary muscles count half.
    func weeklySets() -> [(Muscle, Double)] {
        let from = Date.now.addingTimeInterval(-7 * 86400)
        var n: [Muscle: Double] = [:]
        for w in data.workouts where w.start > from {
            for e in w.exercises {
                let x = exercise(e.exerciseID)
                if x.timed { continue }
                let c = Double(e.sets.filter(\.done).count)
                n[x.primary, default: 0] += c
                for s in x.secondary { n[s, default: 0] += c / 2 }
            }
        }
        return n.filter { $0.value > 0 }.sorted { $0.value == $1.value ? $0.key.rawValue < $1.key.rawValue : $0.value > $1.value }.map { ($0.key, $0.value) }
    }

    // MARK: Export

    private func write(_ name: String, _ d: Data) -> URL? {
        let u = FileManager.default.temporaryDirectory.appending(path: name)
        return (try? d.write(to: u, options: [.atomic, .completeFileProtection])) == nil ? nil : u
    }
    func exportBackup() -> URL? { (try? Self.encoder.encode(data)).flatMap { write("pandabs-backup.json", $0) } }
    func exportFood() -> URL? {
        let rows = data.entries.sorted { $0.date < $1.date }.map { e in
            [e.date.ISO8601Format(), e.meal.rawValue, e.food.name, e.food.serving, e.qty.tidy, e.total.kcal.tidy, e.total.protein.tidy, e.total.carbs.tidy, e.total.fat.tidy]
        }
        return write("pandabs-food.csv", Self.csv([["date", "meal", "food", "serving", "amount", "kcal", "protein_g", "carbs_g", "fat_g"]] + rows))
    }
    func exportWorkouts() -> URL? {
        var rows = [["date", "workout", "exercise", "set", "weight_\(unit)", "reps", "rpe"]]
        for w in data.workouts.sorted(by: { $0.start < $1.start }) {
            for e in w.exercises {
                for (i, s) in e.sets.enumerated() {
                    rows.append([w.start.ISO8601Format(), w.name, exercise(e.exerciseID).name, "\(i + 1)", weightText(s.kg), "\(s.reps)", s.rpe?.tidy ?? ""])
                }
            }
        }
        return write("pandabs-workouts.csv", Self.csv(rows))
    }
    static func csv(_ rows: [[String]]) -> Data {
        let text = rows.map { $0.map { f in
            // A leading = + - @ would run as a formula in a spreadsheet.
            let safe = f.first.map { "=+-@\t\r".contains($0) && Double(f) == nil } == true ? "'" + f : f
            return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }.joined(separator: ",") }.joined(separator: "\n")
        return Data(text.utf8)
    }
    func clearExports() {
        for n in ["pandabs-backup.json", "pandabs-food.csv", "pandabs-workouts.csv"] { try? FileManager.default.removeItem(at: FileManager.default.temporaryDirectory.appending(path: n)) }
    }
    func restore(from u: URL) -> Bool {
        let ok = u.startAccessingSecurityScopedResource()
        defer { if ok { u.stopAccessingSecurityScopedResource() } }
        let size = (try? u.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
        guard size < 50_000_000, let raw = try? Data(contentsOf: u),
              // Missing fields are allowed when decoding, so make sure this really is one of our backups first.
              let keys = (try? JSONSerialization.jsonObject(with: raw)) as? [String: Any],
              ["profile", "entries", "workouts"].allSatisfy({ keys[$0] != nil }),
              let d = try? Self.decoder.decode(AppData.self, from: raw) else { return false }
        rest(nil)
        data = d.cleaned()
        return true
    }
}

extension JSONEncoder {
    static func log() -> JSONEncoder { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e }
}

extension Double {
    /// Up to one decimal, none when whole: 135, 62.5
    var tidy: String {
        let r = (self * 10).rounded() / 10
        return r == r.rounded() ? String(format: "%.0f", r) : String(format: "%.1f", r)
    }
    var whole: String { rounded().formatted(.number.precision(.fractionLength(0))) }
}

extension Animation {
    static let cozy = Animation.spring(response: 0.45, dampingFraction: 0.78)
}
