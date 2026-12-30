// Project author: Sid Reddy

import SwiftUI

#if os(iOS)
@main
struct PandabsApp: App {
    private static let live = Store(url: Store.defaultURL)
    @StateObject private var store = PandabsApp.live
    @Environment(\.scenePhase) private var phase
    @AppStorage("lock") private var lock = false
    init() {
        // The app may be started in the background just for one of these.
        WorkoutActions.run = { action in
            let s = PandabsApp.live
            s.retryLoad()
            switch action {
            case .done(let id): s.tickNext(ifStill: id)
            case .skipRest: s.rest(nil)
            }
            s.saveNow()
            await LiveTimer.shared.settle()
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(store)
                .onChange(of: phase, initial: true) {
                    if phase == .active { store.retryLoad(); store.syncLive() } else { store.saveNow() }
                    LockScreen.shared.phase(phase, on: lock)
                }
        }
    }
}
#endif

enum Tab: String, CaseIterable {
    case today = "Today", train = "Train", trends = "Trends"
    var symbol: String { self == .today ? "fork.knife" : self == .train ? "dumbbell.fill" : "chart.line.uptrend.xyaxis" }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @State var tab = Tab.today
    @State var workoutOpen = true
    @State private var finished: Workout?
    @Namespace private var pill

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.ground.ignoresSafeArea()
            if !store.data.onboarded { OnboardingView().transition(.opacity) } else {
                Group {
                    switch tab {
                    case .today: TodayView()
                    case .train: TrainView(open: $workoutOpen)
                    case .trends: TrendsView()
                    }
                }
                .transition(.opacity.combined(with: .offset(y: 12)))
                .id(tab)
                .environment(\.covered, store.data.active != nil && workoutOpen)
                .safeAreaInset(edge: .bottom) { bar }
                if store.data.active != nil && workoutOpen {
                    ActiveWorkoutView(open: $workoutOpen, finished: $finished).background(Color.ground.ignoresSafeArea())
                        .transition(.move(edge: .bottom)).zIndex(2)
                }
            }
            if let t = store.toast { toast(t).zIndex(3) }
        }
        .foregroundStyle(Color.ink).tint(Color.clay).fontDesign(.rounded)
        .animation(.cozy, value: tab).animation(.cozy, value: workoutOpen).animation(.cozy, value: store.data.onboarded)
        .sensoryFeedback(.success, trigger: store.cheer)
        .sheet(item: $finished) { FinishedView(workout: $0) }
    }

    private var bar: some View {
        VStack(spacing: 8) {
            if let w = store.data.active {
                Button { workoutOpen = true } label: {
                    HStack {
                        Image(systemName: "dumbbell.fill")
                        Text(w.name).lineLimit(1)
                        Spacer()
                        Text(w.start, style: .timer).monospacedDigit()
                        Image(systemName: "chevron.up")
                    }
                    .font(.headline).padding(.horizontal, 20).frame(height: 52)
                    .foregroundStyle(Color.onClay).background(Color.clay, in: .capsule)
                }.buttonStyle(Squish())
            }
            HStack(spacing: 0) {
                ForEach(Tab.allCases, id: \.self) { t in
                    Button { tab = t } label: {
                        VStack(spacing: 3) {
                            Image(systemName: t.symbol).font(.system(size: 18)).frame(height: 22)
                            Text(t.rawValue).font(.footnote.weight(.semibold))
                        }
                        .foregroundStyle(tab == t ? Color.ink : Color.soft)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background { if tab == t { Capsule().fill(Color.well).matchedGeometryEffect(id: "pill", in: pill) } }
                    }
                    .buttonStyle(Squish()).accessibilityAddTraits(tab == t ? .isSelected : [])
                }
            }
            .padding(5).background(Color.card, in: .capsule).shadow(color: .black.opacity(0.12), radius: 14, y: 5)
        }
        .padding(.horizontal, 20).padding(.bottom, 4)
    }

    private func toast(_ t: Store.Toast) -> some View {
        HStack {
            Text(t.text).lineLimit(2)
            Spacer()
            if let undo = t.undo {
                Button("Undo") { withAnimation(.cozy) { undo(); store.toast = nil } }.fontWeight(.bold).frame(minWidth: 52, minHeight: 44)
            }
        }
        .font(.subheadline).padding(.horizontal, 20).frame(minHeight: 52)
        .foregroundStyle(Color.ground).tint(Color.ground).background(Color.ink, in: .capsule)
        .padding(.horizontal, 20).padding(.bottom, 82)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .task(id: t.id) {
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled, store.toast?.id == t.id { withAnimation(.cozy) { store.toast = nil } }
        }
    }
}
