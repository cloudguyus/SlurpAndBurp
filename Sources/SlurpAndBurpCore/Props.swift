import Foundation

public enum PropKind: String, Codable, CaseIterable, Sendable {
    case grape, cookie, napkin, plate, cupcake, sandwich, thermos, cooler, basket
    case spoon, spatula, mug, kettle, toaster, pot, chair, table, fridge
    case ball, frisbee, gnome, wateringCan, planter, grill, bike, doghouse
    case cone, hydrant, trashCan, bench, car, tree, kiosk, building
    case shell, flipFlop, beachBall, pail, umbrella, surfboard, sandcastle
    case block, jumpRope, tricycle, slide, seesaw, swing, playhouse
    case apple, egg, hayBale, crate, wheelbarrow, tractor, silo, barn
    case can, bottle, cereal, shoppingBasket, cart, pallet, freezer, gondola
    case buoy, crab, barrel, rowboat, anchor, container, tugboat, crane
    case paper, scooter, mailbox, taxi, bus, statue, billboard, tower

    public var displayName: String {
        switch self {
        case .grape: return "Grape"
        case .cookie: return "Cookie"
        case .napkin: return "Napkin"
        case .plate: return "Plate"
        case .cupcake: return "Cupcake"
        case .sandwich: return "Sandwich"
        case .thermos: return "Thermos"
        case .cooler: return "Cooler"
        case .basket: return "Basket"
        case .spoon: return "Spoon"
        case .spatula: return "Spatula"
        case .mug: return "Mug"
        case .kettle: return "Kettle"
        case .toaster: return "Toaster"
        case .pot: return "Pot"
        case .chair: return "Chair"
        case .table: return "Table"
        case .fridge: return "Fridge"
        case .ball: return "Ball"
        case .frisbee: return "Frisbee"
        case .gnome: return "Gnome"
        case .wateringCan: return "Watering Can"
        case .planter: return "Planter"
        case .grill: return "Grill"
        case .bike: return "Bike"
        case .doghouse: return "Doghouse"
        case .cone: return "Cone"
        case .hydrant: return "Hydrant"
        case .trashCan: return "Trash Can"
        case .bench: return "Bench"
        case .car: return "Car"
        case .tree: return "Tree"
        case .kiosk: return "Kiosk"
        case .building: return "Building"
        case .shell: return "Shell"
        case .flipFlop: return "Flip-Flop"
        case .beachBall: return "Beach Ball"
        case .pail: return "Pail"
        case .umbrella: return "Umbrella"
        case .surfboard: return "Surfboard"
        case .sandcastle: return "Sandcastle"
        case .block: return "Block"
        case .jumpRope: return "Jump Rope"
        case .tricycle: return "Tricycle"
        case .slide: return "Slide"
        case .seesaw: return "Seesaw"
        case .swing: return "Swing"
        case .playhouse: return "Playhouse"
        case .apple: return "Apple"
        case .egg: return "Egg"
        case .hayBale: return "Hay Bale"
        case .crate: return "Crate"
        case .wheelbarrow: return "Wheelbarrow"
        case .tractor: return "Tractor"
        case .silo: return "Silo"
        case .barn: return "Barn"
        case .can: return "Can"
        case .bottle: return "Bottle"
        case .cereal: return "Cereal"
        case .shoppingBasket: return "Shopping Basket"
        case .cart: return "Cart"
        case .pallet: return "Pallet"
        case .freezer: return "Freezer"
        case .gondola: return "Aisle"
        case .buoy: return "Buoy"
        case .crab: return "Crab"
        case .barrel: return "Barrel"
        case .rowboat: return "Rowboat"
        case .anchor: return "Anchor"
        case .container: return "Container"
        case .tugboat: return "Tugboat"
        case .crane: return "Crane"
        case .paper: return "Flyer"
        case .scooter: return "Scooter"
        case .mailbox: return "Mailbox"
        case .taxi: return "Taxi"
        case .bus: return "Bus"
        case .statue: return "Statue"
        case .billboard: return "Billboard"
        case .tower: return "Tower"
        }
    }

    /// Horizontal footprint. The hole has to grow past this before the prop tips in.
    public var radius: Float {
        switch self {
        case .grape: return 0.22
        case .cookie: return 0.36
        case .napkin: return 0.30
        case .plate: return 0.46
        case .cupcake: return 0.62
        case .sandwich: return 0.78
        case .thermos: return 0.96
        case .cooler: return 1.28
        case .basket: return 1.58
        case .spoon: return 0.24
        case .spatula: return 0.34
        case .mug: return 0.50
        case .kettle: return 0.74
        case .toaster: return 0.98
        case .pot: return 1.18
        case .chair: return 1.38
        case .table: return 2.1
        case .fridge: return 2.6
        case .ball: return 0.26
        case .frisbee: return 0.38
        case .gnome: return 0.56
        case .wateringCan: return 0.76
        case .planter: return 0.98
        case .grill: return 1.38
        case .bike: return 1.8
        case .doghouse: return 2.4
        case .cone: return 0.28
        case .hydrant: return 0.42
        case .trashCan: return 0.56
        case .bench: return 1.08
        case .car: return 1.58
        case .tree: return 2.1
        case .kiosk: return 2.75
        case .building: return 3.55
        case .shell: return 0.26
        case .flipFlop: return 0.40
        case .beachBall: return 0.55
        case .pail: return 0.78
        case .umbrella: return 1.15
        case .surfboard: return 1.55
        case .sandcastle: return 3.90
        case .block: return 0.26
        case .jumpRope: return 0.42
        case .tricycle: return 0.85
        case .slide: return 1.35
        case .seesaw: return 1.70
        case .swing: return 2.20
        case .playhouse: return 4.30
        case .apple: return 0.24
        case .egg: return 0.34
        case .hayBale: return 0.72
        case .crate: return 0.98
        case .wheelbarrow: return 1.28
        case .tractor: return 1.95
        case .silo: return 2.70
        case .barn: return 4.70
        case .can: return 0.22
        case .bottle: return 0.32
        case .cereal: return 0.50
        case .shoppingBasket: return 0.74
        case .cart: return 1.18
        case .pallet: return 1.65
        case .freezer: return 2.35
        case .gondola: return 5.05
        case .buoy: return 0.26
        case .crab: return 0.44
        case .barrel: return 0.64
        case .rowboat: return 1.40
        case .anchor: return 1.05
        case .container: return 2.40
        case .tugboat: return 3.20
        case .crane: return 5.40
        case .paper: return 0.20
        case .scooter: return 0.55
        case .mailbox: return 0.48
        case .taxi: return 1.45
        case .bus: return 2.20
        case .statue: return 2.80
        case .billboard: return 3.60
        case .tower: return 5.80
        }
    }

    /// Approximate height, used so props sit on the ground and sink out of sight.
    public var height: Float {
        switch self {
        case .grape: return 0.4
        case .cookie: return 0.22
        case .napkin: return 0.08
        case .plate: return 0.1
        case .cupcake: return 0.55
        case .sandwich: return 0.4
        case .thermos: return 0.9
        case .cooler: return 0.85
        case .basket: return 0.7
        case .spoon: return 0.16
        case .spatula: return 0.12
        case .mug: return 0.5
        case .kettle: return 0.7
        case .toaster: return 0.55
        case .pot: return 0.6
        case .chair: return 1.0
        case .table: return 0.9
        case .fridge: return 2.2
        case .ball: return 0.5
        case .frisbee: return 0.1
        case .gnome: return 0.9
        case .wateringCan: return 0.7
        case .planter: return 0.7
        case .grill: return 1.0
        case .bike: return 1.1
        case .doghouse: return 1.5
        case .cone: return 0.7
        case .hydrant: return 0.7
        case .trashCan: return 0.8
        case .bench: return 0.7
        case .car: return 0.7
        case .tree: return 2.4
        case .kiosk: return 1.8
        case .building: return 3.2
        case .shell: return 0.25
        case .flipFlop: return 0.12
        case .beachBall: return 0.9
        case .pail: return 0.75
        case .umbrella: return 1.4
        case .surfboard: return 0.16
        case .sandcastle: return 1.6
        case .block: return 0.9
        case .jumpRope: return 0.1
        case .tricycle: return 0.8
        case .slide: return 1.2
        case .seesaw: return 0.6
        case .swing: return 1.6
        case .playhouse: return 1.8
        case .apple: return 0.7
        case .egg: return 0.55
        case .hayBale: return 0.6
        case .crate: return 0.85
        case .wheelbarrow: return 0.7
        case .tractor: return 1.2
        case .silo: return 2.3
        case .barn: return 1.8
        case .can: return 0.9
        case .bottle: return 1.05
        case .cereal: return 1.05
        case .shoppingBasket: return 0.6
        case .cart: return 1.0
        case .pallet: return 0.2
        case .freezer: return 1.5
        case .gondola: return 1.8
        case .buoy: return 0.7
        case .crab: return 0.35
        case .barrel: return 0.9
        case .rowboat: return 0.45
        case .anchor: return 0.9
        case .container: return 1.15
        case .tugboat: return 1.1
        case .crane: return 2.4
        case .paper: return 0.06
        case .scooter: return 0.9
        case .mailbox: return 1.1
        case .taxi: return 0.7
        case .bus: return 1.1
        case .statue: return 2.0
        case .billboard: return 2.2
        case .tower: return 3.4
        }
    }

    /// Lowest point of the unscaled mesh. World height is this times `radius`, plus any rest lift.
    public var localBottom: Float {
        switch self {
        case .grape: return 0.04
        case .cookie: return 0.06
        case .napkin: return 0.03
        case .plate: return 0.04
        case .cupcake: return 0.05
        case .sandwich: return 0.09
        case .thermos: return 0.075
        case .cooler: return 0.05
        case .basket: return 0.05
        case .spoon: return -0.26
        case .spatula: return 0.05
        case .mug: return 0.06
        case .kettle: return 0
        case .toaster: return 0.07
        case .pot: return 0.085
        case .chair: return 0.005
        case .table: return 0.01
        case .fridge: return 0.025
        case .ball: return 0
        case .frisbee: return 0.04
        case .gnome: return 0.045
        case .wateringCan: return 0.1
        case .planter: return 0.06
        case .grill: return 0.01
        case .bike: return 0.37
        case .doghouse: return 0.05
        case .cone: return 0.03
        case .hydrant: return 0.1
        case .trashCan: return 0.025
        case .bench: return 0.015
        case .car: return 0.16
        case .tree: return 0.025
        case .kiosk: return 0.075
        case .building: return 0.03
        case .shell: return 0.03
        case .flipFlop: return 0.035
        case .beachBall: return 0
        case .pail: return 0.06
        case .umbrella: return 0.005
        case .surfboard: return 0.045
        case .sandcastle: return 0.025
        case .block: return 0.03
        case .jumpRope: return 0.035
        case .tricycle: return 0
        case .slide: return 0.02
        case .seesaw: return 0.02
        case .swing: return 0.02
        case .playhouse: return 0.03
        case .apple: return 0.02
        case .egg: return 0.05
        case .hayBale: return 0
        case .crate: return 0.05
        case .wheelbarrow: return 0
        case .tractor: return 0
        case .silo: return 0.05
        case .barn: return 0.04
        case .can: return 0.03
        case .bottle: return 0.05
        case .cereal: return 0.025
        case .shoppingBasket: return 0.045
        case .cart: return 0
        case .pallet: return 0.045
        case .freezer: return 0.03
        case .gondola: return 0.05
        case .buoy: return 0.1
        case .crab: return 0.02
        case .barrel: return 0.055
        case .rowboat: return 0.08
        case .anchor: return 0.03
        case .container: return 0.05
        case .tugboat: return 0.05
        case .crane: return 0.03
        case .paper: return 0.02
        case .scooter: return 0
        case .mailbox: return 0.02
        case .taxi: return 0
        case .bus: return 0
        case .statue: return 0.03
        case .billboard: return 0.02
        case .tower: return 0.03
        }
    }
}

public struct PropSpawn: Equatable, Identifiable, Sendable {
    public let id: Int
    public let kind: PropKind
    public var position: Vec2
    public var yaw: Float
    public let radius: Float
    public let height: Float
    public let mass: Float
    public let score: Int

    public init(
        id: Int,
        kind: PropKind,
        position: Vec2,
        yaw: Float,
        radius: Float,
        height: Float,
        mass: Float,
        score: Int
    ) {
        self.id = id
        self.kind = kind
        self.position = position
        self.yaw = yaw
        self.radius = radius
        self.height = height
        self.mass = mass
        self.score = score
    }
}
