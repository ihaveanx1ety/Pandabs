// Project author: Sid Reddy

#if os(iOS)
import ActivityKit
import Foundation

/// Keeps one Live Activity in step with the active workout. Updates run in order.
@MainActor
final class LiveTimer {
    static let shared = LiveTimer()
    private var last: WorkoutActivity.ContentState?
    private var running: Date?
    private var queue: Task<Void, Never>?

    /// Waits until the island shows the latest state.
    func settle() async { await queue?.value }

    func show(_ state: WorkoutActivity.ContentState?, name: String, start: Date) {
        if state == last, state == nil ? running == nil && queue != nil : running == start { return }
        last = state
        running = state == nil ? nil : start
        let previous = queue
        queue = Task {
            await previous?.value
            guard let state else {
                for a in Activity<WorkoutActivity>.activities { await a.end(nil, dismissalPolicy: .immediate) }
                return
            }
            // Going stale at the end of a rest is what flips the island to "Go", even with the app closed.
            let rest = state.restEnd.flatMap { $0 > .now ? $0 : nil }
            let content = ActivityContent(state: state, staleDate: rest)
            var found = false
            for a in Activity<WorkoutActivity>.activities {
                if !found, a.activityState != .ended, a.activityState != .dismissed, abs(a.attributes.start.timeIntervalSince(start)) < 1 {
                    found = true
                    await a.update(content)
                } else { await a.end(nil, dismissalPolicy: .immediate) }
            }
            if !found, ActivityAuthorizationInfo().areActivitiesEnabled {
                // iOS only allows this once the app is on screen. Forget the attempt so the next one isn't skipped as a repeat.
                if (try? Activity.request(attributes: WorkoutActivity(name: name, start: start), content: content)) == nil { last = nil; running = nil }
            }
        }
    }
}
#endif
