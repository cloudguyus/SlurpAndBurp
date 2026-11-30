import Foundation

/// How long a straight-line greedy clear takes. The hole always walks to the nearest
/// bite it can swallow, waits out the slurp, then grows. It is a lower bound on a
/// careful player: real steering is less direct, so a level in this band uses most
/// of the two-minute clock.
public enum ClearPace {
    /// Matches the slurp duration in `GameSession` (progress fills over 0.36s).
    public static let slurpSeconds: Float = 0.36
    public static let minimumSeconds: TimeInterval = 96
    public static let maximumSeconds: TimeInterval = 112

    public static func greedySeconds(_ level: LevelDefinition) -> TimeInterval {
        var hole = Vec2.zero
        var mass = GrowthCurve.startingMass
        var remaining = level.props
        var time: Float = 0
        while !remaining.isEmpty {
            let radius = GrowthCurve.radius(forMass: mass)
            let speed = max(GrowthCurve.moveSpeed(radius: radius), 0.1)
            let mouth = radius * GrowthCurve.mouthFraction
            let edible = remaining.filter {
                GrowthCurve.canEat(holeRadius: radius, objectRadius: $0.radius)
            }
            guard let target = edible.min(by: {
                hole.distance(to: $0.position) < hole.distance(to: $1.position)
            }) else {
                return .infinity
            }
            let travel = max(0, hole.distance(to: target.position) - mouth)
            time += travel / speed + slurpSeconds
            hole = target.position
            mass += target.mass
            remaining.removeAll { $0.id == target.id }
        }
        return TimeInterval(time)
    }
}
