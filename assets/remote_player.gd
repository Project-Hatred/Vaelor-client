extends Node3D

var target_position: Vector3 = Vector3.ZERO
var interpolation_speed: float = 30.0

func _process(delta: float) -> void:
	global_position = global_position.lerp(target_position, clamp(interpolation_speed * delta, 0.0, 1.0))

func set_target(pos: Vector3) -> void:
	target_position = pos

func teleport_to(pos: Vector3) -> void:
	global_position = pos
	target_position = pos
