extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $CanvasLayer

var remote_players = {}

func _ready() -> void:
	Net.assigned.connect(_is_assigned)
	Net.player_update.connect(_handle_remote_player)

#худ с id игрока на сервере
func _is_assigned(id: String):
	hud.show_text("Player: %s" % id)

func _handle_remote_player(data: Dictionary):
	if not data.has("player_id"):
		return
	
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
			var remote_scene = preload("res://assets/remote_player.tscn")
			var remote_instance = remote_scene.instantiate()
			remote_instance.name = pid
			add_child(remote_instance)
			remote_players[pid] = remote_instance
		
		# Обновляем позицию
		var target_pos = Vector3(data.x, data.y, data.z)
		remote_players[pid].global_position = target_pos


#func _process(delta: float) -> void:
#	pass
