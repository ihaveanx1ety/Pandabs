// Project author: Sid Reddy

import SwiftUI

/// Two short cues per exercise. Shown only when the little animation is tapped.
enum FormTips {
    static let all: [String: [String]] = [
        "Bench press": ["Squeeze your shoulder blades together and keep your feet planted.", "Lower the bar to mid chest, then press up and slightly back."],
        "Incline dumbbell press": ["Set the bench low, around 30 degrees.", "Lower until you feel a stretch, elbows a little tucked."],
        "Push-up": ["Keep a straight line from head to heels.", "Elbows at about 45 degrees, not flared out."],
        "Cable fly": ["Keep a soft bend in your elbows the whole time.", "Think about hugging a tree, not pressing."],
        "Overhead press": ["Squeeze your glutes so your back doesn't arch.", "Move your head back, press up, then head through."],
        "Dumbbell shoulder press": ["Keep your forearms straight up and down.", "Lower to about ear height, no bouncing."],
        "Lateral raise": ["Lead with your elbows and stop at shoulder height.", "Go lighter than you think. No swinging."],
        "Face pull": ["Pull toward your forehead with elbows high.", "Pause and squeeze your rear delts."],
        "Deadlift": ["Keep the bar over mid foot, close to your shins.", "Brace, flat back, then push the floor away."],
        "Barbell row": ["Hinge forward and keep your back flat.", "Pull to your belly button, not your chest."],
        "Pull-up": ["Start from a full hang.", "Drive your elbows down to your pockets."],
        "Lat pulldown": ["Pull the bar to your upper chest, not behind your neck.", "Elbows down, chest up, slow on the way back."],
        "Seated cable row": ["Sit tall and don't rock back and forth.", "Pull to your stomach and squeeze your back."],
        "Dumbbell row": ["Keep your back flat and hips square.", "Pull your elbow toward your hip."],
        "Dumbbell curl": ["Pin your elbows to your sides.", "Lower slowly all the way down."],
        "Barbell curl": ["Pin your elbows to your sides.", "If your hips are swinging, it's too heavy."],
        "Hammer curl": ["Palms face each other the whole time.", "Keep your elbows still."],
        "Triceps pushdown": ["Keep your elbows glued to your sides.", "Lock out at the bottom, slow on the way up."],
        "Overhead triceps extension": ["Point your elbows at the ceiling.", "Get a deep stretch behind your head."],
        "Dip": ["Lean forward for chest, stay upright for triceps.", "Stop when your upper arms are level with the floor."],
        "Back squat": ["Big breath, brace your stomach, then go down.", "Knees follow your toes and heels stay down."],
        "Goblet squat": ["Hold the weight tight to your chest.", "Sit down between your knees."],
        "Leg press": ["Keep your lower back flat on the pad.", "Don't slam your knees straight at the top."],
        "Leg extension": ["Line your knees up with the machine's hinge.", "Squeeze for a second at the top."],
        "Walking lunge": ["Take a long step and drop straight down.", "Push through your front heel."],
        "Romanian deadlift": ["Push your hips back with a slight knee bend.", "Stop when your hamstrings are tight, back flat."],
        "Leg curl": ["Keep your hips pressed into the pad.", "Lower slowly. That's where it works."],
        "Hip thrust": ["Tuck your chin and keep your ribs down.", "Squeeze your glutes at the top, don't arch."],
        "Calf raise": ["Go all the way down for a full stretch.", "Pause at the top. No bouncing."],
        "Hanging knee raise": ["Curl your hips up, not just your knees.", "Don't swing."],
        "Cable crunch": ["Curl your ribs toward your hips.", "Keep your hips still."],
        "Incline press": ["Squeeze your shoulder blades together.", "Lower the bar to your upper chest."],
        "Pec deck": ["Keep your chest up and back on the pad.", "Squeeze in the middle, slow on the way out."],
        "Rope lateral raise": ["Lead with your elbow, stop at shoulder height.", "Keep your body still."],
        "Skullcrusher": ["Keep your upper arms still.", "Lower toward your forehead or just behind it."],
        "Lat pullover": ["Keep your arms almost straight.", "Sweep the bar down to your thighs."],
        "Reverse pec deck": ["Keep a soft bend in your elbows.", "Open wide and squeeze your rear delts."],
        "Shoulder shrug": ["Straight up, straight down. Don't roll.", "Pause at the top."],
        "Seated incline curl": ["Let your arms hang straight down.", "Keep your elbows back and shoulders still."],
        "Preacher curl": ["Keep your armpits snug on the pad.", "Lower slowly and don't drop into the bottom."],
        "Inner thigh machine": ["Sit tall and squeeze slowly.", "Control the way out, no bouncing."],
        "Outer thigh machine": ["Push out with your knees.", "Pause when you're open, then come back slowly."],
        "Weighted crunch": ["Hold the plate on your chest.", "Curl up, don't yank your neck."],
        "Russian twist": ["Turn your chest, not just your arms.", "Keep your back long, not rounded."],
        "Leg raise": ["Press your lower back into the floor.", "Only go as low as you can hold that."],
        "Neck curl": ["Start very light, just your head or a small plate.", "Slow and smooth. Stop if it hurts."],
        "Incline Smith press": ["Set the bench low, around 30 degrees.", "Lower the bar to your upper chest, wrists stacked."],
        "Machine chest press": ["Set the seat so the handles line up with mid chest.", "Shoulder blades back, no shrugging."],
        "Chest-supported row": ["Keep your chest on the pad the whole time.", "Drive your elbows back and pause."],
        "Hack squat": ["Keep your back and hips flat on the pad.", "Go as deep as you can control, heels down."],
        "Treadmill run": ["Short, quick steps that land under your hips.", "Relax your shoulders and look ahead."],
        "Treadmill walk": ["Stand tall and swing your arms.", "Stay off the rails."],
        "Exercise bike": ["Set the seat so your knee stays a little bent at the bottom.", "Smooth circles, no bouncing."],
        "Stair climber": ["Use your whole foot and stand tall.", "Light hands on the rails, don't hang on them."],
        "Rowing machine": ["Legs first, then lean back, then arms.", "Reverse it on the way in: arms, body, legs."],
        "Jump rope": ["Turn the rope with your wrists.", "Tiny hops, soft knees."],
        "Sauna": ["Drink water before and after. New to it? Start with 10 to 15 minutes.", "Feeling dizzy or sick? Get out and cool down."],
        "Incline walk": ["Don't hold the rails.", "Stand tall and take steady steps."],
    ]
}

/// The looping animation, with form cues behind a tap.
struct TipButton: View {
    var exercise: Exercise
    var size = 76.0
    @State private var open = false
    var body: some View {
        Button { open = true } label: {
            MovementView(exercise: exercise).frame(width: size, height: size)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "questionmark.circle.fill").font(.footnote).foregroundStyle(Color.soft).padding(5)
                }
        }
        .buttonStyle(Squish()).accessibilityLabel("How to do \(exercise.name)")
        .sheet(isPresented: $open) {
            VStack(alignment: .leading, spacing: 16) {
                SheetTitle(text: exercise.name)
                MovementView(exercise: exercise).frame(height: 210).frame(maxWidth: .infinity)
                ForEach(FormTips.all[exercise.id] ?? ["Move slowly and stay in control.", "Stop if something hurts."], id: \.self) { t in
                    Label { Text(t) } icon: { Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.sage) }.font(.title3)
                }
            }.sheetLook().presentationDetents([.fraction(0.62), .large])
        }
    }
}
