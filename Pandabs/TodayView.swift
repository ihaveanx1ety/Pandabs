// Project author: Sid Reddy

import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var day = Date.now
    @State private var adding = false
    @State private var settings = false
    @State private var editing: FoodEntry?

    var body: some View {
        let p = store.data.profile, total = store.total(on: day), left = p.targetKcal - total.kcal
        ScrollView {
            // Not lazy: rebuilding the tall scene mid-scroll makes the page jump.
            VStack(spacing: 16) {
                ZStack(alignment: .top) {
                    SceneView(level: total.kcal / max(1, p.targetKcal), move: store.data.workouts.last { Calendar.current.isDate($0.start, inSameDayAs: day) }.map { store.move($0.exercises.map(\.exerciseID)) } ?? .none, hop: store.cheer)
                        .frame(height: 380)
                        .animation(.spring(response: 0.9, dampingFraction: 0.7), value: total.kcal)
                    header.padding(.top, 58)
                }
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 0) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(abs(left).whole).font(.system(size: 50, weight: .heavy, design: .rounded)).contentTransition(.numericText(value: left))
                                Text(left >= 0 ? "calories left" : "past target").font(.title3.weight(.semibold))
                            }
                            Text("\(total.kcal.whole) of \(p.targetKcal.whole) eaten").foregroundStyle(Color.soft)
                        }
                        HStack(spacing: 14) {
                            macro("Protein", total.protein, p.proteinTarget, .clay)
                            macro("Carbs", total.carbs, p.carbTarget, .honey)
                            macro("Fat", total.fat, p.fatTarget, .sage)
                        }
                    }.card()
                    Button { adding = true } label: { Label("Add food", systemImage: "plus") }.buttonStyle(BigButton())
                    meals
                }.padding(.horizontal, 16)
            }.padding(.bottom, 20)
        }
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $adding) { FoodSheet(day: day) }
        .sheet(isPresented: $settings) { SettingsView() }
        .sheet(item: $editing) { EntrySheet(entry: $0).presentationDetents([.medium]) }
    }

    private var header: some View {
        HStack {
            icon("chevron.left", "Previous day") { move(-1) }
            Spacer()
            Text(Calendar.current.isDateInToday(day) ? "Today" : Calendar.current.isDateInYesterday(day) ? "Yesterday" : day.formatted(.dateTime.weekday(.wide).month().day()))
                .font(.title3.bold()).foregroundStyle(.white)
            Spacer()
            if Calendar.current.isDateInToday(day) { icon("gearshape.fill", "Settings") { settings = true } }
            else { icon("chevron.right", "Next day") { move(1) } }
        }.padding(.horizontal, 16)
    }
    private func icon(_ s: String, _ label: String, _ act: @escaping () -> Void) -> some View {
        Button(action: act) { Image(systemName: s).font(.headline).foregroundStyle(.white).frame(width: 44, height: 44).background(.black.opacity(0.22), in: .circle) }
            .buttonStyle(Squish()).accessibilityLabel(label)
    }
    private func move(_ n: Int) { withAnimation(.cozy) { day = Calendar.current.date(byAdding: .day, value: n, to: day)! } }

    private func macro(_ name: String, _ v: Double, _ goal: Double, _ c: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(name).font(.subheadline.weight(.semibold))
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.well)
                    Capsule().fill(c).frame(width: g.size.width * min(1, v / max(1, goal)))
                }
            }.frame(height: 9)
            Text("\(v.whole) / \(goal.whole) g").font(.footnote).foregroundStyle(Color.soft).monospacedDigit().lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading).accessibilityElement(children: .combine)
    }

    @ViewBuilder private var meals: some View {
        let all = store.entries(on: day)
        if all.isEmpty {
            VStack(spacing: 10) {
                Text("Nothing here yet").font(.headline)
                Button("Copy the day before") { store.copyDay(before: day) }.buttonStyle(Squish()).chip()
            }.frame(maxWidth: .infinity).card()
        }
        ForEach(Meal.allCases) { m in
            let list = all.filter { $0.meal == m }
            if !list.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Label(m.title, systemImage: m.symbol).font(.headline)
                        Spacer()
                        Text(list.reduce(0) { $0 + $1.total.kcal }.whole).font(.headline).monospacedDigit()
                    }
                    ForEach(list) { e in
                        Button { editing = e } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(e.food.name).multilineTextAlignment(.leading)
                                    Text("\(e.qty.tidy) × \(e.food.serving)").font(.footnote).foregroundStyle(Color.soft)
                                }
                                Spacer()
                                Text(e.total.kcal.whole).foregroundStyle(Color.soft).monospacedDigit()
                            }.frame(minHeight: 48)
                        }.buttonStyle(Squish())
                    }
                }.card()
            }
        }
    }
}

struct EntrySheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var entry: FoodEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SheetTitle(text: entry.food.name)
            Text("\(entry.total.kcal.whole) calories · \(entry.total.protein.whole) g protein").foregroundStyle(Color.soft).contentTransition(.numericText())
            HStack { Stepped(label: "Amount", value: $entry.qty, step: 0.5).frame(width: 170); Text("× \(entry.food.serving)") }
            if let g = entry.food.grams, g > 0, entry.food.serving != "100 g" {
                HStack { Stepped(label: "Grams", value: Binding { entry.qty * g } set: { entry.qty = $0 / g }, step: 10).frame(width: 170); Text("grams") }
            }
            MealPicker(meal: $entry.meal)
            Spacer(minLength: 0)
            HStack {
                Button("Remove") { store.delete(entry); dismiss() }.buttonStyle(BigButton(quiet: true))
                Button("Save") {
                    if let i = store.data.entries.firstIndex(where: { $0.id == entry.id }) { withAnimation(.cozy) { store.data.entries[i] = entry } }
                    dismiss()
                }.buttonStyle(BigButton()).disabled(entry.qty <= 0)
            }
        }.sheetLook()
    }
}

struct MealPicker: View {
    @Binding var meal: Meal
    var body: some View {
        HStack(spacing: 6) {
            ForEach(Meal.allCases) { m in
                Button { withAnimation(.cozy) { meal = m } } label: {
                    Text(m.title).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.75).padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(meal == m ? Color.onClay : Color.ink).background(meal == m ? Color.clay : Color.well, in: .capsule)
                }.buttonStyle(Squish()).accessibilityAddTraits(meal == m ? .isSelected : [])
            }
        }
    }
}
