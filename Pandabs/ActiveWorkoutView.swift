// Project author: Sid Reddy

import SwiftUI

struct ActiveWorkoutView: View {
    @EnvironmentObject var store: Store
    @Binding var open: Bool
    @Binding var finished: Workout?
    @State private var picking = false
    @State private var asking = false
    /// nil follows the workout: the first exercise that still has sets to do.
    @State private var chosen: UUID?

    var body: some View {
        VStack(spacing: 0) {
            let w = store.data.active, start = w?.start ?? .now
            ZStack(alignment: .top) {
                if store.nextSet?.exercise.exerciseID == "Sauna" { SaunaScene().transition(.opacity) } else {
                    SakuraScene(start: start, level: Double(w?.doneSets ?? 0) / Double(max(1, w?.exercises.reduce(0) { $0 + $1.sets.count } ?? 1)),
                                move: store.move([store.nextSet?.exercise.exerciseID].compactMap { $0 }))
                }
                HStack(alignment: .top) {
                    Button { open = false } label: { Image(systemName: "chevron.down").font(.headline).foregroundStyle(.white).frame(width: 44, height: 44).background(.black.opacity(0.5), in: .circle) }.buttonStyle(Squish()).accessibilityLabel("Minimise")
                    Spacer()
                    VStack(spacing: 0) {
                        Text(w?.name ?? "").font(.headline)
                        Text(start, style: .timer).font(.title2.bold()).monospacedDigit().multilineTextAlignment(.center)
                    }.foregroundStyle(.white).padding(.horizontal, 18).padding(.vertical, 5).background(.black.opacity(0.5), in: .rect(cornerRadius: 22, style: .continuous))
                    Spacer()
                    Button("Finish") { asking = true }.buttonStyle(Squish()).chip(true)
                }.padding(.horizontal, 16).padding(.top, 58)
            }.frame(height: 258)
            ScrollView {
                VStack(spacing: 14) {
                    let now = chosen ?? store.nextSet?.exercise.id
                    ForEach(store.data.active?.exercises ?? []) { e in
                        if e.id == now { ExerciseCard(ex: e) } else { Folded(ex: e) { withAnimation(.cozy) { chosen = e.id } } }
                    }
                    if store.nextSet == nil && store.data.active?.exercises.isEmpty == false {
                        Button("Finish workout") { asking = true }.buttonStyle(BigButton())
                    }
                    Button { picking = true } label: { Label("Add exercise", systemImage: "plus") }.buttonStyle(BigButton(quiet: true))
                }.padding(.horizontal, 10).padding(.vertical, 16)
            }.scrollDismissesKeyboard(.interactively)
            if let end = store.data.restEnd { RestBar(end: end).transition(.move(edge: .bottom).combined(with: .opacity)) }
        }
        .ignoresSafeArea(edges: .top)
        .sensoryFeedback(.impact, trigger: store.data.active?.doneSets)
        .onChange(of: store.data.active?.doneSets) {
            // Once the exercise you opened is finished, move on by itself.
            if let e = store.data.active?.exercises.first(where: { $0.id == chosen }), e.sets.allSatisfy(\.done) { withAnimation(.cozy) { chosen = nil } }
        }
        .sheet(isPresented: $picking) { ExercisePicker { x in
            store.data.active?.exercises.append(WorkoutExercise(exerciseID: x.id, sets: store.prefilled(x.id, sets: x.timed ? 1 : 2, reps: x.timed ? 30 : 8)))
        } }
        .confirmationDialog("Finish this workout?", isPresented: $asking, titleVisibility: .visible) {
            if (store.data.active?.doneSets ?? 0) > 0 { Button("Save workout") { finished = store.finish() } }
            Button("Discard it", role: .destructive) { store.discard() }
            Button("Keep going", role: .cancel) {}
        } message: { Text("Only ticked sets are saved.") }
    }
}

/// One line for an exercise you aren't on right now.
private struct Folded: View {
    @EnvironmentObject var store: Store
    var ex: WorkoutExercise
    var open: () -> Void
    var body: some View {
        let done = ex.sets.filter(\.done).count, all = done == ex.sets.count
        Button(action: open) {
            HStack {
                Image(systemName: all ? "checkmark.circle.fill" : "circle").font(.title3).foregroundStyle(all ? Color.sage : Color.soft)
                Text(store.exercise(ex.exerciseID).name).font(.headline).foregroundStyle(all ? Color.soft : Color.ink)
                Spacer()
                Text("\(done)/\(ex.sets.count)").monospacedDigit().foregroundStyle(Color.soft)
            }.frame(minHeight: 32).card(14)
        }.buttonStyle(Squish()).accessibilityHint("Opens this exercise")
    }
}

private struct ExerciseCard: View {
    @EnvironmentObject var store: Store
    var ex: WorkoutExercise
    @State private var addedWeight = false
    var body: some View {
        let x = store.exercise(ex.exerciseID), last = store.lastSets(ex.exerciseID)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                TipButton(exercise: x)
                VStack(alignment: .leading, spacing: 2) {
                    Text(x.name).font(.title3.bold())
                    if !ex.note.isEmpty { Text(ex.note).font(.subheadline).foregroundStyle(Color.soft) }
                    if !last.isEmpty { Text("Last time: " + last.map { store.setText($0, x) }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Color.soft) }
                    if ex.note == Library.heavy, !last.isEmpty, last.allSatisfy({ $0.reps >= 8 && $0.kg > 0 }) {
                        Label("You hit 8s last time. Try a little heavier.", systemImage: "arrow.up.circle.fill").font(.subheadline.weight(.semibold))
                    }
                    if ex.linked { Label("Superset with next", systemImage: "link").font(.subheadline) }
                }
                Spacer()
                Menu {
                    Button("Add set", systemImage: "plus") { withAnimation(.cozy) { edit { e in var s = e.sets.last ?? WorkoutSet(); s.id = UUID(); s.done = false; s.rpe = nil; e.sets.append(s) } } }
                    if x.equipment == "Bodyweight" { Button("Add weight", systemImage: "scalemass") { withAnimation(.cozy) { addedWeight = true } } }
                    Toggle("Superset with next", isOn: Binding { ex.linked } set: { v in edit { $0.linked = v } })
                    Button("Remove exercise", systemImage: "trash", role: .destructive) {
                        let old = store.data.active
                        withAnimation(.cozy) { store.data.active?.exercises.removeAll { $0.id == ex.id } }
                        store.say("\(x.name) removed") { if store.data.active?.id == old?.id { store.data.active = old } }
                    }
                } label: { Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(.rect) }.accessibilityLabel("Options for \(x.name)")
            }
            ForEach(Array(ex.sets.enumerated()), id: \.element.id) { i, s in row(i, s, x) }
        }.card(12)
    }

    private func row(_ i: Int, _ s: WorkoutSet, _ x: Exercise) -> some View {
        HStack(spacing: 4) {
            Menu {
                if !x.timed { Picker("Effort (RPE)", selection: Binding { s.rpe } set: { v in edit { $0.sets[i].rpe = v } }) {
                    Text("No RPE").tag(Double?.none)
                    ForEach([7, 7.5, 8, 8.5, 9, 9.5, 10], id: \.self) { Text($0 == 10 ? "10, failure" : $0.tidy).tag(Double?.some($0)) }
                } }
                if ex.sets.count > 1 { Button("Remove set", systemImage: "trash", role: .destructive) { withAnimation(.cozy) { edit { $0.sets.removeAll { $0.id == s.id } } } } }
            } label: {
                VStack(spacing: 0) { Text("\(i + 1)").font(.headline); if let r = s.rpe { Text("@\(r.tidy)").font(.caption2) } }.foregroundStyle(Color.soft).frame(width: 30, height: 44).contentShape(.rect)
            }.accessibilityLabel("Set \(i + 1) options")
            if !x.timed && (x.equipment != "Bodyweight" || addedWeight || ex.sets.contains { $0.kg > 0 }) {
                col(store.unit) { Stepped(label: store.unit, value: Binding { store.shown(s.kg) } set: { v in set(s.id) { $0.kg = store.stored(v) } }, step: store.data.profile.useLb ? 5 : 2.5) }
            }
            col(x.timed ? "min" : "reps") { Stepped(label: x.timed ? "minutes" : "reps", value: Binding { Double(s.reps) } set: { v in set(s.id) { $0.reps = min(999, Int(v)) } }, step: 1) }
            Button { store.toggle(set: s.id, in: ex.id) } label: {
                Image(systemName: "checkmark").font(.headline).foregroundStyle(s.done ? Color.card : Color.soft).frame(width: 44, height: 44)
                    .background(s.done ? Color.sage : Color.well, in: .circle).scaleEffect(s.done ? 1.06 : 1)
            }.buttonStyle(Squish()).accessibilityLabel(s.done ? "Set \(i + 1) done" : "Mark set \(i + 1) done")
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
    private func col<V: View>(_ l: String, @ViewBuilder _ v: () -> V) -> some View {
        VStack(spacing: 2) { v(); Text(l).font(.caption).foregroundStyle(Color.soft) }.frame(maxWidth: .infinity)
    }
    private func edit(_ f: (inout WorkoutExercise) -> Void) {
        guard let i = store.data.active?.exercises.firstIndex(where: { $0.id == ex.id }) else { return }
        f(&store.data.active!.exercises[i])
    }
    private func set(_ id: UUID, _ f: (inout WorkoutSet) -> Void) {
        edit { e in if let j = e.sets.firstIndex(where: { $0.id == id }) { f(&e.sets[j]) } }
    }
}

/// His abs light up one by one while you rest.
struct RestBar: View {
    @EnvironmentObject var store: Store
    var end: Date
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { c in
            let left = max(0, end.timeIntervalSince(c.date))
            HStack(spacing: 12) {
                PandaView(level: 1 - left / Double(max(1, store.data.profile.restSeconds)), moving: false).frame(width: 72, height: 68)
                VStack(alignment: .leading, spacing: 0) {
                    Text("Rest").font(.subheadline)
                    Text(Duration.seconds(left.rounded(.up)).formatted(.time(pattern: .minuteSecond))).font(.title.bold()).monospacedDigit().contentTransition(.numericText(countsDown: true))
                }
                Spacer()
                Button("+15 s") { store.rest(max(0, end.timeIntervalSinceNow) + 15) }.buttonStyle(Squish()).chip()
                Button("Skip") { store.rest(nil) }.buttonStyle(Squish()).chip(true)
            }
        }
        .padding(14).background(Color.card, in: .rect(cornerRadius: 28, style: .continuous)).shadow(color: .black.opacity(0.14), radius: 14, y: 4)
        .padding(.horizontal, 12).padding(.bottom, 6)
        .task(id: end) {
            try? await Task.sleep(for: .seconds(max(0, end.timeIntervalSinceNow)))
            if !Task.isCancelled, store.data.restEnd == end { withAnimation(.cozy) { store.data.restEnd = nil; store.cheer += 1 } }
        }
    }
}
