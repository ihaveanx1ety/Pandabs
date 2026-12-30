// Project author: Sid Reddy

import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

@main
struct PandabsWidgets: WidgetBundle {
    var body: some Widget { WorkoutLive() }
}

private let honey = Color(red: 0.88, green: 0.66, blue: 0.35)
private let espresso = Color(red: 0.11, green: 0.094, blue: 0.086)

struct WorkoutLive: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivity.self) { c in
            VStack(spacing: 12) {
            HStack(spacing: 14) {
                panda(40)
                VStack(alignment: .leading, spacing: 2) {
                    Text(c.state.exercise).font(.headline).lineLimit(1)
                    Text(c.state.detail).font(.subheadline).opacity(0.75).lineLimit(1)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(resting(c) ? "Rest" : c.attributes.name).font(.caption).opacity(0.75)
                    clock(c).font(.title2.bold()).frame(width: 84, alignment: .trailing)
                }
            }
            buttons(c)
            }
            .fontDesign(.rounded)
            .foregroundStyle(.white)
            .padding(16)
            .activityBackgroundTint(espresso)
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { c in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) { panda(28); Text(resting(c) ? "Rest" : c.attributes.name) }
                        .font(.subheadline.bold()).foregroundStyle(honey).padding(.leading, 6)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    clock(c).font(.title2.bold()).frame(width: 84, alignment: .trailing).padding(.trailing, 6)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(c.state.exercise).font(.headline).lineLimit(1)
                        Text(c.state.detail).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                        ProgressView(value: Double(c.state.done), total: Double(max(1, c.state.total))).tint(honey)
                        buttons(c)
                    }
                    .fontDesign(.rounded)
                    .padding(.horizontal, 6).padding(.bottom, 8)
                }
            } compactLeading: {
                panda(24)
            } compactTrailing: {
                clock(c).font(.subheadline.bold()).foregroundStyle(honey).frame(width: 52)
            } minimal: {
                panda(24)
            }
            .keylineTint(honey)
        }
    }

    private func panda(_ size: Double) -> some View {
        Image("Panda").resizable().scaledToFit().frame(width: size, height: size).clipShape(.circle).accessibilityHidden(true)
    }

    @ViewBuilder private func buttons(_ c: ActivityViewContext<WorkoutActivity>) -> some View {
        if let id = c.state.next {
            HStack(spacing: 8) {
                if resting(c) {
                    Button(intent: SkipRestIntent()) { Text("Skip rest").frame(maxWidth: .infinity, minHeight: 24) }.tint(.white)
                }
                Button(intent: SetDoneIntent(id: id)) { Label("Set done", systemImage: "checkmark").frame(maxWidth: .infinity, minHeight: 24) }.tint(honey)
            }
            .font(.subheadline.bold()).buttonBorderShape(.capsule)
        }
    }

    private func resting(_ c: ActivityViewContext<WorkoutActivity>) -> Bool {
        guard let end = c.state.restEnd else { return false }
        return !c.isStale && end > .now
    }

    /// Counts down while resting; otherwise shows the workout's running time.
    @ViewBuilder private func clock(_ c: ActivityViewContext<WorkoutActivity>) -> some View {
        Group {
            if resting(c), let end = c.state.restEnd {
                // Counts down, then up. If the system is slow to show "Go", you see how long rest has been over, never a stuck 0:00.
                Text(end, style: .timer)
            } else if c.state.restEnd != nil, c.state.done < c.state.total {
                Text("Go")
            } else {
                Text(timerInterval: c.attributes.start...c.attributes.start.addingTimeInterval(8 * 3600), countsDown: false)
            }
        }
        .monospacedDigit()
        .multilineTextAlignment(.trailing)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}
