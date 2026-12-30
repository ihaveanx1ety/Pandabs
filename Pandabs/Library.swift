// Project author: Sid Reddy

import Foundation

/// Built-in foods and exercises. Nutrition values are rounded per serving, mostly from USDA FoodData Central (October 2026).
enum Library {
    static let exercises: [Exercise] = [
        ("Bench press", Muscle.chest, [Muscle.triceps, .shoulders], "Barbell"),
        ("Incline dumbbell press", .chest, [.shoulders, .triceps], "Dumbbell"),
        ("Push-up", .chest, [.triceps, .core], "Bodyweight"),
        ("Cable fly", .chest, [], "Cable"),
        ("Overhead press", .shoulders, [.triceps], "Barbell"),
        ("Dumbbell shoulder press", .shoulders, [.triceps], "Dumbbell"),
        ("Lateral raise", .shoulders, [], "Dumbbell"),
        ("Face pull", .shoulders, [.back], "Cable"),
        ("Deadlift", .back, [.hamstrings, .glutes], "Barbell"),
        ("Barbell row", .back, [.biceps], "Barbell"),
        ("Pull-up", .back, [.biceps], "Bodyweight"),
        ("Lat pulldown", .back, [.biceps], "Cable"),
        ("Seated cable row", .back, [.biceps], "Cable"),
        ("Dumbbell row", .back, [.biceps], "Dumbbell"),
        ("Dumbbell curl", .biceps, [], "Dumbbell"),
        ("Barbell curl", .biceps, [], "Barbell"),
        ("Hammer curl", .biceps, [], "Dumbbell"),
        ("Triceps pushdown", .triceps, [], "Cable"),
        ("Overhead triceps extension", .triceps, [], "Dumbbell"),
        ("Dip", .triceps, [.chest], "Bodyweight"),
        ("Back squat", .quads, [.glutes, .hamstrings], "Barbell"),
        ("Goblet squat", .quads, [.glutes], "Dumbbell"),
        ("Leg press", .quads, [.glutes], "Machine"),
        ("Leg extension", .quads, [], "Machine"),
        ("Walking lunge", .quads, [.glutes], "Dumbbell"),
        ("Romanian deadlift", .hamstrings, [.glutes, .back], "Barbell"),
        ("Leg curl", .hamstrings, [], "Machine"),
        ("Hip thrust", .glutes, [.hamstrings], "Barbell"),
        ("Calf raise", .calves, [], "Machine"),
        ("Hanging knee raise", .core, [], "Bodyweight"),
        ("Cable crunch", .core, [], "Cable"),
        ("Incline press", .chest, [.shoulders, .triceps], "Barbell"),
        ("Pec deck", .chest, [], "Machine"),
        ("Rope lateral raise", .shoulders, [], "Cable"),
        ("Skullcrusher", .triceps, [], "Barbell"),
        ("Lat pullover", .back, [], "Cable"),
        ("Reverse pec deck", .shoulders, [.back], "Machine"),
        ("Shoulder shrug", .back, [], "Dumbbell"),
        ("Seated incline curl", .biceps, [], "Dumbbell"),
        ("Preacher curl", .biceps, [], "Barbell"),
        ("Inner thigh machine", .hips, [], "Machine"),
        ("Outer thigh machine", .hips, [.glutes], "Machine"),
        ("Weighted crunch", .core, [], "Plate"),
        ("Russian twist", .core, [], "Plate"),
        ("Leg raise", .core, [], "Bodyweight"),
        ("Neck curl", .neck, [], "Plate"),
        ("Incline Smith press", .chest, [.shoulders, .triceps], "Machine"),
        ("Machine chest press", .chest, [.triceps, .shoulders], "Machine"),
        ("Chest-supported row", .back, [.biceps], "Machine"),
        ("Hack squat", .quads, [.glutes], "Machine"),
        ("Incline walk", .cardio, [], "Treadmill"),
        ("Treadmill run", .cardio, [], "Treadmill"),
        ("Treadmill walk", .cardio, [], "Treadmill"),
        ("Exercise bike", .cardio, [], "Machine"),
        ("Stair climber", .cardio, [], "Machine"),
        ("Rowing machine", .cardio, [], "Machine"),
        ("Jump rope", .cardio, [], "Rope"),
        ("Sauna", .cardio, [], "Recovery"),
    ].map { Exercise(id: $0.0, name: $0.0, primary: $0.1, secondary: $0.2, equipment: $0.3) }

    static let heavy = "6–8 reps, to failure"
    static let sauna = "Far infrared, 145°F"
    static let walk = "Incline 13.0, speed 2.7–3.0"

    static let mySplit = Split(name: "Push pull legs", about: "Two heavy sets to failure, then an incline walk.", routines: starterRoutines)

    static let starterRoutines: [Routine] = [
        lift("Push", ["Bench press", "Incline press", "Pec deck", "Dumbbell shoulder press", "Rope lateral raise", "Skullcrusher", "Triceps pushdown"], finisher: "Dip"),
        lift("Pull", ["Lat pulldown", "Seated cable row", "Lat pullover", "Reverse pec deck", "Shoulder shrug", "Seated incline curl", "Hammer curl", "Preacher curl"], finisher: "Pull-up"),
        lift("Legs", ["Calf raise", "Leg curl", "Back squat", "Romanian deadlift", "Leg extension", "Inner thigh machine", "Outer thigh machine"], finisher: nil),
        Routine(name: "Active rest", items: ["Weighted crunch", "Russian twist", "Leg raise", "Neck curl"].map { RoutineItem(exerciseID: $0, sets: 2, reps: 12) }
            + [RoutineItem(exerciseID: "Incline walk", sets: 1, reps: 60, note: walk)]),
    ]
    private static func lift(_ name: String, _ ids: [String], finisher: String?) -> Routine {
        var items = ids.map { RoutineItem(exerciseID: $0, sets: 2, reps: 8, note: heavy) }
        if let finisher { items.append(RoutineItem(exerciseID: finisher, sets: 1, reps: 10, note: "To failure")) }
        items.append(RoutineItem(exerciseID: "Incline walk", sets: 1, reps: 30, note: walk))
        return Routine(name: name, items: items)
    }

    static let foods: [Food] = (table + "\n" + fastFood + "\n" + productRows).split(separator: "\n").map { line in
        let p = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        return Food(id: p[0], name: p[0], aliases: p[1].split(separator: ",").map(String.init), serving: p[2], grams: Double(p[3]),
                    macros: Macros(kcal: Double(p[4])!, protein: Double(p[5])!, carbs: Double(p[6])!, fat: Double(p[7])!))
    }

    // name | other names | serving | grams | kcal | protein | carbs | fat
    private static let table = """
Egg|eggs,boiled egg,fried egg,scrambled eggs|1 large|50|72|6.3|0.4|4.8
Egg white|egg whites|1 large|33|17|3.6|0.2|0.1
Bacon|bacon strips|1 slice|8|43|3|0.1|3.3
Sausage link|sausage,breakfast sausage|1 link|23|90|3.1|0.2|8.6
Oatmeal, cooked|oatmeal,porridge|1 cup|234|158|6|27|3.2
Rolled oats, dry|oats,rolled oats|1/2 cup|40|150|5|27|3
Granola||1/2 cup|55|260|6|36|11
Cereal|corn flakes,cheerios|1 cup|30|115|2.5|25|1
Pancake|pancakes|1 medium|40|90|2.5|11|3.8
Waffle|waffles|1 round|75|218|6|25|10.6
Bagel|bagels|1 bagel|100|265|10.5|52|1.6
Croissant|croissants|1 medium|57|231|4.7|26|12
Sourdough bread|sourdough,sourdough toast|1 slice|50|136|5.4|26|1.2
White bread|bread,toast|1 slice|28|75|2.5|14|1
Whole wheat bread|wheat bread,whole wheat toast,brown bread|1 slice|32|81|4|13.8|1.1
English muffin||1 muffin|57|132|5|26|1
Flour tortilla|tortilla,wrap|1 medium|45|140|3.7|23.5|3.5
Corn tortilla||1 tortilla|24|52|1.4|10.7|0.7
Pita bread|pita|1 large|60|165|5.5|33|0.7
Naan||1 piece|90|262|8.7|45|5
Butter||1 tbsp|14|102|0.1|0|11.5
Olive oil|oil,cooking oil|1 tbsp|13.5|119|0|0|13.5
Mayonnaise|mayo|1 tbsp|14|94|0.1|0.1|10
Ketchup||1 tbsp|17|17|0.2|4.7|0
Honey||1 tbsp|21|64|0.1|17|0
Jam|jelly|1 tbsp|20|56|0.1|14|0
Maple syrup|syrup|1 tbsp|20|52|0|13.4|0
Sugar||1 tsp|4|16|0|4.2|0
Peanut butter|pb|1 tbsp|16|94|3.6|3.5|8
Almond butter||1 tbsp|16|98|3.4|3|8.9
Hummus||1 tbsp|15|36|1.2|2.2|2.7
Ranch dressing|ranch|1 tbsp|15|64|0.2|0.9|6.7
Chicken breast, cooked|chicken breast,chicken,grilled chicken|100 g|100|165|31|0|3.6
Chicken thigh, cooked|chicken thigh,chicken thighs|100 g|100|179|24.8|0|8.2
Chicken nuggets|nuggets,chicken nugget|1 nugget|16|48|2.4|2.6|3.2
Ground beef, cooked|ground beef,beef mince,mince|100 g|100|250|26|0|15
Steak, cooked|steak,sirloin,beef|100 g|100|243|27|0|14
Pork chop, cooked|pork chop,pork|100 g|100|231|26|0|14
Ground turkey, cooked|ground turkey|100 g|100|203|27|0|10
Turkey slices|turkey,deli turkey|1 slice|28|31|6.1|1|0.2
Ham|deli ham|1 slice|28|46|4.7|1.1|2.4
Salmon, cooked|salmon|100 g|100|206|22|0|12
Tuna, canned|tuna,canned tuna|100 g|100|86|19.4|0|1
Shrimp, cooked|shrimp,prawns|100 g|100|99|24|0.2|0.3
Cod, cooked|cod,white fish|100 g|100|105|23|0|0.9
Tofu, firm|tofu|100 g|100|144|17|3|9
Tempeh||100 g|100|192|20|7.6|11
White rice, cooked|rice,white rice|1 cup|158|205|4.3|45|0.4
Brown rice, cooked|brown rice|1 cup|202|248|5.5|51.7|2
Quinoa, cooked|quinoa|1 cup|185|222|8|39|3.6
Pasta, cooked|pasta,spaghetti,noodles|1 cup|140|220|8|43|1.3
Ramen|instant ramen,instant noodles|1 pack|85|380|9|54|14
Mac and cheese|macaroni and cheese|1 cup|189|310|12.6|43.7|9.4
Potato, baked|potato,baked potato|1 medium|173|161|4.3|37|0.2
Sweet potato|yam|1 medium|114|103|2.3|24|0.2
French fries|fries,chips|1 medium|117|365|4|48|17
Mashed potatoes|mashed potato|1 cup|210|237|4|35|9
Black beans|beans|1 cup|172|227|15|41|0.9
Chickpeas|garbanzo beans|1 cup|164|269|14.5|45|4.2
Lentils, cooked|lentils,dal|1 cup|198|230|18|40|0.8
Edamame||1 cup|155|188|18|14|8
Whole milk|milk|1 cup|244|149|7.7|11.7|7.9
2% milk|two percent milk,semi skimmed milk|1 cup|244|122|8|12|4.8
Skim milk|fat free milk|1 cup|245|83|8.3|12|0.2
Oat milk||1 cup|244|110|1.6|13.1|5.7
Almond milk|unsweetened almond milk|1 cup|240|39|1|3.4|2.5
Greek yogurt, plain nonfat|greek yogurt,yogurt|1 cup|227|134|23|8|0.9
Cottage cheese||1 cup|210|206|23|7|9
Cheddar cheese|cheese,cheddar|1 slice|28|114|7|0.4|9.4
Mozzarella|mozzarella cheese|1 slice|28|85|6.3|0.6|6.3
Cream cheese||1 tbsp|14.5|51|0.9|0.8|5
Parmesan||1 tbsp|5|21|1.4|0.7|1.4
Whey protein|protein powder,protein shake,whey,protein|1 scoop|30|120|24|3|1.5
Protein bar||1 bar|60|210|20|22|8
Banana|bananas|1 medium|118|105|1.3|27|0.4
Apple|apples|1 medium|182|95|0.5|25|0.3
Orange|oranges|1 medium|131|62|1.2|15.4|0.2
Strawberries|strawberry|1 cup|152|49|1|11.7|0.5
Blueberries|blueberry|1 cup|148|84|1.1|21.5|0.5
Grapes|grape|1 cup|151|104|1.1|27|0.2
Mango||1 cup|165|99|1.4|25|0.6
Pineapple||1 cup|165|83|0.9|22|0.2
Watermelon||1 cup|152|46|0.9|11.5|0.2
Avocado|avocados|1 whole|150|240|3|12.8|22
Broccoli||1 cup|91|31|2.5|6|0.3
Spinach||1 cup|30|7|0.9|1.1|0.1
Carrot|carrots|1 medium|61|25|0.6|5.8|0.1
Tomato|tomatoes|1 medium|123|22|1.1|4.8|0.2
Cucumber||1 cup|104|16|0.7|3.8|0.1
Bell pepper|pepper|1 medium|119|31|1.2|7.2|0.4
Corn||1 cup|145|125|4.6|27|2
Green beans||1 cup|125|44|2.4|10|0.4
Side salad|salad|1 bowl|100|20|1.2|4|0.2
Caesar salad||1 bowl|200|360|9|14|30
Almonds|almond|1 handful|28|164|6|6|14
Peanuts||1 handful|28|161|7.3|4.6|14
Trail mix||1 handful|30|140|4|13.5|9
Popcorn||1 cup|8|31|1|6.2|0.4
Potato chips|crisps|1 bag|28|152|2|15|10
Tortilla chips|nachos|1 handful|28|138|2|19|6.6
Dark chocolate|chocolate|1 square|10|60|0.8|4.6|4.3
Chocolate chip cookie|cookie,cookies|1 cookie|30|148|1.5|20|7.4
Brownie|brownies|1 square|56|227|2.7|36|9
Donut|doughnut,donuts|1 donut|60|253|3.7|30|14
Ice cream||1/2 cup|66|137|2.3|15.6|7.3
Pizza, cheese|pizza,cheese pizza|1 slice|107|285|12|36|10.4
Pepperoni pizza||1 slice|111|313|13|36|13
Hamburger|burger|1 burger|110|327|18|35|13
Cheeseburger||1 burger|120|313|15|32|14
Hot dog||1 with bun|98|290|10|24|17
Burrito|chicken burrito|1 burrito|400|850|45|95|32
Taco|tacos,beef taco|1 taco|102|210|9.4|20.6|9.9
Chicken curry|curry|1 cup|240|257|15.6|15.7|15.6
Sushi roll|sushi,california roll|6 pieces|180|169|5.3|33.1|1.2
Chicken noodle soup|soup|1 cup|240|75|4|9.4|2.5
Peanut butter and jelly sandwich|pb&j,pbj,peanut butter and jelly|1 sandwich|100|350|12|46|15
Grilled cheese|grilled cheese sandwich|1 sandwich|120|390|15|30|23
Turkey sandwich|sandwich|1 sandwich|180|330|22|36|10
Black coffee|coffee,americano|1 cup|237|2|0.3|0|0
Latte||1 medium|480|206|13.5|20.9|7.7
Cappuccino||1 medium|480|130|8.2|13.2|4.8
Hot chocolate|cocoa,hot cocoa|1 cup|250|192|8.8|27|5.8
Tea||1 cup|237|2|0|0.7|0
Orange juice|oj,juice|1 cup|248|112|1.7|26|0.5
Cola|coke,soda,pepsi|1 can|355|140|0|39|0
Diet soda|diet coke,coke zero|1 can|355|0|0|0|0
Beer||1 can|355|153|1.6|13|0
Wine|red wine,white wine|1 glass|148|125|0.1|3.8|0
Lean ground beef (90%), cooked|lean ground beef,lean beef,90/10 beef|100 g|100|217|26.1|0|11.8
Lean ground beef (93%), cooked|93/7 beef,extra lean ground beef|100 g|100|193|26.2|0|8.9
Ribeye steak, cooked|ribeye,rib eye|100 g|100|249|27.3|0|14.7
Bison, cooked|bison,ground bison|100 g|100|179|25.4|0|8.6
Lamb, cooked|lamb|100 g|100|294|24.5|0|20.9
Tilapia, cooked|tilapia|100 g|100|128|26.1|0|2.6
Sardines, canned|sardines|1 can|92|191|22.7|0|10.5
Crab|crab meat|100 g|100|83|17.9|0|0.7
Fried shrimp||100 g|100|218|12.3|12.4|12.9
Beef jerky|jerky|1 oz|28.4|116|9.4|3.1|7.3
Turkey bacon||1 slice|8.1|30|2.4|0.3|2.1
Chicken wings|chicken wing,wings|1 wing|35|92|8.1|0|6.4
Chicken tenders|chicken strips,chicken fingers,chicken tender|1 tender|50|136|9.6|8.6|7
Omelet|omelette|2 eggs|110|204|12.7|1|16.5
French toast||1 slice|65|177|6.7|21|7.4
Hash browns|hash brown|1 cup|156|413|4.7|54.8|19.5
Fried rice||1 cup|198|345|7.6|64.3|6.3
Chicken fried rice||1 cup|198|343|14.4|54.7|7.2
Pad thai||1 cup|200|308|16.3|28.7|15
Lasagna|lasagne|1 piece|206|286|15.3|33.3|10.2
Couscous, cooked|couscous|1 cup|157|176|6|36.5|0.3
Garlic bread||1 slice|43|150|3.6|17.9|7.1
Rice crackers|mini rice cakes|1 cup|30|118|2.1|24.3|1.3
Pretzels|pretzel|1 small bag|28|108|2.8|22.5|0.8
Soft pretzel||1 medium|115|389|9.4|79.8|3.6
Saltine crackers|saltines,crackers|5 crackers|14.9|62|1.4|11|1.3
Cashews|cashew|1 handful|28.4|163|4.3|9.3|13.1
Pistachios|pistachio|1 handful|28.4|161|6|7.8|13
Chia seeds|chia|1 oz|28.4|138|4.7|11.9|8.7
Raisins|raisin|1 small box|43|129|1.4|34.1|0.1
Medjool dates|dates,date|1 date|24|66|0.4|18|0
Kiwi|kiwis|1 kiwi|69|42|0.8|10.1|0.4
Peach|peaches|1 medium|150|58|1.4|14.3|0.4
Pear|pears|1 medium|177|112|0.7|26.6|0.3
Raspberries|raspberry|1 cup|123|64|1.5|14.7|0.8
Blackberries|blackberry|1 cup|144|62|2|13.8|0.7
Cherries|cherry|1 cup|138|87|1.5|22.1|0.3
Asparagus, cooked|asparagus|1/2 cup|90|20|2.2|3.7|0.2
Cauliflower||1 cup|107|27|2.1|5.3|0.3
Mushrooms|mushroom|1 cup|70|15|2.2|2.3|0.2
Onion|onions|1 cup|160|64|1.8|14.9|0.2
Romaine lettuce|lettuce,romaine|1 cup|47|8|0.6|1.5|0.1
Kale||1 cup|21|7|0.6|0.9|0.3
Zucchini||1 cup|124|21|1.5|3.9|0.4
Green peas|peas|1 cup|160|134|8.6|25|0.4
Sour cream||1 tbsp|12|24|0.3|0.6|2.3
Salsa||1 tbsp|16|5|0.2|1.1|0
Guacamole|guac|1 tbsp|15|23|0.3|1.3|2.1
BBQ sauce|barbecue sauce|1 tbsp|18|35|0.2|8.3|0.1
Coconut oil||1 tbsp|13.6|121|0|0|13.5
Swiss cheese|swiss|1 slice|28.4|111|7.6|0.4|8.8
String cheese|cheese stick|1 stick|28.4|84|6.7|1.3|5.8
Chocolate milk||1 cup|250|190|7.5|30.3|4.8
Fruit smoothie|smoothie|1 small|540|356|12.5|64.7|5.9
Energy drink|monster,monster energy|1 can (16 oz)|496|233|2.3|55.9|0
"""
}
