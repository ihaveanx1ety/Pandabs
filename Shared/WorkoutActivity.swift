// Project author: Sid Reddy

#if os(iOS)
import ActivityKit
import Foundation

/// What the Dynamic Island and lock screen show during a workout.
struct WorkoutActivity: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var exercise: String
        var detail: String
        var restEnd: Date?
        var done: Int
        var total: Int
        /// The set "Set done" would tick.
        var next: String?
    }
    var name: String
    var start: Date
}
#endif
