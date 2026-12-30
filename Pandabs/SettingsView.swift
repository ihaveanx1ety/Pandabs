// Project author: Sid Reddy

import SwiftUI
import UniformTypeIdentifiers

/// Body details shared by onboarding and settings.
struct BodyForm: View {
    @Binding var p: Profile
    @Binding var kg: Double
    var body: some View {
        VStack(spacing: 14) {
            Picker("Units", selection: $p.useLb) { Text("lb, in").tag(true); Text("kg, cm").tag(false) }.pickerStyle(.segmented)
            row("Age", Binding { Double(p.age) } set: { p.age = min(100, Int($0)) }, "")
            row("Weight", Binding { p.useLb ? kg * 2.2046226 : kg } set: { kg = p.useLb ? $0 / 2.2046226 : $0 }, p.useLb ? "lb" : "kg")
            row("Height", Binding { p.useLb ? p.heightCm / 2.54 : p.heightCm } set: { p.heightCm = p.useLb ? $0 * 2.54 : $0 }, p.useLb ? "in" : "cm")
            pick("Body formula", $p.formula) { $0.rawValue.capitalized }
            pick("Daily movement", $p.activity) { $0.title }
            pick("Goal", $p.goal) { $0.title }
            if p.goal == .lose {
                if p.age < 18 { Text("Under 18, your body needs fuel to grow, so your target stays at maintenance.").font(.subheadline).foregroundStyle(Color.soft) }
                else {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack { Text("Daily deficit"); Spacer(); Text(p.deficit.whole).monospacedDigit() }
                        Slider(value: $p.deficit, in: 200...800, step: 50) { Text("Daily deficit") }.tint(Color.clay)
                    }
                }
            }
        }
    }
    private func row(_ l: String, _ v: Binding<Double>, _ u: String) -> some View {
        HStack { Text(l); Spacer(); Stepped(label: l, value: v, step: 1).frame(width: 160); Text(u).frame(width: 24, alignment: .leading) }
    }
    private func pick<T: Hashable & CaseIterable & Identifiable>(_ l: String, _ v: Binding<T>, _ name: @escaping (T) -> String) -> some View where T.AllCases: RandomAccessCollection {
        HStack { Text(l); Spacer(); Picker(l, selection: v) { ForEach(T.allCases) { Text(name($0)).tag($0) } }.labelsHidden().fixedSize() }.frame(minHeight: 40)
    }
}

struct OnboardingView: View {
    @EnvironmentObject var store: Store
    @State private var p = Profile()
    @State private var kg = 75.0
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                SceneView(level: 0.65, move: .curl, hop: 0).frame(height: 330)
                VStack(alignment: .leading, spacing: 18) {
                    Text("Let's build your six-pack").font(.largeTitle.bold())
                    Text("A few details set your starting calories. Everything stays on this phone.").foregroundStyle(Color.soft)
                    BodyForm(p: $p, kg: $kg).card()
                    HStack {
                        VStack(alignment: .leading) { Text(Coach.startingTarget(p, kg: kg).whole).font(.title.bold()); Text("calories a day").font(.subheadline) }
                        Spacer()
                        VStack(alignment: .trailing) { Text("\(Coach.protein(kg: kg).whole) g").font(.title.bold()); Text("protein").font(.subheadline) }
                    }.card()
                    Button("Start") {
                        p.targetKcal = Coach.startingTarget(p, kg: kg)
                        p.proteinTarget = Coach.protein(kg: kg)
                        store.data.profile = p
                        store.data.weighIns = [WeighIn(date: .now, kg: kg)]
                        withAnimation(.cozy) { store.data.onboarded = true }
                    }.buttonStyle(BigButton()).disabled(p.age < 13 || kg < 25 || p.heightCm < 100)
                    if p.age < 13 { Text("Pandabs is for ages 13 and up.").font(.subheadline) }
                    Text("An estimate, not medical advice.").font(.footnote).foregroundStyle(Color.soft)
                }.padding(.horizontal, 16).padding(.bottom, 30)
            }
        }.ignoresSafeArea(edges: .top).scrollDismissesKeyboard(.interactively)
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @State private var importing = false
    @State private var pending: URL?
    @State private var message: String?
    @State private var files: [(String, URL)] = []
    @State private var kg = 75.0
    @AppStorage("lock") private var lock = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetTitle(text: "Settings")
                VStack(spacing: 14) {
                    line("Calories", $store.data.profile.targetKcal, 50)
                    line("Protein (g)", $store.data.profile.proteinTarget, 5)
                    line("Rest (seconds)", Binding { Double(store.data.profile.restSeconds) } set: { store.data.profile.restSeconds = max(5, min(900, Int($0))) }, 15)
                }.card()
                VStack(alignment: .leading, spacing: 14) {
                    BodyForm(p: $store.data.profile, kg: $kg)
                    Button("Use \(Coach.startingTarget(store.data.profile, kg: kg).whole) calories") {
                        store.data.profile.targetKcal = Coach.startingTarget(store.data.profile, kg: kg)
                        store.data.profile.proteinTarget = Coach.protein(kg: kg)
                    }.buttonStyle(BigButton(quiet: true))
                }.card()
                VStack(alignment: .leading, spacing: 12) {
                    Text("Your data").font(.headline)
                    Text("No account, ads or tracking. Your log stays on this phone. Barcodes are looked up on the phone first. If one isn't there, only its number is sent.").font(.subheadline).foregroundStyle(Color.soft)
                    Toggle("Lock with Face ID or passcode", isOn: $lock).tint(Color.clay)
                    ForEach(files, id: \.0) { f in ShareLink(item: f.1) { Label(f.0, systemImage: "square.and.arrow.up").frame(minHeight: 44) } }
                    Button { importing = true } label: { Label("Restore a backup", systemImage: "square.and.arrow.down").frame(minHeight: 44) }
                    if let message { Text(message).font(.subheadline) }
                }.card()
                Text("Most food values come from USDA FoodData Central. Barcodes come from USDA and Open Food Facts.").font(.footnote).foregroundStyle(Color.soft)
            }
        }
        .scrollDismissesKeyboard(.interactively).scrollSheetLook()
        .onAppear {
            kg = store.weight ?? 75
            files = [("Full backup", store.exportBackup()), ("Food as CSV", store.exportFood()), ("Workouts as CSV", store.exportWorkouts())].compactMap { n, u in u.map { (n, $0) } }
        }
        .onDisappear { store.clearExports() }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { if case let .success(u) = $0 { pending = u } }
        .confirmationDialog("Replace everything in the app with this backup?", isPresented: Binding { pending != nil } set: { if !$0 { pending = nil } }, titleVisibility: .visible, presenting: pending) { u in
            Button("Replace", role: .destructive) { message = store.restore(from: u) ? "Backup restored." : "That file isn't a Pandabs backup. Nothing changed." }
        }
    }
    private func line(_ l: String, _ v: Binding<Double>, _ s: Double) -> some View { HStack { Text(l); Spacer(); Stepped(label: l, value: v, step: s).frame(width: 170) } }
}
