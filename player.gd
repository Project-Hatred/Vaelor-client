extends CharacterBody3D
## Контроллер персонажа: WASD относительно камеры, прыжок, разгон/торможение.

@export var speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var ground_acceleration: float = 14.0
@export var air_acceleration: float = 3.0
@export var turn_speed: float = 12.0

@onready var _pivot: Node3D = $CameraPivot
@onready var _mesh: MeshInstance3D = $MeshInstance3D

var websocket: WebSocketPeer
var connected = false
var my_player_id: String = ""
const HudScene = preload("res://hud.tscn")
var hud: CanvasLayer 
var remote_players = {}

func _ready():
	websocket = WebSocketPeer.new()
	websocket.connect_to_url("ws://localhost:8080/ws")
	
	hud = HudScene.instantiate()
	add_child(hud)
	
func _process(delta):
	websocket.poll()
	
	var state = websocket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not connected:
			connected = true
			print("Подключено к серверу")
		
		while websocket.get_available_packet_count() > 0:
			var packet = websocket.get_packet()
			var data = JSON.parse_string(packet.get_string_from_utf8())
			
			if data.get("type") == "assign_id":
				my_player_id = data.player_id
				hud.show_text("Player: " + str(data.player_id))
				continue
			
			if data.get("player_id") != my_player_id:
				_handle_remote_player(data)
	
	elif state == WebSocketPeer.STATE_CLOSED:
		if connected:
			print("Соединение закрыто")
			connected = false

func _handle_remote_player(data: Dictionary):
	var pid = data.player_id
	var msg_type = data.get("type")
	
	if msg_type == "player_left":
		if remote_players.has(pid):
			remote_players[pid].queue_free()
			remote_players.erase(pid)
		return
	
	if msg_type == "position_update":
		if not remote_players.has(pid):
			# Спавним нового игрока, если его еще нет
			var remote_scene = preload("res://remote_player.tscn")
			var remote_instance = remote_scene.instantiate()
			remote_instance.name = pid
			add_child(remote_instance)
			remote_players[pid] = remote_instance
		
		# Обновляем позицию
		var target_pos = Vector3(data.x, data.y, data.z)
		remote_players[pid].global_transform.origin = target_pos


func _physics_process(delta: float) -> void:
	# Гравитация — только когда персонаж не стоит на земле.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Прыжок.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Ввод: x = влево/вправо, y = вперёд(-1)/назад(+1).
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	# Считаем направление движения относительно камеры, но только по горизонтали.
	var cam_basis := _pivot.global_basis
	var forward := Vector3(-cam_basis.z.x, 0.0, -cam_basis.z.z).normalized()
	var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
	var direction := right * input.x + forward * -input.y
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
	
	if connected:
		var data = {
			"type": "position_update",
			"x": global_transform.origin.x,
			"y": global_transform.origin.y,
			"z": global_transform.origin.z,
			"is_on_floor": is_on_floor()
		}
		websocket.send_text(JSON.stringify(data))
