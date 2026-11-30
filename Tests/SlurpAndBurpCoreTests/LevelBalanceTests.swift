import XCTest
@testable import SlurpAndBurpCore

final class LevelBalanceTests: XCTestCase {
    func testTenThemedLevelsLastTwoMinutes() {
        XCTAssertEqual(LevelCatalog.all.count, 10)
        XCTAssertEqual(
            LevelCatalog.all.map(\.id),
            [.picnic, .kitchen, .backyard, .city, .beach, .playground, .farm, .supermarket, .harbor, .downtown]
        )
        XCTAssertTrue(LevelCatalog.allUnlocked)
        var chain: [LevelID] = []
        var cursor: LevelID? = .picnic
        while let id = cursor {
            chain.append(id)
            cursor = id.next
        }
        XCTAssertEqual(chain, LevelID.allCases)
        var previousArena: Float = 0
        var previousScale: Float = 0
        var previousBoss: Float = 0
        for level in LevelCatalog.all {
            XCTAssertEqual(level.duration, 120)
            XCTAssertFalse(level.props.isEmpty)
            XCTAssertFalse(level.hints.isEmpty)
            XCTAssertGreaterThan(level.arenaRadius, previousArena, level.name)
            XCTAssertGreaterThan(level.radiusScale, previousScale, level.name)
            XCTAssertGreaterThan(level.largestRadius, previousBoss, level.name)
            previousArena = level.arenaRadius
            previousScale = level.radiusScale
            previousBoss = level.largestRadius
        }
    }

    func testGreedyClearUsesMostOfTheTwoMinuteClock() {
        for level in LevelCatalog.all {
            let seconds = ClearPace.greedySeconds(level)
            XCTAssertGreaterThanOrEqual(
                seconds,
                ClearPace.minimumSeconds,
                "\(level.name) greedy clear is \(seconds)s"
            )
            XCTAssertLessThanOrEqual(
                seconds,
                ClearPace.maximumSeconds,
                "\(level.name) greedy clear is \(seconds)s"
            )
        }
    }

    func testRequiredPropsExistInEachWorld() {
        assertKinds(.picnic, [
            .grape, .cookie, .sandwich, .cupcake, .basket, .plate, .napkin, .thermos, .cooler,
        ])
        assertKinds(.kitchen, [
            .spoon, .spatula, .mug, .toaster, .pot, .chair, .table, .fridge, .kettle,
        ])
        assertKinds(.backyard, [
            .ball, .frisbee, .gnome, .grill, .bike, .doghouse, .wateringCan, .planter,
        ])
        assertKinds(.city, [
            .cone, .hydrant, .trashCan, .bench, .car, .tree, .kiosk, .building,
        ])
        assertKinds(.beach, [
            .shell, .flipFlop, .beachBall, .pail, .umbrella, .surfboard, .sandcastle,
        ])
        assertKinds(.playground, [
            .block, .jumpRope, .tricycle, .slide, .seesaw, .swing, .playhouse,
        ])
        assertKinds(.farm, [
            .apple, .egg, .hayBale, .crate, .wheelbarrow, .tractor, .silo, .barn,
        ])
        assertKinds(.supermarket, [
            .can, .bottle, .cereal, .shoppingBasket, .cart, .pallet, .freezer, .gondola,
        ])
        assertKinds(.harbor, [
            .buoy, .crab, .barrel, .crate, .rowboat, .anchor, .container, .tugboat, .crane,
        ])
        assertKinds(.downtown, [
            .paper, .scooter, .mailbox, .cone, .taxi, .bus, .statue, .billboard, .tower,
        ])
    }

    func testLayoutsAreDeterministicAndInsideTheArena() {
        for id in LevelID.allCases {
            let first = LevelCatalog.level(id)
            let second = LevelCatalog.level(id)
            XCTAssertEqual(first.props, second.props)
            for prop in first.props {
                XCTAssertLessThanOrEqual(prop.position.length, first.arenaRadius * 0.91)
                XCTAssertGreaterThan(prop.position.length, 1.4)
                XCTAssertGreaterThan(prop.mass, 0)
                XCTAssertGreaterThan(prop.score, 0)
            }
            for left in first.props {
                for right in first.props where right.id > left.id {
                    let gap = left.position.distance(to: right.position)
                    XCTAssertGreaterThanOrEqual(
                        gap,
                        (left.radius + right.radius) * 0.9,
                        "\(id) \(left.kind.displayName) overlaps \(right.kind.displayName)"
                    )
                }
            }
        }
    }

    func testEveryLevelIsClearableInSmallToLargeOrder() {
        for id in LevelID.allCases {
            let level = LevelCatalog.level(id)
            let sorted = level.props.sorted { lhs, rhs in
                if lhs.radius == rhs.radius { return lhs.id < rhs.id }
                return lhs.radius < rhs.radius
            }
            var mass = GrowthCurve.startingMass
            for (index, prop) in sorted.enumerated() {
                let radius = GrowthCurve.radius(forMass: mass)
                XCTAssertTrue(
                    GrowthCurve.canEat(holeRadius: radius, objectRadius: prop.radius),
                    "\(id) cannot eat \(prop.kind.displayName) (#\(index)) at hole radius \(radius)"
                )
                mass += prop.mass
            }
        }
    }

    func testBossStaysLockedUntilTheMealIsUnderway() {
        for id in LevelID.allCases {
            let level = LevelCatalog.level(id)
            let sorted = level.props.sorted { $0.radius < $1.radius }
            let boss = try! XCTUnwrap(sorted.last)
            let start = GrowthCurve.radius(forMass: GrowthCurve.startingMass)
            XCTAssertFalse(
                GrowthCurve.canEat(holeRadius: start, objectRadius: boss.radius),
                "\(id) boss \(boss.kind.displayName) is edible immediately"
            )

            let others = sorted.dropLast()
            let otherMass = others.reduce(Float(0)) { $0 + $1.mass }
            var mass = GrowthCurve.startingMass
            var eaten: Float = 0
            var unlockedAt: Float?
            for prop in others {
                let radius = GrowthCurve.radius(forMass: mass)
                if GrowthCurve.canEat(holeRadius: radius, objectRadius: boss.radius) {
                    unlockedAt = eaten
                    break
                }
                mass += prop.mass
                eaten += prop.mass
            }
            if let unlockedAt {
                XCTAssertGreaterThan(
                    unlockedAt / otherMass,
                    0.4,
                    "\(id) boss unlocks after only \(unlockedAt) of \(otherMass) mass"
                )
            }
        }
    }

    func testClearingEveryLevelReachesALegendaryBurp() {
        for id in LevelID.allCases {
            let session = GameSession(level: LevelCatalog.level(id))
            var steps = 0
            while session.phase == .playing && steps < 20_000 {
                steps += 1
                let radius = session.holeRadius
                if let next = session.props
                    .filter({ !$0.consumed && $0.slurp <= 0 })
                    .sorted(by: { $0.radius < $1.radius })
                    .first(where: { GrowthCurve.canEat(holeRadius: radius, objectRadius: $0.radius) }) {
                    session.testingMoveHole(to: next.position)
                }
                session.tick(deltaTime: 1.0 / 30.0)
            }
            XCTAssertNotEqual(session.phase, .playing, "\(id) never cleared after \(steps) steps")
            XCTAssertEqual(session.percentEaten, 100, accuracy: 0.001)
            XCTAssertEqual(session.burp, .legendary)
            XCTAssertEqual(ScoreRules.stars(percent: session.percentEaten), 3)
            XCTAssertGreaterThan(session.finalScore, session.eatenPoints)

            var safety = 0
            while session.phase == .burping && safety < 500 {
                session.tick(deltaTime: 0.1)
                safety += 1
            }
            XCTAssertEqual(session.phase, .results)
        }
    }

    private func assertKinds(_ id: LevelID, _ kinds: [PropKind]) {
        let present = Set(LevelCatalog.level(id).props.map(\.kind))
        for kind in kinds {
            XCTAssertTrue(present.contains(kind), "\(id) is missing \(kind.rawValue)")
        }
    }
}
