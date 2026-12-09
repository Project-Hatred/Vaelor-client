extends CharacterBody3D
## Контроллер персонажа: WASD относительно камеры, прыжок, разгон/торможение.

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var ground_acceleration: float = 14.0
@export var air_acceleration: float = 3.0
@export var turn_speed: float = 12.0

@onready var _pivot: Node3D = $CameraPivot
@onready var _mesh: MeshInstance3D = $MeshInstance3D

@onready var input = Vector2.ZERO
@onready var wants_jump = false

func _is_text_input_focused() -> bool:
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit


func _physics_process(delta: float) -> void:
	# Гравитация — только когда персонаж не стоит на земле.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if not _is_text_input_focused():
		wants_jump = Input.is_action_just_pressed("jump")
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	if wants_jump and is_on_floor():
		velocity.y = jump_velocity

	# Считаем направление движения относительно камеры, но только по горизонтали.
	var cam_basis := _pivot.global_basis
	var forward := Vector3(-cam_basis.z.x, 0.0, -cam_basis.z.z).normalized()
	var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
	var direction: Vector3 = right * input.x + forward * -input.y
	if direction.length() > 1.0:
		direction = direction.normalized()

	# Разгон/торможение: на земле резче, в воздухе плавнее.
	var accel := ground_acceleration if is_on_floor() else air_acceleration
	var weight := clampf(accel * delta, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, direction.x * speed, weight)
	velocity.z = lerpf(velocity.z, direction.z * speed, weight)

	# Поворот самой модельки по направлению движения.
	if direction.length() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		_mesh.rotation.y = lerp_angle(_mesh.rotation.y, target_yaw, turn_speed * delta)

	move_and_slide()

	var data = {
		"type": "position_update",
		"x": global_position.x,
		"y": global_position.y,
		"z": global_position.z,
		"is_on_floor": is_on_floor()
	}
	if Engine.get_physics_frames() % 3 == 0:
		Network.send(data)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var camera = get_viewport().get_camera_3d()
		if not camera:
			return

		var mouse_pos = event.position
		var ray_origin = camera.project_ray_origin(mouse_pos)
		var ray_end = ray_origin + camera.project_ray_normal(mouse_pos) * 10.0

		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
		query.collision_mask = 2

		var result = space_state.intersect_ray(query)

		if result:
			var target = result.collider
			var obj_id = ""
			while target:
				if target.has_meta("object_id"):
					obj_id = target.get_meta("object_id")
					break
				target = target.get_parent()

			if obj_id != "":
				var obj_center = target.global_position
				var dist_to_player = global_position.distance_to(obj_center)

				if dist_to_player <= 5.0:
					Network.send({
						"type": "interact_request",
						"object_id": obj_id
					})
				else:
					print("Слишком далеко: ", dist_to_player)
