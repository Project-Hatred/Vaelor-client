extends Node

# Сигналы ну так хочется мне
signal assigned(id: String)
signal player_update(payload: Dictionary)

var self_id: String = ""

var _websocket: WebSocketPeer
var _connected: bool = false

func _ready() -> void:
	_websocket = WebSocketPeer.new()
	_websocket.connect_to_url("ws://localhost:8080/ws")

func _process(_delta: float) -> void:
	_websocket.poll()

	var _state = _websocket.get_ready_state()
	if _state == WebSocketPeer.STATE_OPEN:
		if not _connected:
			_connected = true
			print("Подключено к серверу")

		while _websocket.get_available_packet_count() > 0:
			#TODO: Сделать реконект
			var _packet = _websocket.get_packet()
			var _data = JSON.parse_string(_packet.get_string_from_utf8())
			if typeof(_data) != TYPE_DICTIONARY:
				continue

			if _data.get("type") == "assign_id":
				self_id = str(_data.player_id)
				assigned.emit(self_id)
				continue

			if _data.get("type") == "npc_spawn":
				var _npc_data = _data.get("npc")
				var npc := {"type": "position_update", "x": _npc_data.x, "y": _npc_data.y, "z": _npc_data.z, "player_id": _npc_data.npc_id}
				player_update.emit(npc)

			if _data.get("type") == "npc_move":
				var _npc_data = _data.get("npc")
				var npc := {"type": "position_update", "x": _npc_data.x, "y": _npc_data.y, "z": _npc_data.z, "player_id": _npc_data.npc_id}
				player_update.emit(npc)

			if _data.get("player_id") != self_id:
				player_update.emit(_data)

	elif _state == WebSocketPeer.STATE_CLOSED:
		if _connected:
			print("Соединение закрыто")
			_connected = false

func is_online() -> bool:
	return _connected

func send(message: Dictionary) -> void:
	if not _connected:
		return
	_websocket.send_text(JSON.stringify(message))
