// Project author: Sid Reddy

import Charts
import SwiftUI

struct TrendsView: View {
    @EnvironmentObject var store: Store
    @State private var weighing = false
    @State private var lift: String?
    @State private var picked: Date?
    @AppStorage("moreCharts") private var more = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Trends").font(.largeTitle.bold()).padding(.top, 8)
                GoalsCard()
                weight
                coach
                Button { withAnimation(.cozy) { more.toggle() } } label: {
                    Label(more ? "Show less" : "More charts", systemImage: more ? "chevron.up" : "chevron.down")
                }.buttonStyle(BigButton(quiet: true))
                if more {
                    calories
                    strength
                    muscles
                }
            }.padding(.horizontal, 16).padding(.bottom, 20)
        }.sheet(isPresented: $weighing) { WeighSheet(value: store.shown(store.weight ?? 70)).presentationDetents([.medium, .large]) }
    }

    private var weight: some View {
        let raw = store.data.weighIns.sorted { $0.date < $1.date }.suffix(90), trend = Coach.trend(Array(raw))
        let near = picked.flatMap { d in trend.min { abs($0.date.timeIntervalSince(d)) < abs($1.date.timeIntervalSince(d)) } }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text(near.map { $0.date.formatted(.dateTime.month().day()) } ?? "Weight trend").font(.headline)
                    if let t = near ?? trend.last { Text("\(store.weightText(t.kg)) \(store.unit)").font(.title.bold()) }
                }
                Spacer()
                Button { weighing = true } label: { Label("Weigh in", systemImage: "plus").chip(true) }.buttonStyle(Squish())
            }
            if raw.count > 1 {
                Chart {
                    ForEach(Array(raw)) { PointMark(x: .value("Day", $0.date), y: .value("Weight", store.shown($0.kg))).foregroundStyle(Color.soft.opacity(0.45)).symbolSize(30) }
                    ForEach(trend) { LineMark(x: .value("Day", $0.date), y: .value("Trend", store.shown($0.kg))).foregroundStyle(Color.clay).lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round)).interpolationMethod(.monotone) }
                    if let near { RuleMark(x: .value("Day", near.date)).foregroundStyle(Color.soft.opacity(0.4)) }
                }
                .chartYScale(domain: .automatic(includesZero: false)).chartXSelection(value: $picked).frame(height: 170)
                Text("Dots are weigh-ins, the line is your trend.").font(.footnote).foregroundStyle(Color.soft)
            } else { Text("Weigh in a few times to see your trend.").foregroundStyle(Color.soft) }
        }.card()
    }

    private var coach: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your calorie target").font(.headline)
            switch Coach.review(store.data) {
            case let .learning(days, weighs):
                Text("Still learning how your body uses food. Until then, your target is an estimate.").foregroundStyle(Color.soft)
                bar("Days of food", days, Coach.needDays)
                bar("Weigh-ins", weighs, Coach.needWeighIns)
            case let .ready(i):
                Text("You burn about \(i.maintenance.whole) a day").font(.title3.bold())
                Text("Based on \(i.days) logged days and a trend of \(store.shown(i.weeklyKg) > 0 ? "+" : "")\(String(format: "%.1f", store.shown(i.weeklyKg))) \(store.unit) a week.").foregroundStyle(Color.soft)
                let recent = store.data.lastAdjusted.map { Date.now.timeIntervalSince($0) < 7 * 86400 } ?? false
                if recent { Text("Target updated this week. Next check-in after 7 days.") }
                else if abs(i.suggested - store.data.profile.targetKcal) >= 30 {
                    Button("Change target to \(i.suggested.whole)") {
                        withAnimation(.cozy) { store.data.profile.targetKcal = i.suggested; store.data.lastAdjusted = .now }
                    }.buttonStyle(BigButton())
                } else { Text("Your target of \(store.data.profile.targetKcal.whole) still fits.") }
            }
        }.card()
    }
    private func bar(_ l: String, _ v: Int, _ n: Int) -> some View {
        HStack { Text(l); Spacer(); ProgressView(value: Double(v), total: Double(n)).tint(Color.clay).frame(width: 110); Text("\(v)/\(n)").monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).frame(width: 48, alignment: .trailing) }.font(.subheadline)
    }

    private var calories: some View {
        let cal = Calendar.current, today = cal.startOfDay(for: .now)
        let days = (0..<14).reversed().map { cal.date(byAdding: .day, value: -$0, to: today)! }
        return VStack(alignment: .leading, spacing: 12) {
            Text("Calories, last 14 days").font(.headline)
            Chart {
                ForEach(days, id: \.self) { BarMark(x: .value("Day", $0, unit: .day), y: .value("Calories", store.total(on: $0).kcal), width: .ratio(0.7)).foregroundStyle(Color.clay).cornerRadius(4) }
                RuleMark(y: .value("Target", store.data.profile.targetKcal)).foregroundStyle(Color.soft).lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }.frame(height: 150)
            Text("Dashed line is today's target, \(store.data.profile.targetKcal.whole).").font(.footnote).foregroundStyle(Color.soft)
        }.card()
    }

    @ViewBuilder private var strength: some View {
        var points: [String: [(Date, Double)]] {
            var d: [String: [(Date, Double)]] = [:]
            for w in store.data.workouts.sorted(by: { $0.start < $1.start }) {
                for e in w.exercises { if let m = e.sets.compactMap(\.oneRepMax).max() { d[e.exerciseID, default: []].append((w.start, store.shown(m))) } }
            }
            return d
        }
        let all = points, ids = all.keys.sorted { store.exercise($0).name < store.exercise($1).name }
        if let id = lift ?? all.max(by: { $0.value.count < $1.value.count })?.key, let line = all[id] {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Estimated one-rep max").font(.headline)
                    Spacer()
                    Menu { ForEach(ids, id: \.self) { i in Button(store.exercise(i).name) { withAnimation(.cozy) { lift = i } } } } label: { Text(store.exercise(id).name).lineLimit(1).chip() }
                }
                Text("\(line.last!.1.whole) \(store.unit)").font(.title.bold())
                Chart(Array(line.enumerated()), id: \.offset) { _, p in
                    LineMark(x: .value("Day", p.0), y: .value("Max", p.1)).foregroundStyle(Color.clay).lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                    PointMark(x: .value("Day", p.0), y: .value("Max", p.1)).foregroundStyle(Color.clay)
                }.chartYScale(domain: .automatic(includesZero: false)).frame(height: 150)
            }.card()
        }
    }

    @ViewBuilder private var muscles: some View {
        let m = store.weeklySets()
        if let top = m.first?.1 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Sets per muscle, last 7 days").font(.headline)
                ForEach(m, id: \.0) { x in
                    HStack {
                        Text(x.0.title).lineLimit(1).minimumScaleFactor(0.6).frame(width: 96, alignment: .leading)
                        GeometryReader { g in Capsule().fill(Color.clay).frame(width: max(6, g.size.width * x.1 / top)) }.frame(height: 12)
                        Text(x.1.tidy).monospacedDigit().frame(width: 38, alignment: .trailing)
                    }.font(.subheadline)
                }
                Text("Muscles that assist count as half a set.").font(.footnote).foregroundStyle(Color.soft)
            }.card()
        }
    }
}

struct WeighSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var value: Double
    var body: some View {
        VStack(spacing: 18) {
            SheetTitle(text: "Weigh in")
            HStack { Stepped(label: "Weight", value: $value, step: 0.5).frame(width: 190); Text(store.unit).font(.headline) }
            Button("Save") { store.weighIn(store.stored(value)); dismiss() }.buttonStyle(BigButton()).disabled(value < 40)
            ScrollView {
                ForEach(store.data.weighIns.sorted { $0.date > $1.date }) { w in
                    HStack {
                        Text(w.date.formatted(.dateTime.month().day().year())); Spacer(); Text("\(store.weightText(w.kg)) \(store.unit)")
                        Button { withAnimation(.cozy) { store.data.weighIns.removeAll { $0.id == w.id } } } label: { Image(systemName: "trash").frame(width: 44, height: 44) }.buttonStyle(Squish()).accessibilityLabel("Delete weigh-in")
                    }
                }
            }
        }.sheetLook()
    }
}
