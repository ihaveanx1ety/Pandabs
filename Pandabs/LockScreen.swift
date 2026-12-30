// Project author: Sid Reddy

#if os(iOS)
import LocalAuthentication
import SwiftUI

/// Covers the whole app, sheets included, in its own window. Also hides it in the app switcher.
@MainActor
final class LockScreen {
    static let shared = LockScreen()
    private var window: UIWindow?
    private var locked = true
    private var asking = false
    /// Prompt by itself once per lock; after a cancel, wait for the Unlock button.
    private var prompted = false

    func phase(_ p: ScenePhase, on: Bool) {
        guard on else { locked = false; hide(); return }
        switch p {
        case .active:
            guard locked else { hide(); return }
            show()
            if !prompted { prompted = true; unlock() }
        case .inactive: show()
        // The Face ID prompt itself only makes the app inactive, so locking here can't loop.
        case .background: locked = true; prompted = asking; show()
        @unknown default: show()
        }
    }

    private func show() {
        guard window == nil, let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .alert + 1
        w.rootViewController = UIHostingController(rootView: Cover { [weak self] in self?.unlock() })
        w.isHidden = false
        window = w
    }
    private func hide() { window?.isHidden = true; window = nil }

    private func unlock() {
        guard locked else { hide(); return }
        guard !asking else { return }
        let c = LAContext()
        var e: NSError?
        guard c.canEvaluatePolicy(.deviceOwnerAuthentication, error: &e) else {
            // With no passcode set on the phone there is nothing to check against.
            if (e as? LAError)?.code == .passcodeNotSet { locked = false; hide() }
            return
        }
        asking = true
        Task {
            let ok = (try? await c.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Open your log")) ?? false
            asking = false
            if ok { locked = false; hide() }
        }
    }

    private struct Cover: View {
        var open: () -> Void
        var body: some View {
            VStack(spacing: 24) {
                PandaView(level: 0.6).frame(width: 220, height: 206)
                Button("Unlock", action: open).buttonStyle(BigButton()).frame(width: 200)
            }.frame(maxWidth: .infinity, maxHeight: .infinity).background(Color.ground).fontDesign(.rounded)
        }
    }
}
#endif
