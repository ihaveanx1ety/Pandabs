// Project author: Sid Reddy

#if os(iOS)
import AppIntents

/// The buttons in the opened Dynamic Island and on the lock screen. iOS runs these inside the app, without opening it.
enum WorkoutActions {
    enum Action { case done(String), skipRest }
    /// Set by the app at launch. The widget only draws the buttons.
    @MainActor static var run: ((Action) async -> Void)?
}

struct SetDoneIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Set done"
    static let isDiscoverable = false
    /// The set the button was showing, so a double tap can't tick two.
    @Parameter(title: "Set") var id: String
    init() {}
    init(id: String) { self.id = id }
    func perform() async throws -> some IntentResult {
        await WorkoutActions.run?(.done(id))
        return .result()
    }
}

struct SkipRestIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Skip rest"
    static let isDiscoverable = false
    func perform() async throws -> some IntentResult {
        await WorkoutActions.run?(.skipRest)
        return .result()
    }
}
#endif
