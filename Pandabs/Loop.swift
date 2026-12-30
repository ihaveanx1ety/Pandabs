// Project author: Sid Reddy

import SwiftUI

/// Drives a decorative animation for a few seconds, then stops completely, so an idle screen costs nothing.
/// It starts again when `wake` changes or it scrolls back into view, and does nothing while off screen. Scrolling, taps and transitions aren't affected and run at the screen's full rate.
struct Loop<Wake: Equatable, Content: View>: View {
    var fps = 20.0
    /// Four reps of the panda's 2.6 second lift.
    var seconds = 4 * 2 * Double.pi / 2.4
    var wake: Wake
    /// The moment to show when motion is off.
    var pose = 1.0
    var moving = true
    @ViewBuilder var content: (Double) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduce
    @Environment(\.covered) private var covered
    @State private var began = Date.now
    @State private var awake = true
    @State private var visible = true

    private struct Key: Equatable { var wake: Wake; var shown: Bool }

    var body: some View {
        let frozen = reduce || !moving || ProcessInfo.processInfo.isLowPowerModeEnabled
        if frozen { content(pose) } else {
            TimelineView(.animation(minimumInterval: 1 / fps, paused: !awake || !visible || covered)) { c in
                content(awake ? min(seconds, max(0, c.date.timeIntervalSince(began))) : seconds)
            }
            .onGeometryChange(for: Bool.self) { p in
                p.bounds(of: .scrollView).map { $0.intersects(CGRect(origin: .zero, size: p.size)) } ?? true
            } action: { visible = $0 }
            .task(id: Key(wake: wake, shown: visible && !covered)) {
                guard visible && !covered else { awake = false; return }
                began = .now
                awake = true
                try? await Task.sleep(for: .seconds(seconds))
                if !Task.isCancelled { awake = false }
            }
        }
    }
}
