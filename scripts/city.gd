extends Node3D

# Lightweight procedural starter city. All geometry uses primitive meshes.
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 20261208
    _make_city()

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

func _make_city() -> void:
    var road_mat := _material(Color(0.12, 0.13, 0.15))
    var line_mat := _material(Color(0.92, 0.86, 0.55))
    # Two crossing roads and side streets.
    for z in [-30.0, 0.0, 30.0]:
        _box(self, "Road_NS", Vector3(0, 0.015, z), Vector3(100, 0.03, 9), road_mat.albedo_color)
    for x in [-30.0, 0.0, 30.0]:
        _box(self, "Road_EW", Vector3(x, 0.02, 0), Vector3(9, 0.04, 100), road_mat.albedo_color)
    for z in range(-45, 46, 6):
        _box(self, "RoadMark", Vector3(0, 0.04, float(z)), Vector3(0.18, 0.02, 2.2), line_mat.albedo_color)
    # Buildings in city blocks, leaving the roads clear.
    var colors := [Color(0.72, 0.67, 0.58), Color(0.55, 0.64, 0.70), Color(0.75, 0.72, 0.63), Color(0.62, 0.68, 0.58)]
    for x in [-42.0, -18.0, 12.0, 42.0]:
        for z in [-42.0, -18.0, 12.0, 42.0]:
            var h := rng.randf_range(5.0, 13.0)
            var w := rng.randf_range(7.0, 10.0)
            var d := rng.randf_range(7.0, 10.0)
            var c: Color = colors[rng.randi_range(0, colors.size() - 1)]
            _box(self, "Building", Vector3(x, h * 0.5, z), Vector3(w, h, d), c)
            # Flat roof and simple dark windows on the street-facing side.
            _box(self, "Roof", Vector3(x, h + 0.08, z), Vector3(w + 0.25, 0.16, d + 0.25), c.darkened(0.18))
            for floor_i in range(1, int(h / 2.5) + 1):
                _box(self, "WindowBand", Vector3(x, float(floor_i) * 2.3, z - d * 0.501), Vector3(w * 0.58, 0.75, 0.06), Color(0.16, 0.25, 0.31))
    # A few parked cars as recognizable low-poly props.
    for i in range(5):
        var x := -12.0 + float(i) * 5.5
        _box(self, "ParkedCarBody", Vector3(x, 0.65, 5.7), Vector3(2.2, 0.9, 4.0), [Color(0.75,0.12,0.10), Color(0.12,0.28,0.72), Color(0.85,0.78,0.18)][i % 3])
        _box(self, "ParkedCarRoof", Vector3(x, 1.25, 5.7), Vector3(1.65, 0.55, 2.0), Color(0.12,0.15,0.18))
