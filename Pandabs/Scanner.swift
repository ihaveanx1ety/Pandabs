// Project author: Sid Reddy

#if os(iOS)
import AVFoundation
import SwiftUI

struct ScannerScreen: View {
    @Environment(\.dismiss) private var dismiss
    @State private var blocked = false
    @State private var typed = ""
    var found: (String) -> Void
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if !blocked { Scanner(found: found, blocked: $blocked).ignoresSafeArea() }
            RoundedRectangle(cornerRadius: 28).stroke(.white.opacity(blocked ? 0 : 0.9), lineWidth: 4).frame(width: 290, height: 170)
            VStack {
                HStack { Spacer(); Button { dismiss() } label: { Image(systemName: "xmark").font(.headline).frame(width: 44, height: 44).background(.black.opacity(0.5), in: .circle) }.accessibilityLabel("Close") }
                Spacer()
                if blocked { Text("The camera isn't available. You can allow it in the Settings app, or type the number below.").multilineTextAlignment(.center) }
                HStack {
                    TextField("Or type the barcode", text: $typed).keyboardType(.numberPad).padding(14).background(.white.opacity(0.2), in: .capsule)
                    Button("Find") { found(typed) }.disabled(typed.count < 6).padding(14)
                }
            }.padding(20).foregroundStyle(.white).fontDesign(.rounded)
        }
    }
}

private struct Scanner: UIViewControllerRepresentable {
    var found: (String) -> Void
    @Binding var blocked: Bool
    func makeUIViewController(context: Context) -> Camera { let c = Camera(); c.found = found; c.fail = { blocked = true }; return c }
    func updateUIViewController(_ c: Camera, context: Context) {}
}

private final class Camera: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var found: ((String) -> Void)?
    var fail: (() -> Void)?
    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "camera")
    private var layer: AVCaptureVideoPreviewLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        AVCaptureDevice.requestAccess(for: .video) { ok in DispatchQueue.main.async { ok ? self.begin() : self.fail?() } }
    }
    private func begin() {
        guard let cam = AVCaptureDevice.default(for: .video), let input = try? AVCaptureDeviceInput(device: cam), session.canAddInput(input) else { fail?(); return }
        session.addInput(input)
        let out = AVCaptureMetadataOutput()
        guard session.canAddOutput(out) else { fail?(); return }
        session.addOutput(out)
        out.setMetadataObjectsDelegate(self, queue: .main)
        out.metadataObjectTypes = [.ean13, .ean8, .upce].filter(out.availableMetadataObjectTypes.contains)
        let l = AVCaptureVideoPreviewLayer(session: session)
        l.videoGravity = .resizeAspectFill
        l.frame = view.bounds
        view.layer.addSublayer(l)
        layer = l
        queue.async { [session] in session.startRunning() }
    }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); layer?.frame = view.bounds }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); queue.async { [session] in session.stopRunning() } }
    func metadataOutput(_ o: AVCaptureMetadataOutput, didOutput m: [AVMetadataObject], from c: AVCaptureConnection) {
        guard let code = (m.first as? AVMetadataMachineReadableCodeObject)?.stringValue, let f = found else { return }
        found = nil
        f(code)
    }
}
#endif
