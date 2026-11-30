import Foundation

public enum ScoreRules {
    /// Stars from the percent of the level's mass that fell in.
    public static func stars(percent: Double) -> Int {
        switch percent {
        case 75...: return 3
        case 45..<75: return 2
        case 20..<45: return 1
        default: return 0
        }
    }

    /// A clean plate is every prop, counted. Percent and stars can hit the top without that.
    public static func isFullClear(eaten: Int, total: Int) -> Bool {
        total > 0 && eaten == total
    }

    /// Results-card line under the stars. "Clean plate!" is only a full clear.
    public static func caption(stars: Int, eaten: Int, total: Int) -> String {
        if isFullClear(eaten: eaten, total: total) {
            return "Clean plate!"
        }
        switch stars {
        case 3: return "So close!"
        case 2: return "A solid meal"
        case 1: return "Still hungry"
        default: return "Mostly crumbs"
        }
    }

    /// Burp subtitle. The whole-map line is only spoken when every prop was eaten.
    public static func burpDetail(tier: BurpTier, eaten: Int, total: Int) -> String {
        if tier == .legendary, isFullClear(eaten: eaten, total: total) {
            return "The whole map was delicious."
        }
        return tier.detail
    }

    public static func burpTier(percent: Double) -> BurpTier {
        switch percent {
        case 85...: return .legendary
        case 55..<85: return .rumbling
        case 30..<55: return .hearty
        case 10..<30: return .polite
        default: return .hic
        }
    }

    public static func percent(eatenMass: Float, totalMass: Float, cleared: Bool) -> Double {
        if cleared { return 100 }
        guard totalMass > 0 else { return 0 }
        return min(100, Double(eatenMass / totalMass) * 100)
    }

    /// Points shown on the results card. Time left only pays out when the round ends,
    /// and clearing the map adds a flat bonus on top of what each bite was worth.
    public static func totalScore(eatenPoints: Int, percent: Double, timeRemaining: TimeInterval) -> Int {
        let timeBonus = Int(max(0, timeRemaining).rounded(.down)) * 3
        let clearBonus = percent >= 99.5 ? 750 : 0
        return eatenPoints + timeBonus + clearBonus
    }

    public static func points(forRadius radius: Float) -> Int {
        max(8, Int((radius * radius * 80).rounded()))
    }
}
