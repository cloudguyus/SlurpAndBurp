import XCTest
@testable import SlurpAndBurpCore

final class SwallowAndContrastTests: XCTestCase {
    func testOffCenterPropInsideTheVoidIsSwallowed() {
        let holeRadius = GrowthCurve.radius(forMass: GrowthCurve.startingMass)
        let offset = holeRadius * 0.85
        XCTAssertGreaterThan(offset, holeRadius * 0.62, "This spot used to sit outside the old mouth.")
        XCTAssertLessThanOrEqual(offset, holeRadius * GrowthCurve.mouthFraction)
        let session = GameSession(level: level(with: grape(at: Vec2(x: offset, y: 0)), duration: 30))
        session.tick(deltaTime: 0.05)
        XCTAssertGreaterThan(session.props[0].slurp, 0)
    }

    func testPropOutsideTheVoidIsNotSwallowed() {
        let holeRadius = GrowthCurve.radius(forMass: GrowthCurve.startingMass)
        let offset = holeRadius * GrowthCurve.mouthFraction * 1.2
        let session = GameSession(level: level(with: grape(at: Vec2(x: offset, y: 0)), duration: 30))
        for _ in 0..<8 {
            session.tick(deltaTime: 0.05)
        }
        XCTAssertEqual(session.props[0].slurp, 0)
        XCTAssertEqual(session.eatenCount, 0)
    }

    func testStrainFollowsTheMouthFraction() {
        let holeRadius = GrowthCurve.radius(forMass: GrowthCurve.startingMass)
        let inside = holeRadius * GrowthCurve.mouthFraction * 0.9
        let outside = holeRadius * GrowthCurve.mouthFraction * 1.15
        let covered = GameSession(level: level(with: building(at: Vec2(x: inside, y: 0)), duration: 30, arena: 30))
        let missed = GameSession(level: level(with: building(at: Vec2(x: outside, y: 0)), duration: 30, arena: 30))
        XCTAssertEqual(covered.currentMood(), .straining)
        XCTAssertEqual(missed.currentMood(), .idle)
    }

    func testLargestPropOnEveryLevelCanBeSwallowedOffCenter() {
        for id in LevelID.allCases {
            let definition = LevelCatalog.level(id)
            let biggest = definition.props.map(\.radius).max() ?? 0
            let session = GameSession(level: definition)
            var steps = 0
            while session.phase == .playing && steps < 20_000 {
                let waiting = session.props.contains { !$0.consumed && $0.radius < biggest && $0.slurp <= 0 }
                let slurping = session.props.contains { !$0.consumed && $0.radius < biggest && $0.slurp > 0 }
                if !waiting && !slurping { break }
                steps += 1
                if let next = session.props
                    .filter({ !$0.consumed && $0.slurp <= 0 && $0.radius < biggest })
                    .sorted(by: { $0.radius < $1.radius })
                    .first(where: { GrowthCurve.canEat(holeRadius: session.holeRadius, objectRadius: $0.radius) }) {
                    session.testingMoveHole(to: next.position)
                }
                session.tick(deltaTime: 1.0 / 30.0)
            }
            let bosses = session.props.filter { !$0.consumed && $0.radius == biggest }
            XCTAssertFalse(bosses.isEmpty, "\(id) lost its largest prop before the finale")
            for boss in bosses {
                let holeRadius = session.holeRadius
                XCTAssertTrue(
                    GrowthCurve.canEat(holeRadius: holeRadius, objectRadius: boss.radius),
                    "\(id) \(boss.kind.displayName) is still too big at hole radius \(holeRadius)"
                )
                let offset = holeRadius * 0.75
                let away = boss.position.length > 0.05 ? boss.position * (1 / boss.position.length) : Vec2(x: 1, y: 0)
                var hole = boss.position - away * offset
                let limit = max(Float(0.8), definition.arenaRadius - holeRadius * 0.2)
                if hole.length > limit {
                    hole = hole * (limit / hole.length)
                }
                let gap = hole.distance(to: boss.position)
                XCTAssertLessThanOrEqual(
                    gap,
                    holeRadius * GrowthCurve.mouthFraction + 0.02,
                    "\(id) \(boss.kind.displayName) cannot be covered once the hole is big enough"
                )
                session.steer = .zero
                session.testingMoveHole(to: hole)
                var started = false
                for _ in 0..<24 {
                    session.tick(deltaTime: 1.0 / 30.0)
                    if let live = session.props.first(where: { $0.id == boss.id }), live.slurp > 0 || live.consumed {
                        started = true
                        break
                    }
                }
                XCTAssertTrue(started, "\(id) \(boss.kind.displayName) did not tip in off-center")
                var safety = 0
                while session.phase == .playing && safety < 40 {
                    if session.props.first(where: { $0.id == boss.id })?.consumed == true { break }
                    session.testingMoveHole(to: hole)
                    session.tick(deltaTime: 1.0 / 30.0)
                    safety += 1
                }
            }
        }
    }

    func testContactShadowsStayAboveTheFloorAndUnderTheProps() {
        XCTAssertEqual(ContactShadow.opacity, 0.3, accuracy: 0.001)
        XCTAssertEqual(ContactShadow.epsilon, 0.002, accuracy: 0.0001)
        XCTAssertLessThan(ContactShadow.thickness, 0.005)
        XCTAssertLessThan(StageLayout.lipTop, StageLayout.floorTop - StageLayout.floorHeight)
        XCTAssertLessThan(StageLayout.floorTop, StageLayout.patternTop - StageLayout.patternHeight)
        XCTAssertLessThan(StageLayout.patternTop, StageLayout.upperPatternTop - StageLayout.patternHeight)
        let floorBottom = StageLayout.floorCenterY - StageLayout.floorHeight / 2
        let patternBottom = StageLayout.patternCenterY - StageLayout.patternHeight / 2
        let upperBottom = StageLayout.upperPatternCenterY - StageLayout.patternHeight / 2
        XCTAssertGreaterThanOrEqual(floorBottom - StageLayout.lipTop, StageLayout.floorGap - 0.0001)
        XCTAssertGreaterThanOrEqual(patternBottom - StageLayout.floorTop, StageLayout.patternGap - 0.0001)
        XCTAssertGreaterThanOrEqual(upperBottom - StageLayout.patternTop, StageLayout.patternGap - 0.0001)
        for level in LevelCatalog.all {
            let top = level.id.surfaceTop
            XCTAssertTrue(
                top == StageLayout.patternTop || top == StageLayout.upperPatternTop,
                "\(level.name) stands on an unknown floor layer"
            )
            let shadowTop = ContactShadow.top(surfaceTop: level.id.surfaceTop)
            for prop in level.props {
                let bottom = ContactShadow.propBottom(
                    localBottom: prop.kind.localBottom,
                    radius: prop.radius,
                    surfaceTop: level.id.surfaceTop
                )
                XCTAssertGreaterThan(
                    bottom,
                    shadowTop,
                    "\(level.name) \(prop.kind.displayName) rests at \(bottom), shadow top is \(shadowTop)"
                )
            }
        }
    }

    func testEveryPropColorStandsOffItsFloor() {
        for level in LevelCatalog.all {
            let floors = level.id.floors.all
            for kind in Set(level.props.map(\.kind)) {
                for swatch in kind.swatches {
                    let nearest = floors.map { swatch.distance(to: $0) }.min() ?? 0
                    XCTAssertGreaterThanOrEqual(
                        nearest,
                        Swatch.minimumFloorDistance,
                        "\(level.name) \(kind.displayName) \(String(format: "%06X", swatch.hex)) is \(nearest) from the floor"
                    )
                }
            }
        }
    }

    private func grape(at position: Vec2) -> PropSpawn {
        PropSpawn(
            id: 1, kind: .grape, position: position, yaw: 0,
            radius: PropKind.grape.radius, height: PropKind.grape.height, mass: 0.4, score: 12
        )
    }

    private func building(at position: Vec2) -> PropSpawn {
        PropSpawn(
            id: 1, kind: .building, position: position, yaw: 0,
            radius: PropKind.building.radius, height: PropKind.building.height, mass: 4, score: 400
        )
    }

    private func level(with prop: PropSpawn, duration: TimeInterval, arena: Float = 12) -> LevelDefinition {
        LevelDefinition(
            id: .picnic, name: "Test", blurb: "Test", duration: duration,
            arenaRadius: arena, props: [prop], hints: ["Test"]
        )
    }
}
