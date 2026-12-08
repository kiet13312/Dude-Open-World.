extends CharacterBody3D

@export var move_speed: float = 6.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var current_vehicle: CharacterBody3D
@onready var camera_pivot: Node3D = $CameraPivot
@onready var body_visual: MeshInstance3D = $BodyVisual
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(35))
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
    if Input.is_action_just_pressed("game_interact"):
        _toggle_vehicle()

    var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if current_vehicle != null:
        current_vehicle.call("drive", input_dir, delta)
        global_position = current_vehicle.global_position + Vector3(0, 1.15, 0)
        rotation.y = current_vehicle.rotation.y
        return

    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("game_jump") and is_on_floor():
        velocity.y = jump_velocity

    var forward := -global_transform.basis.z
    var right := global_transform.basis.x
    var direction := (right * input_dir.x + forward * -input_dir.y).normalized()
    if direction.length() > 0.01:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
    move_and_slide()

func _toggle_vehicle() -> void:
    if current_vehicle != null:
        global_position = current_vehicle.global_position + current_vehicle.global_transform.basis.x * 2.0 + Vector3.UP
        current_vehicle = null
        body_visual.visible = true
        collision_shape.set_deferred("disabled", false)
        return

    var nearest: Node3D
    var nearest_distance := 4.5
    for candidate in get_tree().get_nodes_in_group("drivable_vehicle"):
        var distance := global_position.distance_to(candidate.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = candidate
    if nearest != null:
        current_vehicle = nearest as CharacterBody3D
        body_visual.visible = false
        collision_shape.set_deferred("disabled", true)
        velocity = Vector3.ZERO
