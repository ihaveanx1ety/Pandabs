// Project author: Sid Reddy

/// US menu items. Chipotle, Domino's and In-N-Out are from the chains' own nutrition sheets;
/// Subway, KFC and the Whoppers are USDA lab data from 2019 or earlier;
/// the rest are from sites that republish chain data, so recipes may have changed since.
extension Library {
    // name | other names | serving | grams | kcal | protein | carbs | fat
    static let fastFood = """
Big Mac, McDonald's|big mac|1 burger||540|25|46|28
Quarter Pounder with Cheese, McDonald's|quarter pounder,qpc|1 sandwich||540|31|42|28
McDouble, McDonald's|mcdouble,mc double|1 burger||390|22|33|18
Cheeseburger, McDonald's|mcdonalds cheeseburger|1 burger||300|15|32|13
Hamburger, McDonald's|mcdonalds hamburger|1 burger||250|12|31|9
McCrispy, McDonald's|mccrispy,crispy chicken sandwich|1 sandwich||470|26|45|20
Medium Fries, McDonald's|mcdonalds fries,french fries|1 medium|117|340|4|44|16
Chicken McNuggets (10 pc), McDonald's|mcnuggets,10 piece nuggets|10 pieces||440|24|26|27
Egg McMuffin, McDonald's|egg mcmuffin|1 sandwich||310|17|30|13
Sausage McMuffin with Egg, McDonald's|sausage mcmuffin|1 sandwich||480|20|30|31
Chicken Sandwich, Chick-fil-A|chickfila sandwich,chick fil a sandwich|1 sandwich||440|29|41|17
Nuggets (8 ct), Chick-fil-A|chickfila nuggets,8 count nuggets|8 pieces||250|27|11|11
Grilled Nuggets (8 ct), Chick-fil-A|grilled nuggets,8 count grilled|8 pieces||130|25|1|3
Grilled Nuggets (12 ct), Chick-fil-A|12 count grilled nuggets|12 pieces||200|38|2|4.5
Chick-fil-A Sauce, Chick-fil-A|chickfila sauce|1 packet||140|0|7|13
Chicken, Chipotle|chipotle chicken|4 oz|113|180|32|0|7
Steak, Chipotle|chipotle steak|4 oz|113|150|21|1|6
Barbacoa, Chipotle|chipotle barbacoa|4 oz|113|170|24|2|7
Carnitas, Chipotle|chipotle carnitas|4 oz|113|210|23|0|12
Sofritas, Chipotle|chipotle sofritas|4 oz|113|150|8|9|10
Cilantro-Lime White Rice, Chipotle|chipotle white rice|4 oz|113|210|4|40|4
Cilantro-Lime Brown Rice, Chipotle|chipotle brown rice|4 oz|113|210|4|36|6
Black Beans, Chipotle|chipotle black beans|4 oz|113|130|8|22|1.5
Pinto Beans, Chipotle|chipotle pinto beans|4 oz|113|130|8|21|1.5
Fajita Vegetables, Chipotle|fajita veggies|2 oz|57|20|1|5|0
Fresh Tomato Salsa, Chipotle|pico,mild salsa|4 oz|113|25|0|4|0
Roasted Chili-Corn Salsa, Chipotle|corn salsa|4 oz|113|80|3|16|1.5
Tomatillo-Green Chili Salsa, Chipotle|green salsa|2 fl oz||15|0|4|0
Tomatillo-Red Chili Salsa, Chipotle|red salsa,hot salsa|2 fl oz||30|0|4|0
Cheese, Chipotle|chipotle cheese|1 oz|28|110|6|1|8
Sour Cream, Chipotle|chipotle sour cream|2 oz|57|110|2|2|9
Guacamole, Chipotle|chipotle guac,guac|4 oz|113|230|2|8|22
Queso Blanco, Chipotle|chipotle queso|2 oz|57|120|5|4|9
Romaine Lettuce, Chipotle|chipotle lettuce|1 oz|28|5|0|1|0
Flour Tortilla (burrito), Chipotle|burrito tortilla|1 tortilla||320|8|50|9
Crispy Corn Tortilla, Chipotle|taco shell|1 tortilla||70|1|10|3
Chips, Chipotle|chipotle chips|1 regular bag|113|540|7|73|25
Chipotle-Honey Vinaigrette, Chipotle|vinaigrette|2 fl oz||220|1|18|16
Chicken Burrito Bowl (white rice, black beans, salsa, cheese, lettuce), Chipotle|chipotle bowl,chicken bowl|1 bowl||660|50|68|20.5
Steak Burrito Bowl (white rice, black beans, salsa, cheese, lettuce), Chipotle|steak bowl|1 bowl||630|39|69|19.5
Chicken Burrito (white rice, black beans, salsa, cheese, sour cream), Chipotle|chipotle burrito,chicken burrito|1 burrito||1085|60|119|38.5
Crunchy Taco, Taco Bell|taco bell taco,crunchy taco|1 taco||170|7|13|9
Crunchwrap Supreme, Taco Bell|crunchwrap|1 crunchwrap||530|16|71|21
Bean Burrito, Taco Bell|taco bell burrito|1 burrito||360|13|54|10
Quesadilla (chicken or steak), Taco Bell|taco bell quesadilla|1 quesadilla||500|26|44|24
Nachos BellGrande, Taco Bell|nachos bellgrande|1 order||730|17|81|38
Doritos Cheesy Gordita Crunch, Taco Bell|cheesy gordita crunch|1 item||480|20|43|26
Jr. Bacon Cheeseburger, Wendy's|jbc,junior bacon cheeseburger|1 burger||370|18|26|23
Small Chili, Wendy's|wendys chili|1 small||290|17|31|12
Chicken Nuggets (4 pc), Burger King|bk nuggets|4 pieces||190|9|11|12
Bacon, Sausage & Egg Wrap, Starbucks|sausage egg wrap|1 wrap||640|28|58|33
Egg White & Red Pepper Egg Bites, Starbucks|egg white bites|1 order||170|12|11|8
Kale & Mushroom Egg Bites, Starbucks|egg bites|1 order||230|15|11|14
Double Chocolate Brownie, Starbucks|starbucks brownie|1 brownie||480|6|55|28
Ham & Swiss Croissant, Starbucks|ham croissant|1 croissant||320|14|28|17
Tomato & Mozzarella on Focaccia, Starbucks|tomato mozzarella sandwich|1 sandwich||360|15|47|12
Eggs & Gouda Protein Box, Starbucks|protein box|1 box||530|26|30|28
White Hot Chocolate (grande), Starbucks|white hot chocolate|1 grande||440|15|55|19
Caffe Misto (grande), Starbucks|misto|1 grande||110|7|10|4
Iced Caffe Latte, Starbucks|iced latte|1 drink||130|8|13|4.5
Classic Chicken Sandwich, Popeyes|popeyes sandwich|1 sandwich||700|28|50|42
Chicken Breast, Popeyes|popeyes breast|1 piece||380|35|16|20
Chicken Leg, Popeyes|popeyes leg,drumstick|1 piece||160|14|5|9
Classic Tenders (5 pc), Popeyes|popeyes tenders|5 pieces||770|63|58|33
Hamburger, In-N-Out|in n out hamburger|1 burger|209|360|16|38|16
Cheeseburger, In-N-Out|in n out cheeseburger|1 burger|229|430|20|40|21
Double-Double, In-N-Out|double double|1 burger|287|610|34|42|34
Double-Double Protein Style, In-N-Out|protein style double double|1 burger|289|460|30|12|32
Cheeseburger Protein Style, In-N-Out|protein style cheeseburger|1 burger|231|280|16|11|19
French Fries, In-N-Out|in n out fries|1 order|125|360|6|49|15
Chocolate Shake, In-N-Out|in n out shake|15 oz||610|16|74|30
Cheese Pizza slice (medium hand tossed), Domino's|dominos cheese pizza|1 slice|85|200|8|24|7.5
Pepperoni Pizza slice (medium hand tossed), Domino's|dominos pepperoni|1 slice|83|210|8|24|8.5
Cheese Pizza slice (large hand tossed), Domino's|large dominos cheese|1 slice|121|285|11|34|10.5
Pepperoni Pizza slice (large hand tossed), Domino's|large dominos pepperoni|1 slice|118|295|11|33|12
MeatZZa slice (large), Domino's|meatzza|1 slice|133|370|15|34|18
ExtravaganZZa slice (large), Domino's|extravaganzza|1 slice|153|380|16|36|19
Boneless Chicken (3 pc), Domino's|dominos boneless wings|3 pieces|75|170|9|18|7
Plain Wings (4 pc), Domino's|dominos wings|4 pieces|91|250|14|8|20
Parmesan Bread Bites (4 pc), Domino's|bread bites|4 pieces|63|210|5|27|9
Stuffed Cheesy Bread, Domino's|cheesy bread|1 piece|49|150|6|16|7
Philly Cheese Steak Sandwich (half), Domino's|dominos sandwich|1/2 sandwich|164|380|20|38|15
Chocolate Lava Crunch Cake, Domino's|lava cake|1 cake|85|350|4|47|17
Whopper, Burger King|whopper,bk whopper|1 burger|291|678|31.3|54|37.4
Whopper with Cheese, Burger King|whopper with cheese|1 burger|316|790|35.4|52.8|48.4
Double Whopper, Burger King|double whopper|1 burger|374|942|52.1|51.4|58.6
Double Whopper with Cheese, Burger King|double whopper with cheese|1 burger|399|1061|57.7|53.9|68.1
Crispy Chicken Strips, KFC|kfc tenders,kfc strips|1 strip|47|129|9.5|6.4|7.2
Popcorn Chicken, KFC|kfc popcorn chicken,popcorn chicken|10 pieces|56|197|9.9|11.9|12.2
Biscuit, KFC|kfc biscuit,biscuit|1 biscuit|49|175|3.7|21.3|8.4
Coleslaw, KFC|kfc coleslaw,coleslaw|1 package|112|161|1|17.5|9.7
Subway Club (6 inch), Subway|subway club|6 inch sub|207|302|22.1|42.1|5
Steak & Cheese (6 inch), Subway|subway steak and cheese|6 inch sub|201|368|24.7|43.2|10.7
B.L.T. (6 inch), Subway|subway blt|6 inch sub|148|303|14.9|39.5|9.5
Oven Roasted Chicken (6 inch), Subway|subway chicken|6 inch sub|198|311|21.5|42.3|6.2
Cold Cut (6 inch), Subway|subway cold cut|6 inch sub|196|419|20.6|40|19.7
Tuna (6 inch), Subway|subway tuna|6 inch sub|237|524|29.2|37.8|28.5
Sweet Onion Chicken Teriyaki (6 inch), Subway|subway teriyaki|6 inch sub|228|353|24.9|51.4|5.4
Meatball Marinara (6 inch), Subway|subway meatball|6 inch sub|209|458|20.4|54.4|17.7
Turkey Breast (6 inch), Subway|subway turkey|6 inch sub|184|270|16.8|41.3|4.3
Black Forest Ham (6 inch), Subway|subway ham|6 inch sub|184|278|16.8|42.2|4.7
Roast Beef (6 inch), Subway|subway roast beef|6 inch sub|190|294|23.1|38.6|5.2
"""
}
