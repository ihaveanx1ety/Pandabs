// Project author: Sid Reddy

import SwiftUI

struct GoalsCard: View {
    @EnvironmentObject var store: Store
    @State private var adding = false
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Goals").font(.headline)
                Spacer()
                Button { adding = true } label: { Label("Add goal", systemImage: "plus").chip() }.buttonStyle(Squish())
            }
            if store.data.targets.isEmpty { Text("Set a target weight, or a number for a lift.").foregroundStyle(Color.soft) }
            ForEach(store.data.targets) { t in
                let now = store.now(t), done = t.progress(now)
                HStack(spacing: 14) {
                    PandaView(level: done, moving: false).frame(width: 58, height: 54)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(t.exerciseID.map { store.exercise($0).name } ?? "Body weight").font(.headline)
                        GeometryReader { g in
                            ZStack(alignment: .leading) { Capsule().fill(Color.well); Capsule().fill(done >= 1 ? Color.sage : Color.clay).frame(width: g.size.width * done) }
                        }.frame(height: 9)
                        Text(done >= 1 ? "Reached \(store.weightText(t.goalKg)) \(store.unit)" : "\(store.weightText(now)) now, \(store.weightText(t.goalKg)) \(store.unit) goal").font(.subheadline).foregroundStyle(Color.soft)
                    }
                    Menu {
                        Button("Remove goal", systemImage: "trash", role: .destructive) {
                            withAnimation(.cozy) { store.data.targets.removeAll { $0.id == t.id } }
                            store.say("Goal removed") { store.data.targets.append(t) }
                        }
                    } label: { Image(systemName: "ellipsis").frame(width: 44, height: 44) }.accessibilityLabel("Goal options")
                }
            }
        }.card().sheet(isPresented: $adding) { GoalSheet() }
    }
}

struct GoalSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var lift: String?
    @State private var value = 0.0
    @State private var picking = false
    private var current: Double { lift.map { store.best($0) ?? 0 } ?? store.weight ?? 70 }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SheetTitle(text: "New goal")
            HStack {
                Button { lift = nil; reset() } label: { Text("Body weight").chip(lift == nil) }.buttonStyle(Squish())
                Button { picking = true } label: { Text(lift.map { store.exercise($0).name } ?? "A lift").lineLimit(1).chip(lift != nil) }.buttonStyle(Squish())
            }
            HStack { Stepped(label: "Goal", value: $value, step: lift == nil ? 1 : 5).frame(width: 190); Text(store.unit).font(.headline) }
            Text(lift == nil ? "You're at \(store.weightText(current)) \(store.unit)." : "Lifts are measured by estimated one-rep max. Your best so far is \(store.weightText(current)) \(store.unit).").foregroundStyle(Color.soft)
            Button("Save goal") {
                store.data.targets.append(Target(exerciseID: lift, startKg: current, goalKg: store.stored(value)))
                dismiss()
            }.buttonStyle(BigButton()).disabled(value < (lift == nil ? 60 : 1) * (store.data.profile.useLb ? 1 : 0.5) || abs(store.stored(value) - current) < 0.05)
        }
        .sheetLook().onAppear(perform: reset)
        .sheet(isPresented: $picking) { ExercisePicker { lift = $0.id; reset() } }
    }
    private func reset() { value = store.shown(current).rounded() }
}
