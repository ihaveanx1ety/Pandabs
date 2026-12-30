// Project author: Sid Reddy

import Foundation

/// Packaged foods whose barcodes work without a connection. Values come from their labels.
extension Library {
    // barcode | name | other names | serving | grams or ml | kcal | protein | carbs | fat
    private static let products = """
888849003853|Quest Chocolate Chip Cookie Dough Protein Bars|quest bar,quest|1 bar (60 g)|60|190|21|22|9
811620022002|Fairlife Core Power Chocolate 26g|core power,fairlife|1 bottle (414 mL)|414|170|26|8|4.5
811620020633|Fairlife Core Power Elite Chocolate 42g|core power elite,core power elite chocolate|1 bottle (414 mL)|414|230|42|9|3.5
811620020657|Fairlife Core Power Elite Vanilla 42g|core power elite vanilla|1 bottle (414 mL)|414|230|42|8|3.5
051500255162|Jif Creamy Peanut Butter|jif|2 tbsp (33 g)|33|190|7|8|16
052000328684|Gatorade Lemon Lime Thirst Quencher|gatorade|1 bottle (591 mL)|591|140|0|36|0
028400720298|Doritos Nacho Cheese Tortilla Chips|doritos|about 11 chips (28 g)|28|150|2|17|8
030000562314|Quaker Old Fashioned Oats|quaker oats|1/2 cup dry (40 g)|40|150|5|27|3
012000018800|Pepsi Zero Sugar (20 oz)|pepsi zero bottle|1 bottle (591 mL)|591|0|0|0|0
012000023323|Pepsi Zero Sugar (12 oz)|pepsi zero|1 can (355 mL)|355|0|0|0|0
894700010137|Chobani Plain Nonfat Greek Yogurt|chobani|3/4 cup (170 g)|170|90|16|6|0
894700010434|Chobani Plain Whole Milk Greek Yogurt|chobani whole milk|3/4 cup (170 g)|170|170|15|7|9
"""
    static let productRows = products.split(separator: "\n").map { $0.split(separator: "|", maxSplits: 1)[1] }.joined(separator: "\n")

    /// Scanners report the same US barcode as 12 digits or as 13 with a leading zero.
    static func product(barcode: String) -> Food? {
        func bare(_ s: some StringProtocol) -> Substring { Substring(s).drop { $0 == "0" } }
        let wanted = bare(barcode)
        guard barcode.count <= 14, !wanted.isEmpty, let row = products.split(separator: "\n").first(where: { bare($0.prefix { $0 != "|" }) == wanted }) else { return nil }
        let name = row.split(separator: "|", omittingEmptySubsequences: false)[1]
        var food = foods.first { $0.name == name }
        food?.id = barcode
        return food
    }
}
