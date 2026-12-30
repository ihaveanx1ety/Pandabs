// Project author: Sid Reddy

import Foundation
import SQLite3

/// About 430,000 US packaged foods from USDA FoodData Central (October 2026), read straight from a file in the app.
/// Only the few rows a search needs are loaded, so its size doesn't cost memory or battery.
actor Brands {
    static let shared = Brands(Bundle.main.url(forResource: "brands", withExtension: "db"))
    private let url: URL?
    private var db: OpaquePointer?

    init(_ url: URL?) { self.url = url }

    private func open() -> OpaquePointer? {
        if db == nil, let url, sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READONLY, nil) != SQLITE_OK { sqlite3_close(db); db = nil }
        return db
    }

    func find(barcode: String) -> Food? {
        guard (6...14).contains(barcode.count), barcode.allSatisfy({ $0.isASCII && $0.isNumber }), let code = Int64(barcode) else { return nil }
        var f = run("select * from f where code = ?") { sqlite3_bind_int64($0, 1, code) }.first
        f?.id = barcode
        return f
    }

    func search(_ query: String, limit: Int32 = 8) -> [Food] {
        // Letters and digits only, each quoted, so nothing typed can act as search syntax.
        let words = query.lowercased().prefix(80).split { !$0.isLetter && !$0.isNumber }.prefix(8)
        guard words.contains(where: { $0.count > 2 }) else { return [] }
        let match = words.map { "\"\($0)\"*" }.joined(separator: " ")
        return run("select f.* from s join f on f.code = s.rowid where s match ? order by length(f.name) limit ?") {
            sqlite3_bind_text($0, 1, match, -1, unsafeBitCast(-1, to: sqlite3_destructor_type.self))
            sqlite3_bind_int($0, 2, limit)
        }
    }

    // code, name, serving, grams, kcal, then protein, carbs and fat in tenths of a gram
    private func run(_ sql: String, bind: (OpaquePointer?) -> Void) -> [Food] {
        guard let db = open() else { return [] }
        var q: OpaquePointer?
        defer { sqlite3_finalize(q) }
        guard sqlite3_prepare_v2(db, sql, -1, &q, nil) == SQLITE_OK else { return [] }
        bind(q)
        func text(_ i: Int32) -> String { sqlite3_column_text(q, i).map { String(cString: $0) } ?? "" }
        var out: [Food] = []
        while sqlite3_step(q) == SQLITE_ROW {
            out.append(Food(id: "brand \(sqlite3_column_int64(q, 0))", name: text(1), serving: text(2), grams: sqlite3_column_double(q, 3),
                            macros: Macros(kcal: sqlite3_column_double(q, 4), protein: sqlite3_column_double(q, 5) / 10, carbs: sqlite3_column_double(q, 6) / 10, fat: sqlite3_column_double(q, 7) / 10)))
        }
        return out
    }
}
