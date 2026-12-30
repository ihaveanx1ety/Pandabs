// Project author: Sid Reddy

import SwiftUI

struct SplitsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var naming: UUID?
    @State private var name = ""
    @State private var all = false

    var body: some View {
        let mine = store.data.splits, current = store.data.splitIndex.map { mine[$0].id }
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                SheetTitle(text: "Splits")
                ForEach(mine) { s in
                    HStack {
                        Button { withAnimation(.cozy) { store.data.splitID = s.id } } label: { label(s, s.id == current) }.buttonStyle(Squish()).accessibilityAddTraits(s.id == current ? .isSelected : [])
                        Menu {
                            Button("Rename", systemImage: "pencil") { name = s.name; naming = s.id }
                            Button("Duplicate", systemImage: "plus.square.on.square") { add(s, "\(s.name) copy") }
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                let old = store.data
                                withAnimation(.cozy) { store.data.splits.removeAll { $0.id == s.id } }
                                store.say("\(s.name) deleted") { store.data.splits = old.splits; store.data.splitID = old.splitID }
                            }
                        } label: { Image(systemName: "ellipsis").frame(width: 44, height: 44) }.accessibilityLabel("Options for \(s.name)")
                    }.card(14)
                }
                Button { let s = Split(name: "My split", routines: []); store.data.splits.append(s); store.data.splitID = s.id; name = ""; naming = s.id } label: { Label("Make my own split", systemImage: "plus") }.buttonStyle(BigButton())
                let more = Library.popularSplits.filter { p in !mine.contains { $0.name == p.name } }
                if !more.isEmpty { Text("Popular splits").font(.title3.bold()).padding(.top, 8) }
                ForEach(all ? more : Array(more.prefix(5))) { s in
                    Button { add(s, s.name) } label: { HStack { label(s, false); Image(systemName: "plus.circle.fill").font(.title2).foregroundStyle(Color.clay) }.card(14) }.buttonStyle(Squish()).accessibilityHint("Adds this split and switches to it")
                }
                if !all && more.count > 5 { Button("Show \(more.count - 5) more") { withAnimation(.cozy) { all = true } }.buttonStyle(BigButton(quiet: true)) }
            }
        }
        .scrollSheetLook()
        .alert("Name your split", isPresented: Binding { naming != nil } set: { if !$0 { naming = nil } }) {
            TextField("Name", text: $name)
            Button("Save") {
                let n = name.trimmingCharacters(in: .whitespaces)
                if !n.isEmpty, let i = store.data.splits.firstIndex(where: { $0.id == naming }) { store.data.splits[i].name = n }
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    private func label(_ s: Split, _ on: Bool) -> some View {
        HStack(spacing: 12) {
            if on { Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Color.sage) }
            VStack(alignment: .leading, spacing: 2) {
                Text(s.name).font(.headline)
                Text(s.routines.isEmpty ? "No workouts yet" : s.routines.map(\.name).joined(separator: ", ")).font(.subheadline).foregroundStyle(Color.soft)
                if !s.about.isEmpty { Text(s.about).font(.footnote).foregroundStyle(Color.soft) }
            }.multilineTextAlignment(.leading)
            Spacer(minLength: 0)
        }
    }

    /// Adds a copy with fresh ids, so editing it never touches the original.
    private func add(_ s: Split, _ name: String) {
        var c = s
        c.id = UUID(); c.name = name
        c.routines = s.routines.map { r in var r = r; r.id = UUID(); r.items = r.items.map { var i = $0; i.id = UUID(); return i }; return r }
        withAnimation(.cozy) { store.data.splits.append(c); store.data.splitID = c.id }
        store.say("Now following \(name)")
    }
}
