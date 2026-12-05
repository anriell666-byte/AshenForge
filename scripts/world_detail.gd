extends RefCounted
## Cohesive hand-authored low-poly dressing for Greywood interiors and vehicles.
## Detail is batched into a few meshes per location to keep Android draw calls modest.

const LP = preload("res://scripts/lowpoly.gd")

const WOOD := Color(0.31, 0.22, 0.15)
const DARK_WOOD := Color(0.18, 0.14, 0.11)
const METAL := Color(0.22, 0.27, 0.26)
const RUST := Color(0.43, 0.19, 0.10)
const DUST := Color(0.43, 0.40, 0.33)
const CLOTH := Color(0.36, 0.39, 0.34)

static func _commit(parent: Node3D, mesh: Object, label: String) -> void:
    if mesh == null or mesh.is_empty():
        return
    var node: MeshInstance3D = mesh.to_node(label)
    node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(node)

static func decorate_greywood(game: Node) -> void:
    for label in ["House A", "House B", "House C"]:
        var house := game.get_node_or_null(NodePath(label)) as Node3D
        if house != null:
            _house_interior(house, label)
    var market := game.get_node_or_null(NodePath("Greywood Market")) as Node3D
    if market != null:
        _market_interior(market)
    var garage := game.get_node_or_null(NodePath("Garage")) as Node3D
    if garage != null:
        _garage_interior(garage)

static func _house_interior(root: Node3D, label: String) -> void:
    var b := LP.new()
    b.jitter = 0.012
    var accent := Color(0.48, 0.36, 0.24)
    if label == "House B":
        accent = Color(0.31, 0.38, 0.36)
    elif label == "House C":
        accent = Color(0.48, 0.43, 0.31)

    # Bed linen, pillow, folded blanket and a battered bedside cabinet.
    b.box(Vector3(-2.65, 0.535, -2.35), Vector3(1.72, 0.035, 1.08), CLOTH)
    b.box(Vector3(-2.65, 0.565, -2.72), Vector3(0.72, 0.12, 0.42), Color(0.58, 0.55, 0.45))
    b.box(Vector3(-2.65, 0.59, -1.92), Vector3(1.74, 0.08, 0.28), accent.darkened(0.12))
    b.box(Vector3(-3.85, 0.42, -2.45), Vector3(0.62, 0.82, 0.58), WOOD)
    b.box(Vector3(-3.85, 0.84, -2.45), Vector3(0.66, 0.07, 0.62), accent)
    b.box(Vector3(-3.85, 0.43, -2.14), Vector3(0.38, 0.025, 0.02), METAL)

    # Kitchen unit: doors, handles, sink, tap and a small cooker.
    for x in [1.85, 2.55, 3.25]:
        b.box(Vector3(x, 0.56, -2.08), Vector3(0.62, 0.82, 0.055), accent)
        b.box(Vector3(x + 0.20, 0.56, -2.035), Vector3(0.035, 0.12, 0.035), METAL)
    b.box(Vector3(2.55, 1.13, -2.08), Vector3(2.35, 0.12, 0.82), DUST)
    b.box(Vector3(2.05, 1.205, -2.18), Vector3(0.72, 0.018, 0.52), METAL)
    b.blob(Vector3(2.05, 1.218, -2.18), Vector3(0.27, 0.018, 0.18), Color(0.19, 0.24, 0.23), 2, 7)
    b.limb_between(Vector3(2.42, 1.18, -2.18), Vector3(2.42, 1.48, -2.18), 0.025, 0.025, METAL, 5)
    b.limb_between(Vector3(2.42, 1.48, -2.18), Vector3(2.27, 1.48, -2.18), 0.025, 0.025, METAL, 5)
    b.box(Vector3(3.05, 1.215, -2.18), Vector3(0.72, 0.035, 0.58), DARK_WOOD)
    for x in [2.82, 3.08, 3.34]:
        b.frustum(Vector3(x, 1.24, -2.18), 0.035, 0.09, 0.09, 0.075, 0.075, 8, METAL)
        b.blob(Vector3(x, 1.28, -2.18), Vector3(0.035, 0.012, 0.035), Color(0.12, 0.13, 0.12), 2, 6)

    # Wall shelf clutter: books, tin cans and a small radio.
    for i in range(3):
        var x := -2.78 + float(i) * 0.38
        b.box(Vector3(x, 2.43, -3.48), Vector3(0.22, 0.34 + float(i % 2) * 0.08, 0.22), [Color(0.45,0.18,0.12), Color(0.22,0.31,0.28), Color(0.55,0.43,0.25)][i])
    b.box(Vector3(-1.25, 2.39, -3.48), Vector3(0.48, 0.26, 0.28), Color(0.15, 0.18, 0.17))
    b.box(Vector3(-1.25, 2.42, -3.325), Vector3(0.24, 0.08, 0.025), Color(0.67, 0.55, 0.32))
    for x in [1.1, 1.5]:
        b.frustum(Vector3(x, 1.22, -1.65), 0.24, 0.07, 0.07, 0.07, 0.07, 7, Color(0.36, 0.42, 0.34))
        b.frustum(Vector3(x, 1.46, -1.65), 0.035, 0.075, 0.075, 0.075, 0.075, 7, METAL)
    # Scuffed plaster patches and exposed timber around the room.
    for i in range(5):
        var x := -3.5 + float(i) * 1.45
        b.box(Vector3(x, 3.52 - float(i % 2) * 0.18, -3.765), Vector3(0.62, 0.12, 0.025), tint_color(accent, i))
    _commit(root, b, "Interior dressing " + label)

static func tint_color(base: Color, index: int) -> Color:
    return base.darkened(0.10 + float(index % 3) * 0.045)

static func _market_interior(root: Node3D) -> void:
    var b := LP.new()
    b.jitter = 0.01
    var labels := [Color(0.58,0.25,0.14), Color(0.34,0.43,0.27), Color(0.63,0.51,0.28), Color(0.24,0.34,0.43)]
    # Stock on both long shelves: jars, tins, cartons and empty gaps.
    for side in [-1.0, 1.0]:
        var x: float = float(side) * 3.7
        for row in range(3):
            var z := -3.0 + float(row) * 1.0
            for col in range(4):
                if (row + col) % 4 == 0:
                    continue
                var xx: float = x + (float(col) - 1.5) * 0.09
                var yy := 0.55 + float(row) * 0.58
                b.frustum(Vector3(xx, yy, z), 0.22, 0.065, 0.065, 0.06, 0.06, 7, labels[(row + col) % labels.size()])
                b.frustum(Vector3(xx, yy + 0.22, z), 0.025, 0.067, 0.067, 0.067, 0.067, 7, METAL)
    # Counter display: scattered food tins, a cash register and a toppled carton.
    for i in range(4):
        var x := -1.7 + float(i) * 0.9
        b.frustum(Vector3(x, 1.32, -0.55), 0.28, 0.085, 0.085, 0.08, 0.08, 8, labels[i])
    b.box(Vector3(1.65, 1.38, -0.55), Vector3(0.58, 0.32, 0.42), Color(0.16,0.19,0.18))
    b.box(Vector3(1.65, 1.56, -0.55), Vector3(0.42, 0.035, 0.28), Color(0.34,0.42,0.36))
    b.box(Vector3(-2.1, 0.52, 1.25), Vector3(0.62, 0.42, 0.48), Color(0.48,0.35,0.22))
    b.box(Vector3(-2.1, 0.75, 1.25), Vector3(0.66, 0.05, 0.52), Color(0.26,0.20,0.14))
    # A broken refrigerator at the back, with shelves visible through the dark opening.
    b.box(Vector3(0.0, 1.1, -3.85), Vector3(1.15, 2.1, 0.12), Color(0.29,0.33,0.32))
    b.box(Vector3(0.0, 1.15, -3.76), Vector3(0.92, 1.75, 0.04), Color(0.09,0.13,0.13))
    for y in [0.58, 1.12, 1.66]:
        b.box(Vector3(0.0, y, -3.70), Vector3(0.82, 0.035, 0.16), METAL)
    _commit(root, b, "Market stock and fixtures")

static func _garage_interior(root: Node3D) -> void:
    var b := LP.new()
    b.jitter = 0.012
    # Tool board with silhouettes: wrench, saw, hammer, pliers and spare parts.
    b.box(Vector3(-2.5, 2.1, -3.53), Vector3(2.55, 1.18, 0.08), Color(0.18,0.22,0.21))
    for i in range(5):
        var x := -3.45 + float(i) * 0.46
        b.limb_between(Vector3(x, 2.55, -3.46), Vector3(x + 0.08, 1.95, -3.46), 0.035, 0.025, METAL, 5)
        b.box(Vector3(x + 0.08, 2.45, -3.45), Vector3(0.15, 0.12, 0.05), RUST if i == 2 else WOOD)
    # Workbench clutter and stacked spare tires.
    b.box(Vector3(-2.5, 1.13, -1.68), Vector3(2.1, 0.08, 0.72), Color(0.40,0.29,0.18))
    b.box(Vector3(-3.1, 1.22, -1.72), Vector3(0.48, 0.12, 0.28), METAL)
    b.box(Vector3(-2.3, 1.22, -1.72), Vector3(0.28, 0.16, 0.2), RUST)
    for i in range(3):
        var y := 0.38 + float(i) * 0.36
        b.frustum(Vector3(3.7, y, -2.45), 0.28, 0.48, 0.48, 0.48, 0.48, 10, Color(0.075,0.08,0.08))
        b.frustum(Vector3(3.7, y + 0.01, -2.45), 0.29, 0.25, 0.25, 0.25, 0.25, 10, Color(0.20,0.21,0.20))
    # Oil stains and scattered bolts on the floor.
    for i in range(5):
        var x := -1.8 + float(i) * 0.7
        b.blob(Vector3(x, 0.015, 0.8 + float(i % 2) * 0.5), Vector3(0.28,0.008,0.18), Color(0.12,0.14,0.13), 1, 7)
        b.blob(Vector3(x + 0.22, 0.035, 1.25), Vector3(0.025,0.02,0.025), METAL, 2, 5)
    _commit(root, b, "Garage workshop clutter")

static func decorate_vehicle(car: Node3D, paint: Color) -> void:
    var b := LP.new()
    b.jitter = 0.014
    var glass := Color(0.10, 0.16, 0.17)
    var trim := Color(0.12, 0.15, 0.14)
    # Front grille, radiator slats, plate and asymmetrical damage.
    b.box(Vector3(-2.12, 0.82, 0), Vector3(0.035, 0.34, 0.82), trim)
    for z in [-0.28,-0.14,0.0,0.14,0.28]:
        b.box(Vector3(-2.145, 0.82, z), Vector3(0.018,0.025,0.09), METAL)
    b.box(Vector3(-2.17, 0.46, 0), Vector3(0.035,0.13,0.54), Color(0.52,0.52,0.44))
    b.box(Vector3(-2.18, 0.45, 0), Vector3(0.018,0.055,0.34), Color(0.12,0.15,0.14))
    # Door seams, handles, side mirrors and damaged trim.
    for side in [-1.0,1.0]:
        var z: float = float(side) * 0.94
        b.box(Vector3(-0.15,1.1,z),Vector3(0.035,0.62,0.025),trim)
        b.box(Vector3(0.95,1.08,z),Vector3(0.035,0.62,0.025),trim)
        b.box(Vector3(0.32,1.24,z * 1.025),Vector3(0.24,0.035,0.035),METAL)
        b.box(Vector3(-0.92,1.42,z * 1.04),Vector3(0.24,0.13,0.18),paint.darkened(0.18))
        b.box(Vector3(-1.02,1.48,z * 1.10),Vector3(0.22,0.08,0.12),glass)
        b.box(Vector3(0.92,1.48,z * 1.04),Vector3(0.28,0.12,0.035),Color(0.16,0.20,0.19))
        # Rust streaks along lower doors.
        for i in range(3):
            b.box(Vector3(-0.45 + float(i) * 0.52,0.83,z * 1.02),Vector3(0.18,0.06,0.018),RUST.darkened(float(i)*0.08))
    # Wheel hubs and simple tread blocks.
    for x in [-1.35,1.35]:
        for side in [-1.0,1.0]:
            var z: float = float(side) * 1.075
            b.frustum(Vector3(x,0.43,z),0.035,0.23,0.23,0.23,0.23,10,Color(0.36,0.37,0.34))
            b.blob(Vector3(x,0.43,z * 1.035),Vector3(0.075,0.075,0.025),Color(0.12,0.14,0.13),2,7)
            for tread in range(6):
                var a := float(tread) * TAU / 6.0
                b.box(Vector3(x + cos(a)*0.405,0.43 + sin(a)*0.405,z * 0.97),Vector3(0.13,0.07,0.22),Color(0.09,0.095,0.09))
    # Tail lamps and broken rear window splinters.
    for side in [-1.0,1.0]:
        b.box(Vector3(2.12,0.83,side*0.68),Vector3(0.04,0.22,0.32),Color(0.48,0.10,0.07))
        b.box(Vector3(2.14,0.88,side*0.68),Vector3(0.025,0.07,0.26),Color(0.78,0.34,0.12))
    # Windshield cracks are stylised, not transparent geometry.
    b.limb_between(Vector3(-0.85,1.88,-0.85),Vector3(-0.18,1.42,-0.85),0.012,0.008,Color(0.53,0.61,0.58),4)
    b.limb_between(Vector3(-0.18,1.42,-0.85),Vector3(0.12,1.78,-0.85),0.008,0.005,Color(0.53,0.61,0.58),4)
    _commit(car,b,"Vehicle detail mesh")
