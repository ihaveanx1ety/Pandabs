// Project author: Sid Reddy

import SwiftUI

struct FoodSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    var day: Date
    @State var text = ""
    @State private var meal = Meal.now()
    @State private var amounts: [Int: Double] = [:]
    @State private var custom: Food?
    @State private var scanning = false
    @State private var looking = false
    @State private var note: String?
    @State private var more: [Food] = []
    @State private var brands: [Food] = []
    @FocusState private var typing: Bool

    private var parsed: [ParsedFood] { FoodParser.parse(text, foods: store.allFoods) }

    var body: some View {
        let items = parsed
        // The basic list has nothing, but the big database does: show those instead of "No match".
        let onlyFound = items.count == 1 && items[0].food == nil && !(more.isEmpty && brands.isEmpty)
        VStack(alignment: .leading, spacing: 14) {
            SheetTitle(text: "What did you eat?")
            MealPicker(meal: $meal)
            HStack {
                TextField("2 eggs, 1 slice sourdough, 1 tbsp butter", text: $text, axis: .vertical).lineLimit(1...4).focused($typing)
                if !text.isEmpty {
                    Button { text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Color.soft).frame(width: 44, height: 44).contentShape(.rect) }.buttonStyle(.plain).accessibilityLabel("Clear text").padding(.vertical, -12).padding(.trailing, -10)
                }
            }.field()
            HStack {
                #if os(iOS)
                Button { note = nil; scanning = true } label: { Label("Scan barcode", systemImage: "barcode.viewfinder").chip() }.buttonStyle(Squish())
                #endif
                Button { custom = Food(name: "", serving: "1 serving", macros: Macros()) } label: { Label("Make my own", systemImage: "pencil").chip() }.buttonStyle(Squish())
                if looking { ProgressView() }
            }
            if let note { Text(note).font(.subheadline).foregroundStyle(Color.soft) }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if items.isEmpty { recents } else {
                        if !onlyFound { ForEach(Array(items.enumerated()), id: \.offset) { i, p in row(i, p) } }
                        if items.count == 1 { matches(items[0]) }
                        if onlyFound { found("Brands", brands); found("More foods", more) }
                        else if items.count == 1 { found("More foods", more); found("Brands", brands) }
                        saveAsMeal(items)
                    }
                }
            }.scrollDismissesKeyboard(.interactively)
            if !items.isEmpty && !onlyFound {
                let good = chosen(items)
                let sum = good.reduce(0) { $0 + $1.0.macros.kcal * $1.1 }
                Button("Add \(sum.whole) calories") { store.log(good, meal: meal, day: day); dismiss() }.buttonStyle(BigButton()).disabled(good.isEmpty)
            }
        }
        .sheetLook()
        .onAppear { typing = true }
        .onChange(of: text) { amounts = [:] }
        .task(id: text) {
            let items = parsed
            guard items.count == 1 else { more = []; brands = []; return }
            // Wait for a pause in typing.
            try? await Task.sleep(for: .milliseconds(250))
            if Task.isCancelled { return }
            let name = FoodParser.amount(items[0].text).name
            async let plain = USDA.search(name), packaged = Brands.shared.search(name)
            let (a, b) = await (plain, packaged)
            if !Task.isCancelled { more = a; brands = b }
        }
        .sheet(item: $custom) { CustomFood(food: $0) { f, save in
            if save { store.data.myFoods.removeAll { $0.id == f.id }; store.data.myFoods.insert(f, at: 0) }
            store.log([(f, 1)], meal: meal, day: day); dismiss()
        } }
        #if os(iOS)
        .fullScreenCover(isPresented: $scanning) { ScannerScreen { code in scanning = false; Task { await look(code) } } }
        #endif
    }

    private func chosen(_ items: [ParsedFood]) -> [(Food, Double)] {
        items.enumerated().compactMap { i, p in p.food.map { ($0, amounts[i] ?? p.qty) } }.filter { $0.1 > 0 }
    }

    @ViewBuilder private func saveAsMeal(_ items: [ParsedFood]) -> some View {
        let good = chosen(items)
        if good.count > 1 {
            Button {
                custom = Food(name: "", serving: "1 serving", macros: good.reduce(Macros()) { $0 + $1.0.macros * $1.1 })
            } label: { Label("Save these as one meal", systemImage: "bookmark").font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 44) }.buttonStyle(Squish())
        }
    }

    @ViewBuilder private var recents: some View {
        let list = store.recents
        if list.isEmpty {
            Text("Type what you ate above. Foods you log show up here, ready to add again.").foregroundStyle(Color.soft).padding(.top, 8)
        } else { Text("Tap to add again").font(.headline) }
        ForEach(list) { e in
            Button { store.log([(e.food, e.qty)], meal: meal, day: day); dismiss() } label: {
                line(e.food.name, "\(e.qty.tidy) × \(e.food.serving)", e.total.kcal)
            }.buttonStyle(Squish())
        }
    }

    @ViewBuilder private func row(_ i: Int, _ p: ParsedFood) -> some View {
        if let f = p.food {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(f.name).font(.headline)
                    Spacer()
                    Text((f.macros.kcal * (amounts[i] ?? p.qty)).whole).font(.headline).monospacedDigit().contentTransition(.numericText())
                }
                HStack {
                    Stepped(label: "Amount", value: Binding { amounts[i] ?? p.qty } set: { amounts[i] = $0 }, step: 0.5).frame(width: 150)
                    Text("× \(f.serving)").font(.subheadline).foregroundStyle(Color.soft)
                }
                if p.unsure && amounts[i] == nil { Label("Check this amount", systemImage: "hand.point.up.left.fill").font(.subheadline).foregroundStyle(Color.soft) }
            }.card(14)
        } else {
            HStack {
                Text("No match for “\(p.text)”")
                Spacer()
                Button("Create") { custom = Food(name: p.text, serving: "1 serving", macros: Macros()) }.buttonStyle(Squish()).chip()
            }.card(14)
        }
    }

    @ViewBuilder private func found(_ title: String, _ list: [Food]) -> some View {
        if !list.isEmpty { Text(title).font(.headline).padding(.top, 8) }
        ForEach(list) { f in
            Button { store.log([(f, 1)], meal: meal, day: day); dismiss() } label: { line(f.name, f.serving, f.macros.kcal) }.buttonStyle(Squish())
        }
    }

    @ViewBuilder private func matches(_ p: ParsedFood) -> some View {
        let others = FoodParser.search(FoodParser.amount(p.text).name, store.allFoods).filter { $0.id != p.food?.id }.prefix(8)
        if !others.isEmpty { Text("Or did you mean").font(.headline).padding(.top, 8) }
        ForEach(Array(others)) { f in
            Button { store.log([(f, 1)], meal: meal, day: day); dismiss() } label: { line(f.name, f.serving, f.macros.kcal) }.buttonStyle(Squish())
        }
    }

    private func line(_ a: String, _ b: String, _ k: Double) -> some View {
        HStack {
            VStack(alignment: .leading) { Text(a).multilineTextAlignment(.leading); Text(b).font(.footnote).foregroundStyle(Color.soft) }
            Spacer()
            Text(k.whole).foregroundStyle(Color.soft).monospacedDigit()
            Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(Color.clay)
        }.card(12)
    }

    private func look(_ code: String) async {
        if let mine = store.data.myFoods.first(where: { $0.id == code }) { custom = mine; return }
        if let known = Library.product(barcode: code) { custom = known; return }
        if let known = await Brands.shared.find(barcode: code) { custom = known; return }
        looking = true
        defer { looking = false }
        do {
            if let f = try await OpenFoodFacts.find(code) { custom = f }
            else { custom = Food(id: code, name: "", serving: "1 serving", macros: Macros()); note = "That barcode isn't in the database yet. Add it once and it's saved." }
        } catch { note = "Couldn't look that up. Check your connection, or type the food instead." }
    }
}

struct CustomFood: View {
    @Environment(\.dismiss) private var dismiss
    @State var food: Food
    @State private var save = true
    var add: (Food, Bool) -> Void
    var body: some View {
        VStack(spacing: 14) {
            SheetTitle(text: "Your food")
            ScrollView {
              VStack(alignment: .leading, spacing: 14) {
                TextField("Name", text: $food.name).field()
                TextField("Serving, such as 1 bowl", text: $food.serving).field()
                num("Calories", $food.macros.kcal)
                num("Protein (g)", $food.macros.protein)
                num("Carbs (g)", $food.macros.carbs)
                num("Fat (g)", $food.macros.fat)
                Toggle("Save for next time", isOn: $save).tint(Color.clay)
              }
            }.scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
            Button("Add") {
                if food.name.trimmingCharacters(in: .whitespaces).isEmpty { food.name = "Quick add" }
                add(food, save && food.name != "Quick add"); dismiss()
            }.buttonStyle(BigButton())
        }.sheetLook()
    }
    private func num(_ l: String, _ v: Binding<Double>) -> some View {
        HStack { Text(l); Spacer(); NumberField(label: l, value: v).frame(width: 90).field() }
    }
}

/// Free, open barcode database. Only the barcode number is sent.
enum OpenFoodFacts {
    private struct Reply: Decodable { var product: Product? }
    private struct Product: Decodable { var product_name: String?; var brands: String?; var serving_size: String?; var serving_quantity: Loose?; var nutriments: [String: Loose]? }
    /// The API mixes numbers and strings for the same field.
    private struct Loose: Decodable {
        var v: Double?
        init(from d: Decoder) throws {
            let c = try d.singleValueContainer()
            v = (try? c.decode(Double.self)) ?? (try? c.decode(String.self)).flatMap(Double.init)
        }
    }
    /// Keeps no cookies and no on-disk record of what was scanned.
    private static let session = URLSession(configuration: .ephemeral)
    static func find(_ code: String) async throws -> Food? {
        guard (6...14).contains(code.count), code.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        var r = URLRequest(url: URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=product_name,brands,serving_size,serving_quantity,nutriments")!, timeoutInterval: 12)
        r.setValue("Pandabs/1.0", forHTTPHeaderField: "User-Agent")
        let (data, resp) = try await session.data(for: r)
        let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
        if status == 404 { return nil }
        guard status == 200 else { throw URLError(.badServerResponse) }
        guard data.count < 1_000_000 else { throw URLError(.dataLengthExceedsMaximum) }
        return try parse(data, code)
    }
    static func parse(_ data: Data, _ code: String) throws -> Food? {
        guard let p = try JSONDecoder().decode(Reply.self, from: data).product, let n = p.nutriments, let kcal = n["energy-kcal_100g"]?.v else { return nil }
        let g = p.serving_quantity?.v.flatMap { $0 > 0 ? $0 : nil } ?? 100
        func per(_ k: String) -> Double { ((n[k]?.v ?? 0) * g / 100 * 10).rounded() / 10 }
        let name = [p.brands?.split(separator: ",").first.map(String.init), p.product_name].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
        let f = Food(id: code, name: name.isEmpty ? "Scanned food" : name, serving: g == 100 && p.serving_quantity?.v == nil ? "100 g" : p.serving_size ?? "\(g.tidy) g", grams: g,
                    macros: Macros(kcal: (kcal * g / 100).rounded(), protein: per("proteins_100g"), carbs: per("carbohydrates_100g"), fat: per("fat_100g")))
        return f.cleaned()
    }
}
