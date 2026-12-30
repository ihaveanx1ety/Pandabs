// Project author: Sid Reddy

import SwiftUI

/// A looping little panda for each movement. Poses are joint angles, so limbs keep their length as they swing.
/// Degrees: 0 points right, 90 down, -90 up. The space is 120 × 120 with the floor at 110.
struct Pose {
    var torso = -90.0, upper = 90.0, fore = 90.0, thigh = 90.0, shin = 90.0
    var backThigh: Double?, backShin: Double?
    var head = 0.0, shrug = 0.0
    var at = CGPoint(x: 60, y: 110)

    func mixed(_ o: Pose, _ k: Double) -> Pose {
        func m(_ a: Double, _ b: Double) -> Double { a + (b - a) * k }
        return Pose(torso: m(torso, o.torso), upper: m(upper, o.upper), fore: m(fore, o.fore), thigh: m(thigh, o.thigh), shin: m(shin, o.shin),
                    backThigh: backThigh.map { m($0, o.backThigh ?? $0) }, backShin: backShin.map { m($0, o.backShin ?? $0) },
                    head: m(head, o.head), shrug: m(shrug, o.shrug), at: CGPoint(x: m(at.x, o.at.x), y: m(at.y, o.at.y)))
    }
}

struct Movement {
    enum Anchor { case foot, hip, hand }
    enum Load { case none, bar, bells, bodyBar, hipBar, footPlate, shinPad }
    var a: Pose, b: Pose
    var anchor = Anchor.foot
    var load = Load.none
    /// Seen from the front: arms and legs are mirrored.
    var front = false
    var bench: CGRect?
    var cable: CGPoint?
    var ramp = false, wheel = false, steps = false, steam = false
    var fixedBar = false

    private static let flat = CGRect(x: 18, y: 78, width: 56, height: 7)
    private static func lying(_ u: Double, _ f: Double, torso: Double = 180, head: Double = 0) -> Pose {
        Pose(torso: torso, upper: u, fore: f, thigh: 10, shin: 90, head: head, at: CGPoint(x: 62, y: 72))
    }
    private static func seated(_ shin: Double) -> Pose { Pose(torso: -98, upper: 80, fore: 50, thigh: 0, shin: shin, at: CGPoint(x: 44, y: 82)) }

    static func of(_ x: Exercise) -> Movement {
        let n = x.name.lowercased()
        func has(_ w: String...) -> Bool { w.contains { n.contains($0) } }
        if x.timed && has("sauna") { return Movement(a: Pose(torso: -96, upper: 78, fore: 20, thigh: 0, shin: 90, at: CGPoint(x: 50, y: 86)), b: Pose(torso: -93, upper: 78, fore: 20, thigh: 0, shin: 90, at: CGPoint(x: 50, y: 85)), anchor: .hip, bench: CGRect(x: 22, y: 95, width: 44, height: 9), steam: true) }
        if x.timed && has("bike", "cycl", "spin") { return Movement(a: Pose(torso: -62, upper: 40, fore: 5, thigh: -8, shin: 105, backThigh: 55, backShin: 100, at: CGPoint(x: 44, y: 68)), b: Pose(torso: -62, upper: 40, fore: 5, thigh: 55, shin: 100, backThigh: -8, backShin: 105, at: CGPoint(x: 44, y: 68)), anchor: .hip, bench: CGRect(x: 32, y: 77, width: 22, height: 6), wheel: true) }
        if has("row") && x.timed { return Movement(a: Pose(torso: -66, upper: 10, fore: 0, thigh: -48, shin: 62, at: CGPoint(x: 48, y: 92)), b: Pose(torso: -112, upper: 110, fore: -10, thigh: 2, shin: 6, at: CGPoint(x: 32, y: 92)), anchor: .hip, bench: CGRect(x: 16, y: 102, width: 88, height: 5), cable: CGPoint(x: 112, y: 76)) }
        if x.timed && has("stair", "step mill") { return Movement(a: Pose(torso: -80, upper: 50, fore: 0, thigh: 10, shin: 95, backThigh: 85, backShin: 105, at: CGPoint(x: 54, y: 62)), b: Pose(torso: -80, upper: 50, fore: 0, thigh: 80, shin: 98, backThigh: 25, backShin: 110, at: CGPoint(x: 54, y: 62)), anchor: .hip, steps: true) }
        if x.timed && has("jump rope", "skipping") { return Movement(a: Pose(upper: 60, fore: 10, thigh: 88, shin: 92, at: CGPoint(x: 60, y: 110)), b: Pose(upper: 66, fore: -10, thigh: 84, shin: 98, at: CGPoint(x: 60, y: 101)), front: false) }
        if x.timed && has("run", "sprint", "jog") { return Movement(a: Pose(torso: -78, upper: 140, fore: 40, thigh: 35, shin: 95, backThigh: 115, backShin: 165, at: CGPoint(x: 58, y: 68)), b: Pose(torso: -78, upper: 50, fore: -40, thigh: 115, shin: 165, backThigh: 35, backShin: 95, at: CGPoint(x: 58, y: 65)), anchor: .hip) }
        if x.timed { return Movement(a: Pose(torso: -82, upper: 125, fore: 70, thigh: 62, shin: 95, backThigh: 112, backShin: 135, at: CGPoint(x: 58, y: 66)),
                                     b: Pose(torso: -82, upper: 62, fore: 10, thigh: 112, shin: 135, backThigh: 62, backShin: 95, at: CGPoint(x: 58, y: 66)), anchor: .hip, ramp: true) }
        if has("push-up", "pushup", "press-up") { return Movement(a: Pose(torso: 205, upper: 90, fore: 90, thigh: 25, shin: 25, at: CGPoint(x: 38, y: 110)), b: Pose(torso: 191, upper: 20, fore: 110, thigh: 14, shin: 14, at: CGPoint(x: 38, y: 110)), anchor: .hand) }
        if has("pull-up", "pullup", "chin-up", "chin up") { return Movement(a: Pose(upper: -62, fore: -85, thigh: 85, shin: 100, at: CGPoint(x: 0, y: 14)), b: Pose(upper: 55, fore: -100, thigh: 85, shin: 110, at: CGPoint(x: 0, y: 14)), anchor: .hand, front: true, fixedBar: true) }
        if n == "dip" || has("dips") { return Movement(a: Pose(torso: -85, thigh: 80, shin: 140, at: CGPoint(x: 60, y: 72)), b: Pose(torso: -72, upper: 160, fore: 60, thigh: 80, shin: 140, at: CGPoint(x: 60, y: 72)), anchor: .hand, fixedBar: true) }
        if has("machine chest press", "machine press") { return Movement(a: Pose(torso: -98, upper: 62, fore: -20, thigh: 0, shin: 92, at: CGPoint(x: 42, y: 88)), b: Pose(torso: -98, upper: 2, fore: 0, thigh: 0, shin: 92, at: CGPoint(x: 42, y: 88)), anchor: .hip, load: .bar, bench: CGRect(x: 30, y: 93, width: 30, height: 7)) }
        if has("skull") { return Movement(a: lying(-90, -90), b: lying(-95, -185), anchor: .hip, load: .bar, bench: flat) }
        if has("overhead triceps") { return Movement(a: Pose(upper: -92, fore: -215), b: Pose(upper: -88, fore: -90), load: .bells) }
        if has("pushdown") { return Movement(a: Pose(torso: -84, upper: 95, fore: -35), b: Pose(torso: -84, upper: 95, fore: 82), cable: CGPoint(x: 88, y: 6)) }
        if has("pullover") { return Movement(a: Pose(torso: -70, upper: -25, fore: -25), b: Pose(torso: -78, upper: 78, fore: 78), cable: CGPoint(x: 108, y: 6)) }
        if has("incline dumbbell press", "incline press", "incline smith", "incline bench") { return Movement(a: lying(40, -90, torso: 212), b: lying(-90, -90, torso: 212), anchor: .hip, load: has("dumbbell") ? .bells : .bar, bench: CGRect(x: 40, y: 80, width: 34, height: 7)) }
        if has("reverse pec", "reverse fly", "rear delt", "face pull") { return Movement(a: Pose(upper: 62, fore: -112, thigh: 82), b: Pose(upper: 2, fore: -60, thigh: 82), load: .bells, front: true) }
        if has("pec dec", "fly") { return Movement(a: Pose(upper: 2, fore: -70, thigh: 82), b: Pose(upper: 62, fore: -112, thigh: 82), load: .bells, front: true) }
        if has("lateral", "side raise") { return Movement(a: Pose(upper: 78, fore: 82, thigh: 82), b: Pose(upper: 2, fore: 4, thigh: 82), load: .bells, front: true) }
        if has("pulldown") { return Movement(a: Pose(upper: -58, fore: -85, thigh: 78), b: Pose(upper: 75, fore: -50, thigh: 78), load: .bar, front: true, cable: CGPoint(x: 60, y: 2)) }
        if has("shrug") { return Movement(a: Pose(), b: Pose(shrug: 6), load: .bells) }
        if has("leg press") { return Movement(a: Pose(torso: 215, upper: 60, fore: 40, thigh: -75, shin: 10, at: CGPoint(x: 46, y: 94)), b: Pose(torso: 215, upper: 60, fore: 40, thigh: -32, shin: -24, at: CGPoint(x: 46, y: 94)), anchor: .hip, load: .footPlate) }
        if has("extension") && x.primary == .quads { return Movement(a: seated(100), b: seated(5), anchor: .hip, load: .shinPad, bench: CGRect(x: 32, y: 87, width: 30, height: 7)) }
        if has("curl") && x.primary == .hamstrings { return Movement(a: seated(5), b: seated(112), anchor: .hip, load: .shinPad, bench: CGRect(x: 32, y: 87, width: 30, height: 7)) }
        if has("lunge", "split squat", "step-up") { return Movement(a: Pose(thigh: 62, shin: 100, backThigh: 108, backShin: 122, at: CGPoint(x: 72, y: 110)), b: Pose(thigh: 8, shin: 92, backThigh: 100, backShin: 165, at: CGPoint(x: 72, y: 110)), load: .bells) }
        if has("thrust", "bridge") { return Movement(a: Pose(torso: 205, upper: 40, fore: 0, thigh: -42, shin: 88, at: CGPoint(x: 60, y: 104)), b: Pose(torso: 181, upper: 40, fore: 0, thigh: 2, shin: 88, at: CGPoint(x: 58, y: 89)), anchor: .hip, load: .hipBar, bench: CGRect(x: 14, y: 95, width: 20, height: 15)) }
        if has("deadlift", "good morning", "swing") { return Movement(a: Pose(torso: -14, thigh: has("romanian") ? 68 : 42, shin: has("romanian") ? 93 : 100), b: Pose(), load: .bar) }
        if has("neck") { return Movement(a: lying(40, 0, head: -12), b: lying(40, 0, head: 48), anchor: .hip, bench: flat) }
        if has("twist") { return Movement(a: Pose(torso: -122, upper: 30, fore: -10, thigh: -38, shin: 45, at: CGPoint(x: 58, y: 102)), b: Pose(torso: -122, upper: 100, fore: 65, thigh: -38, shin: 45, at: CGPoint(x: 58, y: 102)), anchor: .hip, load: .bells) }
        if has("barbell row", "dumbbell row", "bent") { return Movement(a: Pose(torso: -22, upper: 88, fore: 92, thigh: 68, shin: 93), b: Pose(torso: -26, upper: 172, fore: 82, thigh: 68, shin: 93), load: has("dumbbell") ? .bells : .bar) }
        if has("hanging") { return Movement(a: Pose(upper: -90, fore: -90, at: CGPoint(x: 56, y: 12)), b: Pose(upper: -90, fore: -90, thigh: -8, shin: 86, at: CGPoint(x: 56, y: 12)), anchor: .hand, fixedBar: true) }
        if has("leg raise", "knee raise") { return Movement(a: Pose(torso: 180, upper: 15, fore: 0, thigh: 0, shin: 0, at: CGPoint(x: 56, y: 104)), b: Pose(torso: 180, upper: 15, fore: 0, thigh: -84, shin: -84, at: CGPoint(x: 56, y: 104)), anchor: .hip) }
        switch x.primary {
        case .chest: return Movement(a: lying(35, -90), b: lying(-90, -90), anchor: .hip, load: x.equipment == "Dumbbell" ? .bells : .bar, bench: flat)
        case .back: return Movement(a: Pose(torso: -82, upper: 12, fore: 0, thigh: -12, shin: 30, at: CGPoint(x: 38, y: 96)), b: Pose(torso: -94, upper: 118, fore: -4, thigh: -12, shin: 30, at: CGPoint(x: 38, y: 96)), anchor: .hip, bench: CGRect(x: 24, y: 101, width: 28, height: 7), cable: CGPoint(x: 116, y: 76))
        case .shoulders: return Movement(a: Pose(upper: 58, fore: -82), b: Pose(upper: -86, fore: -90), load: x.equipment == "Dumbbell" ? .bells : .bar)
        case .biceps: return Movement(a: Pose(upper: 92, fore: 80), b: Pose(upper: 84, fore: -55), load: .bells)
        case .triceps: return Movement(a: Pose(upper: 95, fore: -35), b: Pose(upper: 95, fore: 82), load: .bells)
        case .quads, .glutes: return Movement(a: Pose(upper: 118, fore: -65), b: Pose(torso: -62, upper: 118, fore: -50, thigh: 8, shin: 110), load: x.equipment == "Dumbbell" ? .bells : .bodyBar)
        case .hamstrings: return Movement(a: Pose(torso: -14, thigh: 68, shin: 93), b: Pose(), load: .bar)
        case .calves: return Movement(a: Pose(), b: Pose(at: CGPoint(x: 60, y: 102)), load: .bells)
        case .hips: return Movement(a: Pose(upper: 80, fore: 95, thigh: 84, shin: 88, at: CGPoint(x: 60, y: 70)), b: Pose(upper: 80, fore: 95, thigh: 42, shin: 76, at: CGPoint(x: 60, y: 70)), anchor: .hip, front: true)
        case .core, .neck, .cardio: return Movement(a: Pose(torso: 180, upper: -50, fore: -150, thigh: -52, shin: 58, at: CGPoint(x: 64, y: 104)), b: Pose(torso: 218, upper: -12, fore: -112, thigh: -52, shin: 58, at: CGPoint(x: 64, y: 104)), anchor: .hip)
        }
    }
}

struct MovementView: View {
    var exercise: Exercise
    /// Long lists show a still pose; only what you're looking at moves.
    var moving = true
    var body: some View {
        let m = Movement.of(exercise)
        Loop(wake: exercise.id, pose: 0.65, moving: moving) { t in
            Canvas { g, s in
                let k = min(s.width, s.height) / 120
                g.translateBy(x: (s.width - 120 * k) / 2, y: (s.height - 120 * k) / 2)
                g.scaleBy(x: k, y: k)
                draw(&g, m, m.a.mixed(m.b, (1 - cos(t * (exercise.timed ? 5 : 2.4))) / 2), t)
            }
        }
        .background(Color.well, in: .rect(cornerRadius: 18, style: .continuous))
        .accessibilityHidden(true)
    }

    private func go(_ p: CGPoint, _ deg: Double, _ len: Double) -> CGPoint {
        CGPoint(x: p.x + cos(deg * .pi / 180) * len, y: p.y + sin(deg * .pi / 180) * len)
    }

    private func draw(_ g: inout GraphicsContext, _ m: Movement, _ p: Pose, _ time: Double) {
        let torso = 28 + p.shrug, U = 15.0, F = 14.0, L = 20.0
        var hip = p.at
        switch m.anchor {
        case .hip: break
        case .foot:
            if m.front { hip = CGPoint(x: 60, y: 70) } else { hip = go(go(p.at, p.shin, -L), p.thigh, -L) }
        case .hand:
            let sh = go(go(p.at, p.fore, -F), p.upper, -U)
            hip = m.front ? CGPoint(x: 60, y: sh.y + torso) : go(sh, p.torso, -torso)
        }
        let shoulder = go(hip, p.torso, torso), head = go(shoulder, p.torso + p.head, 14)
        let elbow = go(shoulder, p.upper, U), hand = go(elbow, p.fore, F)
        let knee = go(hip, p.thigh, L), foot = go(knee, p.shin, L)
        let gear = Color.ink, coat = Color(hex: 0x2E2622), fur = Color(hex: 0xFFFBF5), rim = Color(light: 0x2E2622, dark: 0xC9BBAC)
        func line(_ pts: [CGPoint], _ w: Double, _ c: Color) {
            var q = Path(); q.addLines(pts)
            g.stroke(q, with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
        }
        func flip(_ q: CGPoint) -> CGPoint { CGPoint(x: 120 - q.x, y: q.y) }
        func disc(_ q: CGPoint, _ r: Double, _ c: Color) { g.fill(Path(ellipseIn: CGRect(x: q.x - r, y: q.y - r, width: r * 2, height: r * 2)), with: .color(c)) }

        if m.steam {
            for i in 0..<3 {
                let x = 34.0 + Double(i) * 26
                line((0...8).map { CGPoint(x: x + sin(Double($0) * 0.9 + time * 1.6 + Double(i)) * 4, y: 44 - Double($0) * 4) }, 4, gear.opacity(0.22))
            }
        }
        if m.wheel { g.stroke(Path(ellipseIn: CGRect(x: 58, y: 76, width: 34, height: 34)), with: .color(gear.opacity(0.4)), lineWidth: 5); line([CGPoint(x: 84, y: 84), CGPoint(x: 88, y: 52)], 5, gear.opacity(0.4)) }
        if m.steps { for i in 0..<4 { line([CGPoint(x: 28 + Double(i) * 20, y: 114 - Double(i) * 9), CGPoint(x: 48 + Double(i) * 20, y: 114 - Double(i) * 9)], 5, gear.opacity(0.35)) } }
        if m.ramp { line([CGPoint(x: 18, y: 116), CGPoint(x: 100, y: 102)], 5, gear.opacity(0.35)) }
        else { line([CGPoint(x: 12, y: 114), CGPoint(x: 108, y: 114)], 3, gear.opacity(0.2)) }
        if let b = m.bench { g.fill(Path(roundedRect: b, cornerRadius: 3), with: .color(gear.opacity(0.35))) }
        if let c = m.cable { line([c, m.front ? CGPoint(x: 60, y: hand.y) : hand], 2, gear.opacity(0.45)) }
        if m.fixedBar { m.front ? line([CGPoint(x: 18, y: 14), CGPoint(x: 102, y: 14)], 5, gear) : line([CGPoint(x: hand.x - 14, y: hand.y + 3), CGPoint(x: hand.x + 14, y: hand.y + 3)], 5, gear) }

        let trunk = go(hip, p.torso, torso * 0.62)
        var back: [([CGPoint], Double, Color)] = [], front: [([CGPoint], Double, Color)] = []
        if let bt = p.backThigh, let bs = p.backShin { let k = go(hip, bt, L); back.append(([hip, k, go(k, bs, L)], 8.5, coat)) }
        back.append(([hip, knee, foot], 9, coat))
        if m.front { back.append(([flip(hip), flip(knee), flip(foot)], 9, coat)) }
        else if m.anchor == .foot { back.append(([foot, CGPoint(x: foot.x + 7, y: 110)], 7, coat)) }
        front.append(([shoulder, elbow, hand], 7.5, coat))
        if m.front { front.append(([flip(shoulder), flip(elbow), flip(hand)], 7.5, coat)) }
        func paint(_ parts: [([CGPoint], Double, Color)], _ edge: Color) {
            for q in parts { line(q.0, q.1 + 3, edge) }
            for q in parts { line(q.0, q.1, q.2) }
        }
        paint(back, rim)
        if m.load == .bodyBar { disc(shoulder, 12, gear.opacity(0.85)); disc(shoulder, 4, Color.honey) }
        paint([([hip, shoulder], 15, fur)], rim)
        line([trunk, shoulder], 15, coat)
        if m.steam { line([CGPoint(x: hip.x - 2, y: hip.y - 5), CGPoint(x: hip.x + 9, y: hip.y - 1)], 15, Color.honey) }
        // Head: ears, face, and the eye patches that make him a panda
        let ears = m.front ? [go(head, p.torso - 48, 10.5), go(head, p.torso + 48, 10.5)] : [go(head, p.torso - 40, 10.5), go(head, p.torso + 30, 10.5)]
        for e in ears { disc(e, 5.5, rim) }
        disc(head, 12, rim)
        for e in ears { disc(e, 4, coat) }
        disc(head, 10.5, fur)
        if m.front {
            for d in [-4.2, 4.2] { disc(CGPoint(x: head.x + d, y: head.y), 3, coat); disc(CGPoint(x: head.x + d, y: head.y - 0.4), 1, fur) }
            disc(CGPoint(x: head.x, y: head.y + 4.6), 1.6, coat)
        } else {
            // Looks the way he faces: a quarter turn from the spine
            let face = p.torso + 90, eye = go(go(head, face, 4.5), p.torso, 1.5)
            disc(eye, 3.1, coat); disc(eye, 1, fur)
            disc(go(go(head, face, 9.5), p.torso, -2), 1.8, coat)
        }
        // A pale edge, so black arms still show against the black shoulders
        paint(front, Color(hex: 0xE6DBCD))

        switch m.load {
        case .none, .bodyBar: break
        case .bar:
            if m.front { line([CGPoint(x: 22, y: hand.y), CGPoint(x: 98, y: hand.y)], 4.5, gear) } else { disc(hand, 11, gear.opacity(0.85)); disc(hand, 3, Color.honey) }
        case .bells:
            for h in m.front ? [hand, flip(hand)] : [hand] { line([CGPoint(x: h.x - 5, y: h.y), CGPoint(x: h.x + 5, y: h.y)], 3, gear); for d in [-6.0, 6] { line([CGPoint(x: h.x + d, y: h.y - 3.5), CGPoint(x: h.x + d, y: h.y + 3.5)], 5.5, Color.clay) } }
        case .hipBar: disc(CGPoint(x: hip.x, y: hip.y - 8), 11, gear.opacity(0.85))
        case .footPlate: line([CGPoint(x: foot.x - 6, y: foot.y - 13), CGPoint(x: foot.x + 8, y: foot.y + 11)], 6, gear)
        case .shinPad: disc(CGPoint(x: foot.x, y: foot.y), 6, gear)
        }
    }
}
