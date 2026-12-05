extends Node3D

var target_position: Vector3 = Vector3.ZERO
var interpolation_speed: float = 30.0

func _process(delta: float) -> void:
	global_position = global_position.lerp(target_position, interpolation_speed * delta)

func set_target(pos: Vector3) -> void:
	target_position = pos
