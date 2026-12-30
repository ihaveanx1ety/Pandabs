// Project author: Sid Reddy

import SwiftUI

/// What the panda is doing, matched to what you train.
enum PandaMove {
    case none, curl, press, pull, squat, walk, sauna

    static func of(_ m: Muscle?) -> PandaMove {
        switch m {
        case .chest, .shoulders, .triceps: .press
        case .back: .pull
        case .biceps: .curl
        case .quads, .hamstrings, .glutes, .calves, .hips: .squat
        case .core, .neck, .cardio: .walk
        case nil: .none
        }
    }
}

/// The mascot. His six-pack is the meter: each ab lights up as `level` goes from 0 to 1.
struct PandaView: View, Animatable {
    var level: Double
    var move = PandaMove.none
    /// Keeps him readable on whatever he stands on.
    var outline = Color(light: 0x261F1C, dark: 0xF4EFEA)
    /// False holds one pose, for tiny pandas.
    var moving = true
    /// Tap him for another set.
    @State private var taps = 0
    var animatableData: Double { get { level } set { level = newValue } }

    var body: some View {
        Loop(wake: ["\(move)", "\(taps)", "\(level)"], moving: moving) { t in
            Canvas { g, size in
                let k = min(size.width / 364, size.height / 280)
                g.translateBy(x: (size.width - 300 * k) / 2, y: size.height - 280 * k)
                g.scaleBy(x: k, y: k)
                draw(&g, t)
            }
        }
        .onTapGesture { taps += 1 }
        .accessibilityHidden(true)
    }

    private func draw(_ g: inout GraphicsContext, _ t: Double) {
        let coat = Color(hex: 0x2E2622), fur = Color(hex: 0xFFFBF5), shade = Color(hex: 0xE6DBCD), honey = Color(hex: 0xE0A958), clay = Color(hex: 0xD96B43)
        /// 0 to 1 and back, one rep at a time.
        let k = (1 - cos(t * 2.4)) / 2
        let b = move == .squat ? k * 22 : move == .none || move == .curl ? sin(t * 1.8) * 2 : 0
        func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }
        func oval(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> Path { Path(ellipseIn: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h)) }
        func limb(_ p: [CGPoint], _ w: Double) -> Path { var q = Path(); q.addLines(p); return q.strokedPath(StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round)) }

        g.fill(oval(150, 268, 170, 16), with: .color(.black.opacity(0.18)))

        /// Bends the elbow so the arm always reaches the hand.
        func arm(_ sh: CGPoint, _ hand: CGPoint, _ side: Double) -> Path {
            let dx = hand.x - sh.x, dy = hand.y - sh.y, d = max(1, hypot(dx, dy)), l = 50.0
            let h = d < 2 * l ? (l * l - d * d / 4).squareRoot() : 0
            var n = pt(-dy / d, dx / d)
            // Of the two ways to bend, take the one that points outward, then downward.
            if n.x * side + n.y * 0.6 < 0 { n = pt(-n.x, -n.y) }
            return limb([sh, pt((sh.x + hand.x) / 2 + n.x * h, (sh.y + hand.y) / 2 + n.y * h), hand], 27)
        }
        let shL = pt(96, 156 + b), shR = pt(204, 156 + b)
        var handL = pt(26, 126 + b), handR = pt(262, 118 + b + sin(t * 1.8 + 1) * 3)
        var bulge = 42.0, step = 0.0
        switch move {
        case .none: break
        case .curl:
            let a = (150 + k * 110) * .pi / 180
            handL = pt(50 + cos(a) * 46, 168 + b + sin(a) * 46)
            bulge = 30 + k * 12
        case .press: handL = pt(92 - k * 22, 178 + k * 6); handR = pt(208 + k * 22, 178 + k * 6)
        case .pull: handL = pt(44 + k * 10, 14 + k * 138); handR = pt(256 - k * 10, 14 + k * 138)
        case .squat: handL = pt(46, 128 + b); handR = pt(254, 128 + b)
        case .sauna: handL = pt(78, 224); handR = pt(222, 224)
        case .walk:
            step = sin(t * 4)
            handL = pt(62, 214 + step * 16); handR = pt(238, 214 - step * 16)
        }

        let sink = move == .squat ? k * 14 : 0
        let knee = move == .squat ? k * 26 : 0
        var torso = Path()
        torso.move(to: pt(90, 142 + b))
        torso.addQuadCurve(to: pt(210, 142 + b), control: pt(150, 122 + b))
        torso.addQuadCurve(to: pt(190, 236 + sink), control: pt(212, 190 + b))
        torso.addQuadCurve(to: pt(110, 236 + sink), control: pt(150, 250 + sink))
        torso.addQuadCurve(to: pt(90, 142 + b), control: pt(88, 190 + b))
        let head = Path(roundedRect: CGRect(x: 88, y: 32 + b, width: 124, height: 98), cornerRadius: 48, style: .continuous)

        let hipY = 232 + sink, kneeY = 246 + sink / 3
        let footL = pt(120 - knee * 0.6, 258 - max(0, step) * 12), footR = pt(180 + knee * 0.6, 258 - max(0, -step) * 12)
        let legL = limb([pt(126, hipY), pt(120 - knee, kneeY), footL], 36)
        let legR = limb([pt(174, hipY), pt(180 + knee, kneeY), footR], 36)
        let legs: [(Path, Color)] = [(legL, coat), (legR, coat)]
        var arms: [(Path, Color)] = [(arm(shL, handL, -1), coat), (arm(shR, handR, 1), coat)]
        if move == .none || move == .curl {
            arms.append((oval(70, 156 + b, 44, bulge), coat))
            arms.append((oval(230, 156 + b, 44, 40), coat))
        }
        let core: [(Path, Color)] = [
            (torso, fur),
            (oval(102, 40 + b, 40, 40), coat), (oval(198, 40 + b, 40, 40), coat),
            (head, fur),
        ]
        func paint(_ parts: [(Path, Color)]) {
            for (p, _) in parts { g.stroke(p, with: .color(outline), style: StrokeStyle(lineWidth: 9, lineJoin: .round)) }
            for (p, c) in parts { g.fill(p, with: .color(c)) }
        }
        /// Bar and plates through both hands. `size` grows when it is pushed toward you.
        func bar(_ y: Double, _ size: Double) {
            let half = 128 * size
            var parts: [(Path, Color)] = [(limb([pt(150 - half, y), pt(150 + half, y)], 7 * size), shade)]
            for d in [-1.0, 1.0] {
                let outer = 150 + d * (half - 8), inner = 150 + d * (half - 24)
                parts.append((limb([pt(outer, y - 22 * size), pt(outer, y + 22 * size)], 13 * size), honey))
                parts.append((limb([pt(inner, y - 14 * size), pt(inner, y + 14 * size)], 10 * size), clay))
            }
            paint(parts)
        }
        if move == .squat { bar(handL.y, 1) }
        if move == .press || move == .pull { paint(legs + core) } else { paint(legs + arms + core) }

        g.drawLayer { c in
            // Black shoulder yoke, as real pandas have
            c.clip(to: torso)
            c.fill(limb([pt(84, 134 + b), pt(150, 122 + b), pt(216, 134 + b)], 26), with: .color(coat))
        }
        for x in [127.0, 173] {
            var pec = Path()
            pec.move(to: pt(x - 20, 158 + b))
            pec.addQuadCurve(to: pt(x + 20, 158 + b), control: pt(x, 182 + b))
            g.stroke(pec, with: .color(shade), style: StrokeStyle(lineWidth: 5, lineCap: .round))
        }
        // The six-pack, filled from the bottom row up
        let l = min(1, max(0, level)) * 6
        for i in 0..<6 {
            let r = CGRect(x: i % 2 == 0 ? 121 : 152, y: 220 - Double(i / 2) * 21 + (move == .squat ? sink * 0.95 : b * 0.5), width: 27, height: 17)
            let ab = Path(roundedRect: r, cornerRadius: 7, style: .continuous), f = min(1, max(0, l - Double(i)))
            g.fill(ab, with: .color(shade))
            g.drawLayer { c in
                c.clip(to: ab)
                c.fill(Path(CGRect(x: r.minX, y: r.maxY - r.height * f, width: r.width, height: r.height)), with: .color(clay))
                c.fill(limb([pt(r.minX + 7, r.minY + 5), pt(r.minX + 14, r.minY + 5)], 3), with: .color(.white.opacity(0.55)))
            }
        }

        if move == .sauna {
            var towel = Path()
            towel.move(to: pt(98, 204)); towel.addQuadCurve(to: pt(202, 204), control: pt(150, 216))
            towel.addLine(to: pt(210, 256)); towel.addQuadCurve(to: pt(90, 256), control: pt(150, 268)); towel.closeSubpath()
            paint([(towel, Color(hex: 0xF2D9B8))])
            g.drawLayer { c in
                c.clip(to: towel)
                for y in [236.0, 246] { c.fill(limb([pt(84, y), pt(150, y + 7), pt(216, y)], 4), with: .color(clay)) }
            }
            g.fill(limb([pt(176, 214), pt(186, 238)], 12), with: .color(Color(hex: 0xE3C39B)))
        }

        // Face
        g.drawLayer { c in
            c.clip(to: head)
            c.fill(Path(CGRect(x: 80, y: 46 + b, width: 140, height: 13)), with: .color(clay))
            c.fill(Path(CGRect(x: 80, y: 51 + b, width: 140, height: 3)), with: .color(fur))
        }
        let blink = move == .sauna || t.truncatingRemainder(dividingBy: 4.2) < 0.14 
        if move == .sauna {
            // Sweat rolls down and starts again
            for (i, x) in [104.0, 196, 128, 176, 112, 188].enumerated() {
                let f = (t * 0.22 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1), top = i < 2 ? 70.0 : 146
                g.fill(oval(x, top + f * 46, 7, 11), with: .color(Color(hex: 0x7CC4E0).opacity(sin(f * .pi))))
            }
        }
        for (x, a) in [(124.0, 0.45), (176, -0.45)] {
            var e = g
            e.translateBy(x: x, y: 86 + b)
            e.rotate(by: .radians(a))
            e.fill(oval(0, 0, 28, 35), with: .color(coat))
            e.rotate(by: .radians(-a))
            if blink { e.fill(oval(0, -1, 12, 3), with: .color(fur)) } else {
                e.fill(oval(0, -2, 13, 14), with: .color(fur))
                e.fill(oval(1.5, -1, 7, 8), with: .color(coat))
            }
        }
        // One cocky eyebrow
        g.fill(limb([pt(164, 66 + b), pt(186, 61 + b)], 5), with: .color(coat))
        g.fill(limb([pt(115, 66 + b), pt(134, 68 + b)], 5), with: .color(coat))
        g.fill(oval(150, 99 + b, 16, 10), with: .color(coat))
        var smirk = Path()
        smirk.move(to: pt(139, 111 + b))
        smirk.addQuadCurve(to: pt(166, 107 + b), control: pt(156, 121 + b))
        g.stroke(smirk, with: .color(coat), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        for x in [104.0, 196] { g.fill(oval(x, 106 + b, 14, 8), with: .color(clay.opacity(0.35))) }

        switch move {
        case .press:
            bar(handL.y, 0.86 + k * 0.2)
            paint(arms)
        case .pull:
            // The bar comes down in front of his face to the upper chest
            for x in [-104.0, 104] { g.stroke(Path { $0.move(to: pt(150, -60)); $0.addLine(to: pt(150 + x, handL.y)) }, with: .color(outline.opacity(0.6)), lineWidth: 3) }
            paint([(limb([pt(18, handL.y), pt(282, handL.y)], 9), honey)])
            paint(arms)
        case .curl:
            g.fill(limb([pt(handL.x - 20, handL.y), pt(handL.x + 20, handL.y)], 7), with: .color(shade))
            for x in [-24.0, 24] { g.fill(limb([pt(handL.x + x, handL.y - 12), pt(handL.x + x, handL.y + 12)], 13), with: .color(honey)) }
            g.fill(oval(handL.x, handL.y, 22, 22), with: .color(coat))
        default: break
        }
    }
}

/// A round window onto snowy hills and bamboo, with a ledge for the panda.
struct SceneView: View {
    var level: Double
    var move: PandaMove
    var hop: Int
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var flakes: [(x: Double, y: Double, r: Double)] = (0..<26).map { _ in (.random(in: 0...1), .random(in: 0...1), .random(in: 1.2...3)) }

    private var sky: [Color] {
        switch Calendar.current.component(.hour, from: .now) {
        case 6..<10: [Color(hex: 0xF9B9A0), Color(hex: 0xFBE0C4)]
        case 10..<16: [Color(hex: 0x8CC3D6), Color(hex: 0xDDEFEA)]
        case 16..<20: [Color(hex: 0x8C5A4E), Color(hex: 0xF0A66B)]
        default: [Color(hex: 0x1E2436), Color(hex: 0x4F4A5E)]
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(light: 0xA8623F, dark: 0x33271F), Color(light: 0xC98A62, dark: 0x4C382C)], startPoint: .top, endPoint: .bottom)
            Loop(fps: 12, seconds: 12, wake: hop, pose: 0) { t in
                Canvas { g, s in window(&g, s, t) }
            }
            Rectangle().fill(Color(light: 0x5E3A28, dark: 0x241B17)).frame(height: 34)
            Rectangle().fill(Color(light: 0x7A4D36, dark: 0x3B2C24)).frame(height: 10).padding(.bottom, 26)
            PandaView(level: level, move: move, outline: Color(hex: 0xF4EFEA)).frame(width: 262, height: 245).padding(.bottom, 18)
                .keyframeAnimator(initialValue: 0.0, trigger: still ? 0 : hop) { v, y in v.offset(y: y) } keyframes: { _ in
                    SpringKeyframe(-26, duration: 0.2); SpringKeyframe(0, duration: 0.5, spring: .bouncy)
                }
        }
        .clipped()
    }

    private func window(_ g: inout GraphicsContext, _ s: CGSize, _ t: Double) {
        let r = CGRect(x: s.width / 2 - 142, y: 112, width: 284, height: s.height)
        let frame = Path(roundedRect: r, cornerRadius: 142)
        g.drawLayer { c in
            c.clip(to: frame)
            c.fill(Path(r), with: .linearGradient(Gradient(colors: sky), startPoint: CGPoint(x: 0, y: r.minY), endPoint: CGPoint(x: 0, y: s.height)))
            c.fill(Path(ellipseIn: CGRect(x: r.maxX - 104, y: r.minY + 34, width: 42, height: 42)), with: .color(Color(hex: 0xFFF1CF)))
            for (i, o) in [0.35, 0.65].enumerated() {
                var h = Path()
                h.move(to: CGPoint(x: r.minX, y: s.height))
                for x in stride(from: r.minX, through: r.maxX, by: 6) {
                    h.addLine(to: CGPoint(x: x, y: s.height - 116 + Double(i) * 34 + sin(x / (52 - Double(i) * 14) + Double(i) * 2) * 20))
                }
                h.addLine(to: CGPoint(x: r.maxX, y: s.height)); h.closeSubpath()
                c.fill(h, with: .color(.white.opacity(o)))
            }
            for (x, h) in [(34.0, 200.0), (52, 150), (238, 215), (258, 165)] {
                let sway = sin(t * 0.6 + x) * 4
                var q = Path()
                q.move(to: CGPoint(x: r.minX + x, y: s.height)); q.addLine(to: CGPoint(x: r.minX + x + sway, y: s.height - h))
                c.stroke(q, with: .color(Color(hex: 0x6B8262)), style: StrokeStyle(lineWidth: 9, dash: [30, 2.5]))
                for d in [-1.0, 1] { c.fill(Path(ellipseIn: CGRect(x: r.minX + x + sway + (d < 0 ? -24 : 2), y: s.height - h + 12 - d * 7, width: 22, height: 8)), with: .color(Color(hex: 0x849E7A))) }
            }
            for f in flakes {
                let y = (f.y + t * 0.02 * f.r).truncatingRemainder(dividingBy: 1)
                let p = CGPoint(x: r.minX + f.x * r.width + sin(t * 0.7 + f.y * 9) * 8, y: r.minY + y * r.height)
                c.fill(Path(ellipseIn: CGRect(x: p.x, y: p.y, width: f.r * 2, height: f.r * 2)), with: .color(.white.opacity(0.85)))
            }
        }
        g.stroke(frame, with: .color(Color(light: 0xF2E2CB, dark: 0x8A6A52)), lineWidth: 11)
    }
}
