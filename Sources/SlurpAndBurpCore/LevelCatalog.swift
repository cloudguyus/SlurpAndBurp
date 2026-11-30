import Foundation

public enum LevelID: String, Codable, CaseIterable, Sendable {
    case picnic
    case kitchen
    case backyard
    case city
    case beach
    case playground
    case farm
    case supermarket
    case harbor
    case downtown

    public var next: LevelID? {
        guard let index = Self.allCases.firstIndex(of: self) else { return nil }
        let nextIndex = Self.allCases.index(after: index)
        guard nextIndex < Self.allCases.endIndex else { return nil }
        return Self.allCases[nextIndex]
    }

    /// 1-based place in the play-through. Every level is open from the start.
    public var number: Int {
        (Self.allCases.firstIndex(of: self) ?? 0) + 1
    }
}

public struct LevelDefinition: Equatable, Sendable {
    public let id: LevelID
    public let name: String
    public let blurb: String
    public let duration: TimeInterval
    public let arenaRadius: Float
    /// Multiplies every prop footprint. Later levels are above 1, so the hole has to grow further to swallow the same kind of bite.
    public let radiusScale: Float
    public let props: [PropSpawn]
    public let hints: [String]

    public init(
        id: LevelID,
        name: String,
        blurb: String,
        duration: TimeInterval,
        arenaRadius: Float,
        radiusScale: Float = 1,
        props: [PropSpawn],
        hints: [String]
    ) {
        self.id = id
        self.name = name
        self.blurb = blurb
        self.duration = duration
        self.arenaRadius = arenaRadius
        self.radiusScale = radiusScale
        self.props = props
        self.hints = hints
    }

    public var totalMass: Float {
        props.reduce(0) { $0 + $1.mass }
    }

    public var largestRadius: Float {
        props.map(\.radius).max() ?? 0
    }

    public static let roundDuration: TimeInterval = 120
}

public enum LevelCatalog {
    /// Nothing is gated. The chain is only the order the Next button walks.
    public static let allUnlocked = true

    public static let all: [LevelDefinition] = LevelID.allCases.map { level($0) }

    public static func level(_ id: LevelID) -> LevelDefinition {
        switch id {
        case .picnic:
            return make(
                id: .picnic,
                name: "Picnic Blanket",
                blurb: "Grapes first. The basket is the boss.",
                arena: 31,
                scale: 1,
                stride: 4.4,
                seed: 0x51C0_A11,
                requests: [
                    (.grape, 36), (.napkin, 12), (.cookie, 16), (.plate, 10),
                    (.cupcake, 10), (.sandwich, 10), (.thermos, 5), (.cooler, 2), (.basket, 2),
                ],
                hints: [
                    "Drag to roll the hole.",
                    "Anything smaller than you tips in.",
                    "Keep eating. Bigger snacks start to fit.",
                ]
            )
        case .kitchen:
            return make(
                id: .kitchen,
                name: "Kitchen Rush",
                blurb: "Spoons, then chairs, then the fridge.",
                arena: 34,
                scale: 1.06,
                stride: 4.5,
                seed: 0xC11C_4E2,
                requests: [
                    (.spoon, 24), (.spatula, 12), (.mug, 14), (.kettle, 6),
                    (.toaster, 6), (.pot, 6), (.chair, 6), (.table, 3), (.fridge, 2),
                ],
                hints: ["Utensils tumble in. The fridge does not, yet."]
            )
        case .backyard:
            return make(
                id: .backyard,
                name: "Backyard Bash",
                blurb: "Toys and gnomes, then the doghouse.",
                arena: 35,
                scale: 1.20,
                stride: 4.2,
                spread: 0.70,
                seed: 0xBACC_0A5,
                requests: [
                    (.ball, 26), (.frisbee, 14), (.gnome, 12), (.wateringCan, 8),
                    (.planter, 6), (.grill, 5), (.bike, 4), (.doghouse, 2),
                ],
                hints: ["Chase the toys. The doghouse is a finale."]
            )
        case .city:
            return make(
                id: .city,
                name: "City Block",
                blurb: "Cones, cars, kiosks, then a building.",
                arena: 40,
                scale: 1.22,
                stride: 4.7,
                spread: 0.76,
                seed: 0xC175_B10C,
                requests: [
                    (.cone, 22), (.hydrant, 8), (.trashCan, 8), (.bench, 6),
                    (.car, 6), (.tree, 5), (.kiosk, 3), (.building, 2),
                ],
                hints: ["The block is big. Start with the cones."]
            )
        case .beach:
            return make(
                id: .beach,
                name: "Beach Day",
                blurb: "Shells and pails, then the sandcastle.",
                arena: 43,
                scale: 1.28,
                stride: 4.8,
                seed: 0xBEAC_40A7,
                requests: [
                    (.shell, 36), (.flipFlop, 18), (.beachBall, 14), (.pail, 9),
                    (.umbrella, 6), (.surfboard, 4), (.sandcastle, 2),
                ],
                hints: ["The tide line is wide. Shells are the starter."]
            )
        case .playground:
            return make(
                id: .playground,
                name: "Playground",
                blurb: "Blocks and trikes, then the playhouse.",
                arena: 46,
                scale: 1.34,
                stride: 4.9,
                seed: 0x71A7_60A1,
                requests: [
                    (.block, 30), (.jumpRope, 14), (.tricycle, 8), (.slide, 5),
                    (.seesaw, 4), (.swing, 4), (.playhouse, 2),
                ],
                hints: ["Start on the blocks. The playhouse waits."]
            )
        case .farm:
            return make(
                id: .farm,
                name: "Farmyard",
                blurb: "Apples and eggs, then the barn.",
                arena: 49,
                scale: 1.40,
                stride: 5.0,
                seed: 0xFA44_7EA1,
                requests: [
                    (.apple, 28), (.egg, 14), (.hayBale, 8), (.crate, 6),
                    (.wheelbarrow, 5), (.tractor, 4), (.silo, 2), (.barn, 2),
                ],
                hints: ["The yard is wide. The barn is the last bite."]
            )
        case .supermarket:
            return make(
                id: .supermarket,
                name: "Supermarket",
                blurb: "Cans and carts, then a whole aisle.",
                arena: 52,
                scale: 1.46,
                stride: 5.1,
                spread: 0.68,
                seed: 0x5AFE_5A1E,
                requests: [
                    (.can, 30), (.bottle, 14), (.cereal, 8), (.shoppingBasket, 7),
                    (.cart, 5), (.pallet, 4), (.freezer, 3), (.gondola, 2),
                ],
                hints: ["Stock is everywhere. The aisle end is the boss."]
            )
        case .harbor:
            return make(
                id: .harbor,
                name: "Harbor",
                blurb: "Buoys and boats, then the crane.",
                arena: 55,
                scale: 1.52,
                stride: 5.2,
                spread: 0.66,
                seed: 0x4A4B_0C45,
                requests: [
                    (.buoy, 24), (.crab, 12), (.barrel, 8), (.crate, 6),
                    (.rowboat, 4), (.anchor, 3), (.container, 2), (.tugboat, 2), (.crane, 2),
                ],
                hints: ["The docks stretch. Cranes do not tip in early."]
            )
        case .downtown:
            return make(
                id: .downtown,
                name: "Downtown",
                blurb: "Flyers and taxis, then the tower.",
                arena: 58,
                scale: 1.58,
                stride: 5.3,
                spread: 0.64,
                seed: 0xD047_70A2,
                requests: [
                    (.paper, 26), (.scooter, 10), (.mailbox, 8), (.cone, 6),
                    (.taxi, 5), (.bus, 3), (.statue, 2), (.billboard, 2), (.tower, 2),
                ],
                hints: ["The skyline is the long walk. Towers are last."]
            )
        }
    }

    private static func make(
        id: LevelID,
        name: String,
        blurb: String,
        arena: Float,
        scale: Float,
        stride: Float,
        spread: Float = 0.82,
        seed: UInt64,
        requests: [(PropKind, Int)],
        hints: [String]
    ) -> LevelDefinition {
        var kinds: [PropKind] = []
        for (kind, count) in requests {
            for _ in 0..<count {
                kinds.append(kind)
            }
        }
        let radii = kinds.map { $0.radius * scale }
        let order = radii.enumerated().sorted { lhs, rhs in
            if lhs.element == rhs.element {
                return lhs.offset < rhs.offset
            }
            return lhs.element < rhs.element
        }
        let masses = balancedMasses(radii: order.map(\.element))
        var massByOrdinal: [Int: Float] = [:]
        for (index, item) in order.enumerated() {
            massByOrdinal[item.offset] = masses[index]
        }

        var rng = SplitMix64(seed: seed)
        var placed: [PropSpawn] = []
        for (ordinal, kind) in kinds.enumerated() {
            let radius = kind.radius * scale
            let t = Float(ordinal) / Float(max(kinds.count - 1, 1))
            let preferred = 2.8 + t * (arena * spread - 2.8)
            var position = Vec2.zero
            var yaw = rng.nextFloat() * 2 * Float.pi
            var found = false
            for _ in 0..<280 {
                let angle = rng.nextFloat() * 2 * Float.pi
                let ring = preferred * (0.62 + 0.55 * rng.nextFloat())
                let candidate = Vec2(x: cosf(angle) * ring, y: sinf(angle) * ring)
                if fits(candidate, radius: radius, arena: arena, stride: stride, placed: placed) {
                    position = candidate
                    yaw = rng.nextFloat() * 2 * Float.pi
                    found = true
                    break
                }
            }
            if !found {
                var ring: Float = 2.2
                var spins = 0
                while ring <= arena * 0.9 && spins < 1400 {
                    let angle = Float(spins) * 2.3999632 + Float(ordinal) * 0.13
                    let candidate = Vec2(x: cosf(angle) * ring, y: sinf(angle) * ring)
                    if fits(candidate, radius: radius, arena: arena, stride: 0, placed: placed) {
                        position = candidate
                        found = true
                        break
                    }
                    ring += 0.28
                    spins += 1
                }
            }
            if !found {
                preconditionFailure("No open spot for \(kind.displayName) on \(name)")
            }
            let mass = massByOrdinal[ordinal] ?? 0.2
            placed.append(
                PropSpawn(
                    id: ordinal + 1,
                    kind: kind,
                    position: position,
                    yaw: yaw,
                    radius: radius,
                    height: kind.height,
                    mass: mass,
                    score: ScoreRules.points(forRadius: radius)
                )
            )
        }

        return LevelDefinition(
            id: id,
            name: name,
            blurb: blurb,
            duration: LevelDefinition.roundDuration,
            arenaRadius: arena,
            radiusScale: scale,
            props: placed,
            hints: hints
        )
    }

    private static func fits(
        _ candidate: Vec2,
        radius: Float,
        arena: Float,
        stride: Float,
        placed: [PropSpawn]
    ) -> Bool {
        let reach = candidate.length
        if reach < 1.7 || reach > arena * 0.9 { return false }
        return placed.allSatisfy { other in
            let gap = max(stride, (radius + other.radius) * 1.05)
            return candidate.distance(to: other.position) >= gap
        }
    }

    /// Masses that keep every prop reachable in small-to-large order, without
    /// letting the first bite unlock the boss. Deficits are shared by the
    /// previous size class, weighted toward the larger of those bites.
    static func balancedMasses(radii: [Float]) -> [Float] {
        var masses = radii.map { radius -> Float in
            max(0.07, radius * radius * 0.62)
        }
        guard !radii.isEmpty else { return masses }

        func massBefore(_ index: Int) -> Float {
            var total = GrowthCurve.startingMass
            if index > 0 {
                for cursor in 0..<index {
                    total += masses[cursor]
                }
            }
            return total
        }

        for index in radii.indices {
            let needed = GrowthCurve.minimumMass(toEat: radii[index])
            let have = massBefore(index)
            guard have + 0.02 < needed else { continue }
            precondition(index > 0, "The smallest bite has to fit in the starting hole.")
            let deficit = needed - have + 0.06
            let window = max(1, index / 3)
            let start = index - window
            var weight = Float(0)
            for cursor in start..<index {
                weight += radii[cursor] * radii[cursor]
            }
            if weight <= 0.0001 {
                masses[index - 1] += deficit
            } else {
                for cursor in start..<index {
                    let share = (radii[cursor] * radii[cursor]) / weight
                    masses[cursor] += deficit * share
                }
            }
        }
        return masses
    }
}

struct SplitMix64: RandomNumberGenerator {
    var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func nextFloat() -> Float {
        Float(next() & 0xFFFFFF) / Float(0x1000000)
    }
}

private func sinf(_ value: Float) -> Float { Float(sin(Double(value))) }
private func cosf(_ value: Float) -> Float { Float(cos(Double(value))) }
