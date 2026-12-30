// Project author: Sid Reddy

import Foundation

/// Calorie target math. Workout calories are deliberately never added back to the food budget.
enum Coach {
    static let kcalPerKg = 7700.0
    static let floorKcal = 1500.0

    static func startingTarget(_ p: Profile, kg: Double) -> Double {
        let rest = 10 * kg + 6.25 * p.heightCm - 5 * Double(p.age) + p.formula.offset
        return target(maintenance: rest * p.activity.factor, p)
    }

    static func target(maintenance: Double, _ p: Profile) -> Double {
        // Under 18, growing comes first: always eat at maintenance or above.
        let goal = p.age < 18 && p.goal == .lose ? Goal.maintain : p.goal
        let change = switch goal {
        case .lose: -p.deficit
        case .maintain: 0.0
        case .gain: 250.0
        }
        let t = maintenance + change
        return (max(floorKcal, t) / 10).rounded() * 10
    }

    /// 0.8 g per lb of bodyweight.
    static func protein(kg: Double) -> Double { (kg * 2.2046226 * 0.8 / 5).rounded() * 5 }

    struct Insight { var maintenance: Double; var weeklyKg: Double; var suggested: Double; var days: Int }
    enum Status { case learning(foodDays: Int, weighIns: Int); case ready(Insight) }

    static let needDays = 10, needWeighIns = 4

    /// Works out real maintenance from the last 3 weeks of logged intake and weight trend.
    static func review(_ d: AppData, now: Date = .now) -> Status {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let from = cal.date(byAdding: .day, value: -21, to: today)!
        let byDay = Dictionary(grouping: d.entries.filter { $0.date >= from && $0.date < today }) { cal.startOfDay(for: $0.date) }
        // Half-logged days would drag the estimate down, so skip very low ones.
        let days = byDay.values.map { $0.reduce(0) { $0 + $1.total.kcal } }.filter { $0 >= d.profile.targetKcal * 0.5 }
        let w = d.weighIns.filter { $0.date >= from }.sorted { $0.date < $1.date }
        let span = w.isEmpty ? 0 : w.last!.date.timeIntervalSince(w[0].date) / 86400
        guard days.count >= needDays, w.count >= needWeighIns, span >= 9 else {
            return .learning(foodDays: min(days.count, needDays), weighIns: min(w.count, needWeighIns))
        }
        let slope = slopePerDay(w)
        let maintenance = days.reduce(0, +) / Double(days.count) - slope * kcalPerKg
        let ideal = target(maintenance: maintenance, d.profile)
        // Move gently: 150 kcal at most per check-in.
        let step = min(150, max(-150, ideal - d.profile.targetKcal))
        return .ready(Insight(maintenance: maintenance, weeklyKg: slope * 7, suggested: max(floorKcal, d.profile.targetKcal + step), days: days.count))
    }

    static func slopePerDay(_ w: [WeighIn]) -> Double {
        guard w.count > 1 else { return 0 }
        let x = w.map { $0.date.timeIntervalSince(w[0].date) / 86400 }, y = w.map(\.kg)
        let mx = x.reduce(0, +) / Double(x.count), my = y.reduce(0, +) / Double(y.count)
        let den = x.reduce(0) { $0 + ($1 - mx) * ($1 - mx) }
        return den == 0 ? 0 : zip(x, y).reduce(0) { $0 + ($1.0 - mx) * ($1.1 - my) } / den
    }

    /// Smoothed weight, so one salty dinner doesn't look like news.
    static func trend(_ w: [WeighIn]) -> [WeighIn] {
        var avg: Double?
        return w.sorted { $0.date < $1.date }.map { p in
            let v = avg.map { $0 + 0.25 * (p.kg - $0) } ?? p.kg
            avg = v
            return WeighIn(id: p.id, date: p.date, kg: v)
        }
    }
}
