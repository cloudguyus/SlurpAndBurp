import Foundation

/// A flat color. Prop and floor swatches live here so tests can check they stay apart.
public struct Swatch: Equatable, Sendable {
    public var red: Float
    public var green: Float
    public var blue: Float

    public init(hex: UInt32) {
        red = Float((hex >> 16) & 0xFF) / 255
        green = Float((hex >> 8) & 0xFF) / 255
        blue = Float(hex & 0xFF) / 255
    }

    public var hex: UInt32 {
        let redByte = UInt32((red * 255).rounded())
        let greenByte = UInt32((green * 255).rounded())
        let blueByte = UInt32((blue * 255).rounded())
        return (redByte << 16) | (greenByte << 8) | blueByte
    }

    /// Euclidean distance in RGB, 0 when the colors match and about 1.73 at opposite corners.
    public func distance(to other: Swatch) -> Float {
        let dr = red - other.red
        let dg = green - other.green
        let db = blue - other.blue
        return (dr * dr + dg * dg + db * db).squareRoot()
    }

    /// About 90/255. Below this, a prop starts to vanish into the floor.
    public static let minimumFloorDistance: Float = 90 / 255
}

extension PropKind {
    /// Colors used to draw this prop, largest surfaces first. The scene reads these.
    public var swatches: [Swatch] {
        switch self {
        case .grape: return [Swatch(hex: 0x7B3FE4), Swatch(hex: 0x1B5E20)]
        case .cookie: return [Swatch(hex: 0x8D4E00), Swatch(hex: 0x3E2723)]
        case .napkin: return [Swatch(hex: 0x5E35B1)]
        case .plate: return [Swatch(hex: 0x1565C0), Swatch(hex: 0x0D47A1)]
        case .cupcake: return [Swatch(hex: 0x7E57C2), Swatch(hex: 0x5E35B1), Swatch(hex: 0x311B92)]
        case .sandwich: return [Swatch(hex: 0x6D4C41), Swatch(hex: 0x00838F), Swatch(hex: 0xF9A825), Swatch(hex: 0x4E342E)]
        case .thermos: return [Swatch(hex: 0x1A237E), Swatch(hex: 0xF9A825), Swatch(hex: 0x00838F)]
        case .cooler: return [Swatch(hex: 0x00838F), Swatch(hex: 0x01579B), Swatch(hex: 0xF9A825)]
        case .basket: return [Swatch(hex: 0x4E342E), Swatch(hex: 0x6D4C41), Swatch(hex: 0x3E2723)]
        case .spoon: return [Swatch(hex: 0x283593), Swatch(hex: 0x1A237E)]
        case .spatula: return [Swatch(hex: 0x6A1B9A), Swatch(hex: 0x00897B)]
        case .mug: return [Swatch(hex: 0x1565C0), Swatch(hex: 0x3E2723), Swatch(hex: 0x0D47A1)]
        case .kettle: return [Swatch(hex: 0x6A1B9A), Swatch(hex: 0x311B92)]
        case .toaster: return [Swatch(hex: 0x1A237E), Swatch(hex: 0x212121), Swatch(hex: 0x00ACC1)]
        case .pot: return [Swatch(hex: 0x00695C), Swatch(hex: 0x004D40), Swatch(hex: 0x00ACC1)]
        case .chair: return [Swatch(hex: 0x0277BD), Swatch(hex: 0x3E2723)]
        case .table: return [Swatch(hex: 0x4A148C), Swatch(hex: 0x311B92)]
        case .fridge: return [Swatch(hex: 0x263238), Swatch(hex: 0x455A64), Swatch(hex: 0x00ACC1), Swatch(hex: 0x26C6DA)]
        case .ball: return [Swatch(hex: 0xD81B60), Swatch(hex: 0xAD1457)]
        case .frisbee: return [Swatch(hex: 0xF9A825)]
        case .gnome: return [Swatch(hex: 0x1565C0), Swatch(hex: 0x4FC3F7), Swatch(hex: 0xB71C1C), Swatch(hex: 0xE65100)]
        case .wateringCan: return [Swatch(hex: 0x1565C0), Swatch(hex: 0x0D47A1)]
        case .planter: return [Swatch(hex: 0x6A1B9A), Swatch(hex: 0x1B5E20), Swatch(hex: 0x004D40), Swatch(hex: 0x006064)]
        case .grill: return [Swatch(hex: 0x1A237E), Swatch(hex: 0x0D1259), Swatch(hex: 0xF9A825), Swatch(hex: 0x212121)]
        case .bike: return [Swatch(hex: 0x212121), Swatch(hex: 0x00BFA5), Swatch(hex: 0xD81B60)]
        case .doghouse: return [Swatch(hex: 0xC62828), Swatch(hex: 0x4E342E), Swatch(hex: 0x212121)]
        case .cone: return [Swatch(hex: 0xE65100), Swatch(hex: 0x212121)]
        case .hydrant: return [Swatch(hex: 0xC62828), Swatch(hex: 0xB71C1C), Swatch(hex: 0x212121)]
        case .trashCan: return [Swatch(hex: 0x6A1B9A), Swatch(hex: 0x4A148C)]
        case .bench: return [Swatch(hex: 0xE65100), Swatch(hex: 0x3E2723)]
        case .car: return [Swatch(hex: 0x1565C0), Swatch(hex: 0x0D47A1), Swatch(hex: 0x212121)]
        case .tree: return [Swatch(hex: 0x4E342E), Swatch(hex: 0x1B5E20), Swatch(hex: 0x004D40)]
        case .kiosk: return [Swatch(hex: 0x4E342E), Swatch(hex: 0xC62828), Swatch(hex: 0xF9A825)]
        case .building: return [Swatch(hex: 0xF9A825), Swatch(hex: 0xE65100), Swatch(hex: 0x01579B), Swatch(hex: 0x3E2723)]
        }
    }
}

public struct FloorColors: Equatable, Sendable {
    public var ground: Swatch
    public var trim: Swatch
    public var pattern: [Swatch]

    public var all: [Swatch] { [ground, trim] + pattern }
}

/// How the arena discs and patterns are stacked so their tops never share a plane.
public enum StageLayout {
    public static let lipHeight: Float = 0.012
    public static let lipCenterY: Float = 0.006
    public static var lipTop: Float { lipCenterY + lipHeight / 2 }

    public static let floorHeight: Float = 0.012
    public static let floorGap: Float = 0.008
    public static var floorCenterY: Float { lipTop + floorGap + floorHeight / 2 }
    public static var floorTop: Float { floorCenterY + floorHeight / 2 }

    public static let patternHeight: Float = 0.01
    public static let patternGap: Float = 0.008
    public static var patternCenterY: Float { floorTop + patternGap + patternHeight / 2 }
    public static var patternTop: Float { patternCenterY + patternHeight / 2 }

    /// A second pattern layer (kitchen inset, crossing city road) sits above the first.
    public static var upperPatternCenterY: Float { patternTop + patternGap + patternHeight / 2 }
    public static var upperPatternTop: Float { upperPatternCenterY + patternHeight / 2 }
}

/// Soft contact mark under each prop. The disc is translucent and sits just above that level's highest floor.
public enum ContactShadow {
    public static let opacity: Float = 0.3
    public static let epsilon: Float = 0.002
    public static let thickness: Float = 0.001
    public static let clearance: Float = 0.004

    public static func centerY(surfaceTop: Float) -> Float {
        surfaceTop + epsilon + thickness / 2
    }

    public static func top(surfaceTop: Float) -> Float {
        centerY(surfaceTop: surfaceTop) + thickness / 2
    }

    /// How far to raise a prop so its lowest point clears the shadow.
    public static func restLift(localBottom: Float, radius: Float, surfaceTop: Float) -> Float {
        let naturalBottom = localBottom * radius
        return max(0, top(surfaceTop: surfaceTop) + clearance - naturalBottom)
    }

    public static func propBottom(localBottom: Float, radius: Float, surfaceTop: Float) -> Float {
        localBottom * radius + restLift(localBottom: localBottom, radius: radius, surfaceTop: surfaceTop)
    }
}

extension LevelID {
    /// Highest floor the props can stand on, including rugs and roads.
    public var surfaceTop: Float {
        switch self {
        case .picnic, .backyard:
            return StageLayout.patternTop
        case .kitchen, .city:
            return StageLayout.upperPatternTop
        }
    }
}

extension LevelID {
    /// Ground, trim, and the pattern props actually sit on.
    public var floors: FloorColors {
        switch self {
        case .picnic:
            return FloorColors(
                ground: Swatch(hex: 0x7BC96F),
                trim: Swatch(hex: 0xF2D2A9),
                pattern: [Swatch(hex: 0xF7F1E1), Swatch(hex: 0xE25B5B)]
            )
        case .kitchen:
            return FloorColors(
                ground: Swatch(hex: 0xE7D3B0),
                trim: Swatch(hex: 0xC47A4A),
                pattern: [Swatch(hex: 0xD96C4A), Swatch(hex: 0xF3D2A4)]
            )
        case .backyard:
            return FloorColors(
                ground: Swatch(hex: 0x6FBF73),
                trim: Swatch(hex: 0xC4A574),
                pattern: [Swatch(hex: 0xE2C29A)]
            )
        case .city:
            return FloorColors(
                ground: Swatch(hex: 0xB7C0CE),
                trim: Swatch(hex: 0x8B93A3),
                pattern: [Swatch(hex: 0x6E7684)]
            )
        }
    }
}
