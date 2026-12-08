extends Node3D

var rng := RandomNumberGenerator.new()
var building_colors := [Color(0.72, 0.67, 0.58), Color(0.55, 0.64, 0.70), Color(0.75, 0.72, 0.63), Color(0.62, 0.68, 0.58)]

func _ready() -> void:
    rng.seed = 20261208
    _make_city()
    _make_cars()
    _make_pedestrians()

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    return mat

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var item := MeshInstance3D.new()
    item.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    item.mesh = mesh
    item.position = pos
    item.material_override = _material(color)
    parent.add_child(item)
    return item

func _building(pos: Vector3, size: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = "Building"
    body.position = pos
    add_child(body)
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    visual.material_override = _material(color)
    body.add_child(visual)
    var shape := BoxShape3D.new()
    shape.size = size
    var collision := CollisionShape3D.new()
    collision.shape = shape
    body.add_child(collision)
    _box(body, "RoofTrim", Vector3(0, size.y * 0.5 + 0.08, 0), Vector3(size.x + 0.25, 0.16, size.z + 0.25), color.darkened(0.18))
    for floor_i in range(1, int(size.y / 2.5) + 1):
        _box(body, "WindowBand", Vector3(0, float(floor_i) * 2.3 - size.y * 0.5, -size.z * 0.501), Vector3(size.x * 0.58, 0.75, 0.06), Color(0.16, 0.25, 0.31))

func _make_city() -> void:
    var road_color := Color(0.12, 0.13, 0.15)
    var line_color := Color(0.92, 0.86, 0.55)
    for z in [-30.0, 0.0, 30.0]:
        _box(self, "Road_NS", Vector3(0, 0.015, z), Vector3(100, 0.03, 9), road_color)
    for x in [-30.0, 0.0, 30.0]:
        _box(self, "Road_EW", Vector3(x, 0.02, 0), Vector3(9, 0.04, 100), road_color)
    for z in range(-45, 46, 6):
        _box(self, "RoadMark", Vector3(0, 0.04, float(z)), Vector3(0.18, 0.02, 2.2), line_color)
    for x in [-42.0, -18.0, 12.0, 42.0]:
        for z in [-42.0, -18.0, 12.0, 42.0]:
            var h := rng.randf_range(5.0, 13.0)
            var w := rng.randf_range(7.0, 10.0)
            var d := rng.randf_range(7.0, 10.0)
            var color: Color = building_colors[rng.randi_range(0, building_colors.size() - 1)]
            _building(Vector3(x, h * 0.5, z), Vector3(w, h, d), color)

func _make_cars() -> void:
    var car_colors := [Color(0.78, 0.12, 0.10), Color(0.12, 0.28, 0.72), Color(0.85, 0.78, 0.18)]
    for i in range(3):
        var car := CharacterBody3D.new()
        car.name = "DrivableCar_%d" % i
        car.position = Vector3(-10.0 + float(i) * 8.0, 0.55, 6.0)
        car.add_to_group("drivable_vehicle")
        car.set_script(load("res://scripts/vehicle.gd"))
        add_child(car)
        var body_mesh := BoxMesh.new()
        body_mesh.size = Vector3(2.0, 0.8, 3.8)
        var body_visual := MeshInstance3D.new()
        body_visual.mesh = body_mesh
        body_visual.material_override = _material(car_colors[i])
        car.add_child(body_visual)
        var roof_mesh := BoxMesh.new()
        roof_mesh.size = Vector3(1.55, 0.65, 1.8)
        var roof := MeshInstance3D.new()
        roof.mesh = roof_mesh
        roof.position = Vector3(0, 0.65, 0.15)
        roof.material_override = _material(Color(0.12, 0.15, 0.18))
        car.add_child(roof)
        var shape := BoxShape3D.new()
        shape.size = Vector3(2.0, 0.9, 3.8)
        var collision := CollisionShape3D.new()
        collision.shape = shape
        car.add_child(collision)

func _make_pedestrians() -> void:
    for i in range(7):
        var person := CharacterBody3D.new()
        person.name = "Pedestrian_%d" % i
        person.position = Vector3(-22.0 + float(i) * 7.0, 1.0, -5.0 - float(i % 2) * 4.0)
        person.set_script(load("res://scripts/npc.gd"))
        add_child(person)
        var capsule := CapsuleMesh.new()
        capsule.radius = 0.32
        capsule.height = 1.8
        var visual := MeshInstance3D.new()
        visual.mesh = capsule
        visual.position.y = 0.0
        visual.material_override = _material([Color(0.8,0.3,0.2), Color(0.2,0.45,0.8), Color(0.3,0.65,0.35)][i % 3])
        person.add_child(visual)
        var shape := CapsuleShape3D.new()
        shape.radius = 0.32
        shape.height = 1.8
        var collision := CollisionShape3D.new()
        collision.shape = shape
        person.add_child(collision)
