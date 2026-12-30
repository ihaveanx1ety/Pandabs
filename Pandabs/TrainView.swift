// Project author: Sid Reddy

import SwiftUI

struct TrainView: View {
    @EnvironmentObject var store: Store
    @Binding var open: Bool
    @State private var editing: Routine?
    @State private var viewing: Workout?
    @State private var splits = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Train").font(.largeTitle.bold()).padding(.top, 8)
                if let r = store.nextUp {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Next up").font(.headline).opacity(0.85)
                                Text(r.name).font(.system(size: 38, weight: .heavy, design: .rounded)).lineLimit(2).minimumScaleFactor(0.6)
                                Text("\(r.items.count) exercises").opacity(0.85)
                            }
                            Spacer()
                            PandaView(level: 1, move: store.move(r.items.map(\.exerciseID)), outline: Color(hex: 0xF4EFEA)).frame(width: 130, height: 122)
                        }
                        Button { begin(r) } label: {
                            Text("Start").font(.headline).frame(maxWidth: .infinity, minHeight: 54).foregroundStyle(Color(hex: 0x261F1C)).background(Color(hex: 0xF7F3EC), in: .capsule)
                        }.buttonStyle(Squish())
                    }
                    .padding(20).foregroundStyle(.white)
                    .background(LinearGradient(colors: [Color(light: 0x4A2F24, dark: 0x3A2A22), Color(light: 0xA9502D, dark: 0x9A4A2B)], startPoint: .topLeading, endPoint: .bottomTrailing), in: .rect(cornerRadius: 30, style: .continuous))
                }
                HStack {
                    Text(store.data.splitIndex.map { store.data.splits[$0].name } ?? "No split").font(.title2.bold())
                    Spacer()
                    Button { splits = true } label: { Label("Splits", systemImage: "square.stack.fill").chip() }.buttonStyle(Squish())
                }
                ForEach(store.data.routines) { r in
                    HStack {
                        Button { editing = r } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(r.name).font(.headline)
                                Text(r.items.map { store.exercise($0.exerciseID).name }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Color.soft).lineLimit(2).multilineTextAlignment(.leading)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }.buttonStyle(Squish()).accessibilityHint("Edits this routine")
                        Button { begin(r) } label: { Image(systemName: "play.fill").frame(width: 48, height: 48).foregroundStyle(Color.onClay).background(Color.clay, in: .circle) }
                            .buttonStyle(Squish()).accessibilityLabel("Start \(r.name)")
                    }.card(16)
                }
                Menu {
                    Button("Make a new workout", systemImage: "square.and.pencil") { editing = Routine(name: "", items: []) }
                    Button("Start an empty one", systemImage: "play") { begin(nil) }
                    Menu("Just cardio or sauna", systemImage: "figure.run") {
                        ForEach(store.allExercises.filter(\.timed)) { x in
                            Button(x.name) { begin(Routine(name: x.name, items: [RoutineItem(exerciseID: x.id, sets: 1, reps: x.id == "Sauna" ? 30 : 20, note: x.id == "Sauna" ? Library.sauna : "")])) }
                        }
                    }
                } label: {
                    Label("Add a workout", systemImage: "plus").font(.headline).foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, minHeight: 54).background(Color.well, in: .capsule)
                }
                if !store.data.workouts.isEmpty { Text("Past workouts").font(.title2.bold()) }
                ForEach(store.data.workouts.sorted { $0.start > $1.start }.prefix(30)) { w in
                    Button { viewing = w } label: {
                        HStack {
                            VStack(alignment: .leading) { Text(w.name).font(.headline); Text(w.start.formatted(.dateTime.weekday().month().day())).font(.subheadline).foregroundStyle(Color.soft) }
                            Spacer()
                            Text("\(w.doneSets) sets").foregroundStyle(Color.soft)
                        }.card(16)
                    }.buttonStyle(Squish())
                }
            }.padding(.horizontal, 16).padding(.bottom, 20)
        }
        .sheet(item: $editing) { RoutineEditor(routine: $0) }
        .sheet(isPresented: $splits) { SplitsView() }
        .sheet(item: $viewing) { FinishedView(workout: $0, past: true) }
    }

    private func begin(_ r: Routine?) {
        // Never throw away a workout that's already running.
        if store.data.active == nil { store.start(r) } else { store.say("You already have a workout going") }
        open = true
    }
}

struct RoutineEditor: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State var routine: Routine
    @State private var picking = false
    var body: some View {
        VStack(spacing: 14) {
            SheetTitle(text: "Workout")
            TextField("Name, such as Push", text: $routine.name).field()
            ScrollView {
                VStack(spacing: 10) {
                    ForEach($routine.items) { $i in
                        let x = store.exercise(i.exerciseID)
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                MovementView(exercise: x, moving: false).frame(width: 52, height: 52)
                                Text(x.name).font(.headline)
                                Spacer()
                                Menu {
                                    Button("Move up", systemImage: "arrow.up") { shift(i.id, -1) }
                                    Button("Move down", systemImage: "arrow.down") { shift(i.id, 1) }
                                    Toggle("Superset with next", isOn: $i.linked)
                                    Button("Remove", systemImage: "trash", role: .destructive) { withAnimation(.cozy) { routine.items.removeAll { $0.id == i.id } } }
                                } label: { Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(.rect) }.accessibilityLabel("Options for \(x.name)")
                            }
                            HStack {
                                count("sets", $i.sets)
                                count(x.timed ? "min" : "reps", $i.reps)
                            }
                            TextField("Note", text: $i.note).font(.subheadline).textFieldStyle(.plain).foregroundStyle(Color.soft)
                            if i.linked { Label("Superset with next", systemImage: "link").font(.subheadline) }
                        }.card(14)
                    }
                    Button { picking = true } label: { Label("Add exercise", systemImage: "plus") }.buttonStyle(BigButton(quiet: true))
                    if store.data.routines.contains(where: { $0.id == routine.id }) {
                        Button("Delete workout") {
                            let old = store.data.routines
                            withAnimation(.cozy) { store.data.routines.removeAll { $0.id == routine.id } }
                            store.say("\(routine.name) deleted") { store.data.routines = old }
                            dismiss()
                        }.frame(minHeight: 44)
                    }
                }
            }.scrollDismissesKeyboard(.interactively)
            Button("Save") {
                routine.name = routine.name.trimmingCharacters(in: .whitespaces)
                if let i = store.data.routines.firstIndex(where: { $0.id == routine.id }) { store.data.routines[i] = routine } else {
                    if store.data.splits.isEmpty { store.data.splits = [Split(name: "My split", routines: [])] }
                    store.data.routines.append(routine)
                }
                dismiss()
            }.buttonStyle(BigButton()).disabled(routine.name.trimmingCharacters(in: .whitespaces).isEmpty || routine.items.isEmpty)
        }
        .sheetLook()
        .sheet(isPresented: $picking) { ExercisePicker { x in routine.items.append(RoutineItem(exerciseID: x.id, sets: x.timed ? 1 : 2, reps: x.timed ? 30 : 8)) } }
    }
    private func count(_ l: String, _ v: Binding<Int>) -> some View {
        HStack(spacing: 6) { Stepped(label: l, value: Binding { Double(v.wrappedValue) } set: { v.wrappedValue = max(1, min(300, Int($0))) }, step: 1, low: 1).frame(width: 122); Text(l).font(.subheadline) }
    }
    private func shift(_ id: UUID, _ n: Int) {
        guard let i = routine.items.firstIndex(where: { $0.id == id }), routine.items.indices.contains(i + n) else { return }
        withAnimation(.cozy) { routine.items.swapAt(i, i + n) }
    }
}

struct ExercisePicker: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var q = ""
    @State private var muscle = Muscle.chest
    @State private var second: Muscle?
    var pick: (Exercise) -> Void
    var body: some View {
        let name = q.trimmingCharacters(in: .whitespaces)
        let list = store.allExercises.filter { name.isEmpty || $0.name.localizedCaseInsensitiveContains(name) || $0.primary.title.localizedCaseInsensitiveContains(name) }
        VStack(spacing: 14) {
            SheetTitle(text: "Add exercise")
            TextField("Search or name a new one", text: $q).field()
            ScrollView {
                LazyVStack(spacing: 8) {
                    if !name.isEmpty && !store.allExercises.contains(where: { $0.name.lowercased() == name.lowercased() }) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Create “\(name)”").font(.headline)
                            Picker("Main muscle", selection: $muscle) { ForEach(Muscle.allCases) { Text($0.title).tag($0) } }
                            Picker("Also works", selection: $second) { Text("None").tag(Muscle?.none); ForEach(Muscle.allCases) { Text($0.title).tag(Muscle?.some($0)) } }
                            Button("Create and add") {
                                let x = Exercise(name: name, primary: muscle, secondary: second.map { $0 == muscle ? [] : [$0] } ?? [], equipment: "Custom")
                                store.data.exercises.insert(x, at: 0); pick(x); dismiss()
                            }.buttonStyle(BigButton())
                        }.card(14)
                    }
                    ForEach(list) { x in
                        Button { pick(x); dismiss() } label: {
                            HStack { MovementView(exercise: x, moving: false).frame(width: 56, height: 56); VStack(alignment: .leading) { Text(x.name).font(.headline); Text("\(x.primary.title) · \(x.equipment)").font(.subheadline).foregroundStyle(Color.soft) }; Spacer(); Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(Color.clay) }.card(14)
                        }.buttonStyle(Squish())
                    }
                }
            }.scrollDismissesKeyboard(.interactively)
        }.sheetLook()
    }
}

struct FinishedView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    var workout: Workout
    var past = false
    var body: some View {
        let pr = store.records(in: workout)
        ScrollView {
            VStack(spacing: 16) {
                SheetTitle(text: past ? workout.name : "\(workout.name) done")
                if !past { PandaView(level: 0.85, move: store.move(workout.exercises.map(\.exerciseID))).frame(height: 190) }
                HStack {
                    stat("\(max(1, Int((workout.end ?? workout.start).timeIntervalSince(workout.start) / 60)))", "minutes")
                    stat("\(workout.doneSets)", "sets")
                    stat(store.shown(workout.volume).whole, "\(store.unit) lifted")
                }.card()
                if !pr.isEmpty { Label("New best: \(pr.joined(separator: ", "))", systemImage: "star.fill").font(.headline).card() }
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(workout.exercises) { e in
                        let x = store.exercise(e.exerciseID)
                        VStack(alignment: .leading) {
                            Text(x.name).font(.headline)
                            Text(e.sets.map { store.setText($0, x) + ($0.rpe.map { " @\($0.tidy)" } ?? "") }.joined(separator: ", ")).font(.subheadline).foregroundStyle(Color.soft)
                        }
                    }
                }.card()
                if past {
                    Button("Delete workout") {
                        withAnimation(.cozy) { store.data.workouts.removeAll { $0.id == workout.id } }
                        store.say("Workout deleted") { store.data.workouts.append(workout) }
                        dismiss()
                    }.buttonStyle(BigButton(quiet: true))
                } else { Button("Done") { dismiss() }.buttonStyle(BigButton()) }
            }
        }.scrollIndicators(.hidden).sheetLook()
    }
    private func stat(_ a: String, _ b: String) -> some View {
        VStack { Text(a).font(.title.bold()).lineLimit(1).minimumScaleFactor(0.6); Text(b).font(.subheadline).foregroundStyle(Color.soft) }.frame(maxWidth: .infinity)
    }
}
