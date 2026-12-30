// Project author: Sid Reddy

import Foundation

/// About 13,000 generic foods from USDA FoodData Central (October 2026), shipped in the app and searched on the phone.
enum USDA {
    struct Row { var lower: String; var line: Substring }

    /// Loaded the first time someone searches, never at launch.
    private static let rows: [Row] = Bundle.main.url(forResource: "usda", withExtension: "txt")
        .flatMap { try? String(contentsOf: $0, encoding: .utf8) }.map(parse) ?? []

    /// Runs off the main thread, so typing never waits for it.
    static func search(_ query: String) async -> [Food] {
        await Task.detached(priority: .userInitiated) { find(query, in: rows) }.value
    }

    // name | serving | grams | kcal | protein | carbs | fat
    static func parse(_ text: String) -> [Row] {
        text.split(separator: "\n").map { l in Row(lower: l.prefix { $0 != "|" }.lowercased(), line: l) }
    }

    static func find(_ query: String, in rows: [Row], limit: Int = 12) -> [Food] {
        let words = query.lowercased().prefix(80).split { !$0.isLetter && !$0.isNumber && $0 != "%" }.prefix(8).map { w in
            w.count > 3 && w.hasSuffix("s") && !w.hasSuffix("ss") ? String(w.dropLast()) : String(w)
        }
        guard let first = words.first, words.contains(where: { $0.count > 2 }) else { return [] }
        var hits: [(Int, Substring)] = []
        for r in rows where words.allSatisfy({ r.lower.contains($0) }) {
            // Best: starts with what was typed. Then whole words over fragments. Then plain short names over long lab ones.
            let parts = r.lower.split { !$0.isLetter && !$0.isNumber && $0 != "%" }
            let whole = words.filter { w in parts.contains { $0 == w || $0.dropLast() == w } }.count
            hits.append(((r.lower.hasPrefix(first) ? 0 : 40) + (words.count - whole) * 60 + r.lower.utf8.count, r.line))
        }
        return hits.sorted { $0.0 < $1.0 }.prefix(limit).compactMap { food($0.1) }
    }

    private static func food(_ line: Substring) -> Food? {
        let p = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard p.count == 7, let g = Double(p[2]), let k = Double(p[3]), let a = Double(p[4]), let b = Double(p[5]), let c = Double(p[6]) else { return nil }
        return Food(id: "usda " + p[0], name: p[0], serving: p[1], grams: g, macros: Macros(kcal: k, protein: a, carbs: b, fat: c))
    }
}
