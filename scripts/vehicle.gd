extends CharacterBody3D

@export var acceleration: float = 18.0
@export var max_speed: float = 18.0
@export var turn_speed: float = 2.2
var driver: Node3D

func drive(input_dir: Vector2, delta: float) -> void:
    var throttle := -input_dir.y
    var steer := input_dir.x
    var forward := -global_transform.basis.z
    var speed := Vector2(velocity.x, velocity.z).length()
    if absf(throttle) > 0.05:
        velocity.x = move_toward(velocity.x, forward.x * throttle * max_speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, forward.z * throttle * max_speed, acceleration * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * 0.55 * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * 0.55 * delta)
    if speed > 0.5:
        rotate_y(-steer * turn_speed * delta * signf(throttle if absf(throttle) > 0.05 else 1.0))
    velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    move_and_slide()
