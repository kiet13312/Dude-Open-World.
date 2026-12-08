extends CharacterBody3D

@export var walk_speed: float = 1.7
@export var wander_radius: float = 12.0
var home_position: Vector3
var target_position: Vector3
var wait_time := 0.0

func _ready() -> void:
    home_position = global_position
    _pick_target()

func _pick_target() -> void:
    target_position = home_position + Vector3(randf_range(-wander_radius, wander_radius), 0, randf_range(-wander_radius, wander_radius))

func _physics_process(delta: float) -> void:
    wait_time -= delta
    var offset := target_position - global_position
    offset.y = 0
    if offset.length() < 0.8:
        if wait_time <= 0.0:
            wait_time = randf_range(0.8, 2.5)
            _pick_target()
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * delta * 3.0)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * delta * 3.0)
    else:
        var direction := offset.normalized()
        velocity.x = direction.x * walk_speed
        velocity.z = direction.z * walk_speed
        look_at(global_position + direction, Vector3.UP)
    if not is_on_floor():
        velocity.y -= 9.8 * delta
    move_and_slide()
