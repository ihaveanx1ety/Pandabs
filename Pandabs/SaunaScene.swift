// Project author: Sid Reddy

import SwiftUI

/// Far infrared cabin: cedar walls, panels that glow softly, and one very relaxed panda.
struct SaunaScene: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Loop(fps: 10, seconds: 20, wake: 0, pose: 0) { t in
                let glow = 0.75 + sin(t * 1.1) * 0.2
                Canvas { g, s in
                    g.fill(Path(CGRect(origin: .zero, size: s)), with: .color(Color(hex: 0x6E4027)))
                    for y in stride(from: 0.0, to: s.height, by: 24) { g.fill(Path(CGRect(x: 0, y: y, width: s.width, height: 2)), with: .color(.black.opacity(0.22))) }
                    let mid = CGPoint(x: s.width / 2, y: s.height * 0.62)
                    g.fill(Path(CGRect(origin: .zero, size: s)), with: .radialGradient(Gradient(colors: [Color(hex: 0xFF7A3D).opacity(0.5 * glow), .clear]), center: mid, startRadius: 10, endRadius: s.width * 0.55))
                    for x in [0.13, 0.87] {
                        let r = CGRect(x: s.width * x - 24, y: s.height * 0.46, width: 48, height: s.height * 0.4)
                        g.fill(Path(roundedRect: r.insetBy(dx: -5, dy: -5), cornerRadius: 10), with: .color(Color(hex: 0x3B2115)))
                        g.fill(Path(roundedRect: r, cornerRadius: 6), with: .color(Color(hex: 0xE8502A).opacity(glow)))
                        for i in 1..<5 { g.fill(Path(CGRect(x: r.minX, y: r.minY + r.height * Double(i) / 5, width: r.width, height: 3)), with: .color(Color(hex: 0xFFC08A).opacity(glow))) }
                    }
                }
            }
            Rectangle().fill(Color(hex: 0xA8683F)).frame(height: 30)
            Rectangle().fill(Color(hex: 0xC98A5A)).frame(height: 7).padding(.bottom, 23)
            PandaView(level: 1, move: .sauna, outline: Color(hex: 0xF4EFEA)).frame(width: 178, height: 145).padding(.bottom, 10)
        }
        .clipped().accessibilityHidden(true)
    }
}
