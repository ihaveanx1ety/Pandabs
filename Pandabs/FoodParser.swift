// Project author: Sid Reddy

import Foundation

struct ParsedFood: Identifiable, Hashable {
    var id = UUID()
    var text: String
    var food: Food?
    var qty: Double
    /// The unit couldn't be converted for this food, so the amount deserves a glance.
    var unsure = false
}

/// Turns "2 eggs, 1 slice sourdough and 1 tbsp butter" into foods. Runs fully on device.
enum FoodParser {
    private static let words: [String: Double] = ["a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "half": 0.5, "couple": 2, "½": 0.5, "¼": 0.25, "¾": 0.75, "double": 2]
    private static let mass: [String: Double] = ["g": 1, "gram": 1, "grams": 1, "kg": 1000, "oz": 28.35, "ounce": 28.35, "ounces": 28.35, "lb": 453.6, "lbs": 453.6, "pound": 453.6, "ml": 1]
    private static let volume: [String: Double] = ["tsp": 1, "teaspoon": 1, "teaspoons": 1, "tbsp": 3, "tablespoon": 3, "tablespoons": 3, "cup": 48, "cups": 48]
    private static let counts: Set<String> = ["slice", "slices", "piece", "pieces", "scoop", "scoops", "can", "cans", "bowl", "bowls", "glass", "glasses", "handful", "handfuls", "bar", "bars", "serving", "servings", "large", "medium", "small", "whole", "link", "links", "square", "squares", "pack", "packs", "bag", "bags", "roll", "rolls", "strip", "strips"]
    private static let filler: Set<String> = ["of", "some", "the", "with", "my", "had", "i", "ate", "and", "plus"]

    static func parse(_ text: String, foods: [Food]) -> [ParsedFood] {
        text.lowercased()
            .components(separatedBy: CharacterSet(charactersIn: ",\n+;"))
            .flatMap { splitJoined($0, foods) }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { parseOne($0, foods) }
    }

    /// Splits on "and"/"with" unless the whole phrase is itself a food, such as "mac and cheese".
    private static func splitJoined(_ s: String, _ foods: [Food]) -> [String] {
        let name = amount(s).name
        if foods.contains(where: { names($0).contains(name) }) { return [s] }
        return s.replacingOccurrences(of: " with ", with: " and ").components(separatedBy: " and ")
    }

    private static func names(_ f: Food) -> [String] { [f.name.lowercased()] + f.aliases }

    private static func number(_ s: String) -> Double? {
        if let v = words[s] { return v }
        let p = s.split(separator: "/")
        if p.count == 2, let a = Double(p[0]), let b = Double(p[1]), b > 0 { return a / b }
        return Double(s).flatMap { $0.isFinite && $0 >= 0 ? $0 : nil }
    }

    static func amount(_ s: String) -> (qty: Double, unit: String?, name: String) {
        // "150g" -> "150 g"
        let spaced = s.replacingOccurrences(of: #"(\d)([a-z])"#, with: "$1 $2", options: .regularExpression)
        var t = spaced.split(separator: " ").map(String.init)
        while let f = t.first, filler.contains(f) { t.removeFirst() }
        var qty: Double?
        // "2% milk" is a name, not an amount; Double("2%") is nil so it survives here.
        while let f = t.first, let n = number(f) {
            if let q = qty { qty = (n < 1 && f != "half") ? q + n : q * n } else { qty = n }
            t.removeFirst()
            if t.first == "a" || t.first == "of" { t.removeFirst() }
        }
        var unit: String?
        if let f = t.first, t.count > 1, mass[f] != nil || volume[f] != nil || counts.contains(f) { unit = f; t.removeFirst() }
        while let f = t.first, filler.contains(f) { t.removeFirst() }
        return (qty ?? 1, unit, t.joined(separator: " "))
    }

    private static func parseOne(_ s: String, _ foods: [Food]) -> ParsedFood {
        let a = amount(s)
        guard let food = search(a.name, foods).first else { return ParsedFood(text: s, food: nil, qty: a.qty) }
        let (qty, unsure) = servings(a.qty, a.unit, food)
        return ParsedFood(text: s, food: food, qty: qty, unsure: unsure)
    }

    static func servings(_ qty: Double, _ unit: String?, _ food: Food) -> (Double, Bool) {
        guard let unit else {
            // "chicken" with no amount: one 100 g serving, but worth a look.
            return (qty, food.serving == "100 g")
        }
        if let g = mass[unit] {
            guard let per = food.grams, per > 0 else { return (qty, true) }
            return (qty * g / per, false)
        }
        if let v = volume[unit] {
            let base = amount(food.serving + " x")
            if let u = base.unit, let bv = volume[u], base.qty > 0 { return (qty * v / (bv * base.qty), false) }
            return (qty, true)
        }
        let same = food.serving.contains(unit.hasSuffix("s") ? String(unit.dropLast()) : unit)
        return (qty, !same && unit != "whole" && !unit.hasPrefix("serving") && !unit.hasPrefix("piece"))
    }

    static func search(_ query: String, _ foods: [Food]) -> [Food] {
        let q = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return [] }
        let qt = tokens(q)
        guard !qt.isEmpty else { return [] }
        return foods.enumerated().compactMap { i, f -> (Food, Double, Int)? in
            var best = 0.0
            for n in names(f) {
                if n == q { best = 100; break }
                let nt = tokens(n)
                let hits = qt.filter { a in nt.contains { $0 == a || (a.count > 2 && $0.hasPrefix(a)) } }.count
                guard hits == qt.count || (hits > 0 && hits == nt.count) else { continue }
                best = max(best, 50 * Double(hits) / Double(qt.count) + 30 * Double(hits) / Double(max(1, nt.count)) + (n.hasPrefix(q) ? 10 : 0))
            }
            return best > 0 ? (f, best, i) : nil
        }
        .sorted { $0.1 == $1.1 ? $0.2 < $1.2 : $0.1 > $1.1 }
        .map(\.0)
    }

    private static func tokens(_ s: String) -> [String] {
        s.split { !($0.isLetter || $0.isNumber || $0 == "%") }.map { w in
            w.count > 3 && w.hasSuffix("s") && !w.hasSuffix("ss") ? String(w.dropLast()) : String(w)
        }
    }
}
