import Foundation
import RealityKit
import SlurpAndBurpCore

@MainActor
enum Scenery {
    static func build(level: LevelDefinition) -> Entity {
        let root = Entity()
        let theme = LevelTheme.palette(level.id)
        let ground = ModelEntity(
            mesh: .generateCylinder(height: 2, radius: level.arenaRadius + 24),
            materials: [Paint.unlit(theme.ground)]
        )
        ground.position = [0, -1, 0]
        root.addChild(ground)

        // The trim ring ends below the inner floor, so the two discs never share a plane.
        let lip = ModelEntity(
            mesh: .generateCylinder(height: StageLayout.lipHeight, radius: level.arenaRadius + 0.55),
            materials: [Paint.unlit(theme.trim)]
        )
        lip.position = [0, StageLayout.lipCenterY, 0]
        root.addChild(lip)

        let inner = ModelEntity(
            mesh: .generateCylinder(height: StageLayout.floorHeight, radius: level.arenaRadius),
            materials: [Paint.unlit(theme.ground)]
        )
        inner.position = [0, StageLayout.floorCenterY, 0]
        root.addChild(inner)

        let pattern = level.id.floors.pattern.map(\.hex)
        switch level.id {
        case .picnic:
            addBlanket(to: root, arena: level.arenaRadius, light: pattern[0], dark: pattern[1])
        case .kitchen:
            addRug(to: root, rug: pattern[0], inset: pattern[1])
        case .backyard:
            addPatio(to: root, color: pattern[0])
        case .city:
            addRoads(to: root, arena: level.arenaRadius, color: pattern[0])
        case .beach:
            addTowel(to: root, color: pattern[0], stripe: pattern[1])
        case .playground:
            addPad(to: root, color: pattern[0])
        case .farm:
            addPath(to: root, arena: level.arenaRadius, color: pattern[0])
        case .supermarket:
            addTiles(to: root, arena: level.arenaRadius, light: pattern[0], dark: pattern[1])
        case .harbor:
            addDock(to: root, arena: level.arenaRadius, plank: pattern[0], pier: pattern[1])
        case .downtown:
            addRoads(to: root, arena: level.arenaRadius, color: pattern[0])
        }
        addPosts(to: root, radius: level.arenaRadius + 1.6, hex: theme.post)
        return root
    }

    private static func addBlanket(to root: Entity, arena: Float, light: UInt32, dark: UInt32) {
        let cell: Float = 0.9
        let count = min(12, max(8, Int(arena * 0.22)))
        let origin = -cell * Float(count - 1) / 2
        for row in 0..<count {
            for column in 0..<count {
                let lightSquare = (row + column).isMultiple(of: 2)
                let tile = ModelEntity(
                    mesh: .generateBox(size: [cell * 0.96, StageLayout.patternHeight, cell * 0.96], cornerRadius: 0),
                    materials: [Paint.unlit(lightSquare ? light : dark)]
                )
                tile.position = [origin + Float(column) * cell, StageLayout.patternCenterY, origin + Float(row) * cell]
                root.addChild(tile)
            }
        }
    }

    private static func addRug(to root: Entity, rug rugColor: UInt32, inset insetColor: UInt32) {
        let rug = ModelEntity(
            mesh: .generateBox(size: [6.5, StageLayout.patternHeight, 4.2], cornerRadius: 0),
            materials: [Paint.unlit(rugColor)]
        )
        rug.position = [0, StageLayout.patternCenterY, 0]
        root.addChild(rug)
        let inset = ModelEntity(
            mesh: .generateBox(size: [5.6, StageLayout.patternHeight, 3.3], cornerRadius: 0),
            materials: [Paint.unlit(insetColor)]
        )
        inset.position = [0, StageLayout.upperPatternCenterY, 0]
        root.addChild(inset)
    }

    private static func addPatio(to root: Entity, color: UInt32) {
        let patio = ModelEntity(
            mesh: .generateCylinder(height: StageLayout.patternHeight, radius: 3.4),
            materials: [Paint.unlit(color)]
        )
        patio.position = [3.2, StageLayout.patternCenterY, 2.4]
        root.addChild(patio)
    }

    private static func addRoads(to root: Entity, arena: Float, color: UInt32) {
        let length = arena * 1.7
        let east = ModelEntity(
            mesh: .generateBox(size: [length, StageLayout.patternHeight, 2.2], cornerRadius: 0),
            materials: [Paint.unlit(color)]
        )
        east.position = [0, StageLayout.patternCenterY, 0]
        root.addChild(east)
        let north = ModelEntity(
            mesh: .generateBox(size: [2.2, StageLayout.patternHeight, length], cornerRadius: 0),
            materials: [Paint.unlit(color)]
        )
        north.position = [0, StageLayout.upperPatternCenterY, 0]
        root.addChild(north)
    }

    private static func addTowel(to root: Entity, color: UInt32, stripe: UInt32) {
        let towel = ModelEntity(
            mesh: .generateBox(size: [3.2, StageLayout.patternHeight, 5.4], cornerRadius: 0),
            materials: [Paint.unlit(color)]
        )
        towel.position = [-2.4, StageLayout.patternCenterY, 1.2]
        root.addChild(towel)
        let band = ModelEntity(
            mesh: .generateBox(size: [3.2, StageLayout.patternHeight, 0.45], cornerRadius: 0),
            materials: [Paint.unlit(stripe)]
        )
        band.position = [-2.4, StageLayout.upperPatternCenterY, 1.2]
        root.addChild(band)
    }

    private static func addPad(to root: Entity, color: UInt32) {
        let pad = ModelEntity(
            mesh: .generateCylinder(height: StageLayout.patternHeight, radius: 4.2),
            materials: [Paint.unlit(color)]
        )
        pad.position = [0, StageLayout.patternCenterY, 0]
        root.addChild(pad)
    }

    private static func addPath(to root: Entity, arena: Float, color: UInt32) {
        let path = ModelEntity(
            mesh: .generateBox(size: [arena * 1.4, StageLayout.patternHeight, 2.4], cornerRadius: 0),
            materials: [Paint.unlit(color)]
        )
        path.position = [0, StageLayout.patternCenterY, -1.5]
        root.addChild(path)
    }

    private static func addTiles(to root: Entity, arena: Float, light: UInt32, dark: UInt32) {
        let cell: Float = 1.1
        let count = min(10, max(6, Int(arena * 0.12)))
        let origin = -cell * Float(count - 1) / 2
        for row in 0..<count {
            for column in 0..<count {
                let lightSquare = (row + column).isMultiple(of: 2)
                let tile = ModelEntity(
                    mesh: .generateBox(size: [cell * 0.94, StageLayout.patternHeight, cell * 0.94], cornerRadius: 0),
                    materials: [Paint.unlit(lightSquare ? light : dark)]
                )
                tile.position = [origin + Float(column) * cell, StageLayout.patternCenterY, origin + Float(row) * cell]
                root.addChild(tile)
            }
        }
    }

    private static func addDock(to root: Entity, arena: Float, plank: UInt32, pier: UInt32) {
        let length = arena * 1.5
        let dock = ModelEntity(
            mesh: .generateBox(size: [length, StageLayout.patternHeight, 3.4], cornerRadius: 0),
            materials: [Paint.unlit(plank)]
        )
        dock.position = [0, StageLayout.patternCenterY, 0.4]
        root.addChild(dock)
        let pier = ModelEntity(
            mesh: .generateBox(size: [2.4, StageLayout.patternHeight, length * 0.55], cornerRadius: 0),
            materials: [Paint.unlit(pier)]
        )
        pier.position = [1.2, StageLayout.upperPatternCenterY, 2.2]
        root.addChild(pier)
    }

    private static func addPosts(to root: Entity, radius: Float, hex: UInt32) {
        let count = 18
        for index in 0..<count {
            let angle = Float(index) / Float(count) * Float.pi * 2
            let post = ModelEntity(
                mesh: .generateCylinder(height: 0.7, radius: 0.08),
                materials: [Paint.unlit(hex)]
            )
            let buried = StageLayout.floorTop - 0.04
            post.position = [cos(angle) * radius, buried + 0.35, sin(angle) * radius]
            root.addChild(post)
        }
    }
}
