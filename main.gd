extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $CanvasLayer

var remote_players = {}

func _ready() -> void:
	Network.connect_to_server()

	EventBus.assign_id.connect(_is_assigned)

	EventBus.player_joined.connect(_join_player)
	EventBus.player_left.connect(_left_player)
	EventBus.position_update.connect(_move_player)
	EventBus.interact_success.connect(_interact_success)

	EventBus.npc_spawn.connect(_npc_spawn)
	EventBus.npc_move.connect(_npc_move)

func _exit_tree() -> void:
	EventBus.assign_id.disconnect(_is_assigned)

	EventBus.player_joined.disconnect(_join_player)
	EventBus.player_left.disconnect(_left_player)
	EventBus.position_update.disconnect(_move_player)
	EventBus.interact_success.disconnect(_interact_success)

	EventBus.npc_spawn.disconnect(_npc_spawn)
	EventBus.npc_move.disconnect(_npc_move)

func _interact_success(payload: Dictionary):
	print(payload.message)

#худ с id игрока на сервере
func _is_assigned(payload: Dictionary):
	hud.show_text("Player: %s" % payload.player_id)

func _join_player(payload: Dictionary):
	var remote_scene = preload("res://assets/remote_player.tscn")
	var remote_instance = remote_scene.instantiate()
	remote_instance.name = payload.player_id
	add_child(remote_instance)
	remote_players[payload.player_id] = remote_instance

func _left_player(payload: Dictionary):
	if remote_players.has(payload.player_id):
		remote_players[payload.player_id].queue_free()
		remote_players.erase(payload.player_id)
	return

func _move_player(payload: Dictionary):
	if not remote_players.has(payload.player_id):
		_join_player(payload)
	remote_players[payload.player_id].set_target(Vector3(payload.x, payload.y, payload.z))

func _npc_spawn(payload: Dictionary):
	var npc = payload.get("npc")
	var remote_scene = preload("res://assets/remote_player.tscn")
	var remote_instance = remote_scene.instantiate()
	remote_instance.name = npc.npc_id
	add_child(remote_instance)
	remote_instance.global_position = Vector3(npc.x, npc.y, npc.z)

	remote_players[npc.npc_id] = remote_instance

func _npc_move(payload: Dictionary):
	var npc = payload.get("npc")
	if not remote_players.has(npc.npc_id):
		_npc_spawn(payload)

	remote_players[npc.npc_id].set_target(Vector3(npc.x, npc.y, npc.z))
