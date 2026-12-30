// Project author: Sid Reddy

import SwiftUI

/// A cherry tree that starts bare and is in full flower after 45 minutes of training.
struct SakuraScene: View {
    var start: Date
    var level: Double
    var move: PandaMove
    static let fullBloom = 45.0 * 60

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(light: 0x7C5A66, dark: 0x2B2230), Color(light: 0xE3A99A, dark: 0x6B4A4C)], startPoint: .top, endPoint: .bottom)
            // The tree changes slowly, so every fifteen seconds is plenty.
            TimelineView(.periodic(from: start, by: 15)) { c in
                let bloom = min(1, max(0, c.date.timeIntervalSince(start) / Self.fullBloom))
                ZStack {
                    Canvas { g, s in Self.tree(&g, s, bloom) }
                    if bloom > 0.7 { petals(Int((bloom - 0.7) / 0.3 * 16) + 2) }
                }
            }
            Rectangle().fill(Color(light: 0x6B8262, dark: 0x3A4634)).frame(height: 20)
            PandaView(level: level, move: move, outline: Color(hex: 0xF4EFEA)).frame(width: 172, height: 140).padding(.bottom, 6)
        }
        .clipped().accessibilityHidden(true)
    }

    private func petals(_ n: Int) -> some View {
        Loop(fps: 15, seconds: 12, wake: level, pose: 0) { t in
            Canvas { g, s in
                for i in 0..<n {
                    let a = Double(i) * 0.618, fall = (t * (0.05 + a.truncatingRemainder(dividingBy: 0.04)) + a).truncatingRemainder(dividingBy: 1)
                    var p = g
                    p.translateBy(x: ((a * 3.7).truncatingRemainder(dividingBy: 1)) * s.width + sin(t * 0.9 + Double(i)) * 18, y: fall * s.height)
                    p.rotate(by: .radians(t * 0.8 + Double(i)))
                    p.fill(Path(ellipseIn: CGRect(x: -4, y: -2.5, width: 8, height: 5)), with: .color(Color(hex: 0xFFD3DC)))
                }
            }
        }
    }

    // MARK: Tree

    private struct Branch { var a: CGPoint, b: CGPoint, w: Double }
    private struct Bud { var at: CGPoint, r: Double, opens: Double, tone: Int }

    /// Grown once from a fixed seed, so it is the same tree every time. x runs from -1 to 1, y from 0 (ground) up.
    private static let shape: ([Branch], [Bud]) = {
        var seed: UInt64 = 11
        func rnd(_ lo: Double, _ hi: Double) -> Double {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return lo + (hi - lo) * Double(seed >> 33) / Double(1 << 31)
        }
        var branches: [Branch] = [], buds: [Bud] = []
        func grow(_ p: CGPoint, _ dir: Double, _ len: Double, _ w: Double, _ depth: Int) {
            let q = CGPoint(x: p.x + cos(dir) * len, y: p.y + sin(dir) * len)
            branches.append(Branch(a: p, b: q, w: w))
            if depth <= 2 {
                for _ in 0..<3 {
                    let k = rnd(0.2, 1)
                    buds.append(Bud(at: CGPoint(x: p.x + (q.x - p.x) * k + rnd(-0.05, 0.05), y: p.y + (q.y - p.y) * k + rnd(-0.05, 0.05)), r: rnd(0.028, 0.05), opens: rnd(0.02, 0.85), tone: Int(rnd(0, 3))))
                }
            }
            guard depth > 0 else { return }
            for side in [-1.0, 1] { grow(q, dir + side * rnd(0.3, 0.62), len * rnd(0.68, 0.84), w * 0.66, depth - 1) }
        }
        for (x, lean) in [(-0.62, 1.25), (0.66, 1.9)] { grow(CGPoint(x: x, y: 0), lean, 0.3, 0.05, 5) }
        return (branches, buds.sorted { $0.opens < $1.opens })
    }()

    private static func tree(_ g: inout GraphicsContext, _ s: CGSize, _ bloom: Double) {
        let k = s.width / 2
        func at(_ p: CGPoint) -> CGPoint { CGPoint(x: s.width / 2 + p.x * k, y: s.height - 14 - p.y * k) }
        for b in shape.0 {
            g.stroke(Path { $0.move(to: at(b.a)); $0.addLine(to: at(b.b)) }, with: .color(Color(hex: 0x4A332B)), style: StrokeStyle(lineWidth: max(1.5, b.w * k), lineCap: .round))
        }
        let tones = [Color(hex: 0xFFC4D0), Color(hex: 0xF7A3B6), Color(hex: 0xFFE1E7)]
        for b in shape.1 {
            let open = min(1, max(0, (bloom - b.opens) / 0.15))
            guard open > 0 else { break }
            let c = at(b.at), r = b.r * k * open
            for i in 0..<5 {
                let a = Double(i) * 2 * .pi / 5 + b.opens * 9
                g.fill(Path(ellipseIn: CGRect(x: c.x + cos(a) * r * 0.55 - r * 0.5, y: c.y + sin(a) * r * 0.55 - r * 0.5, width: r, height: r)), with: .color(tones[b.tone]))
            }
            g.fill(Path(ellipseIn: CGRect(x: c.x - r * 0.2, y: c.y - r * 0.2, width: r * 0.4, height: r * 0.4)), with: .color(Color(hex: 0xD96B7E)))
        }
    }
}
