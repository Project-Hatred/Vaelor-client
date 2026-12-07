extends Node

var self_id: String = ""

@export var ws_url: String = "ws://localhost:8080/ws"

var _websocket: WebSocketPeer
var _connected: bool = false

var _warned := {}

func _ready() -> void:
	_websocket = WebSocketPeer.new()

func connect_to_server() -> void:
	_websocket.connect_to_url(ws_url)

func _process(_delta: float) -> void:
	if not _websocket: return
	_websocket.poll()

	var _state = _websocket.get_ready_state()
	if _state == WebSocketPeer.STATE_OPEN:
		if not _connected:
			_connected = true
			print("Подключено к серверу")

		while _websocket.get_available_packet_count() > 0:
			#TODO: Сделать реконект
			var _data = JSON.parse_string(_websocket.get_packet().get_string_from_utf8())
			if typeof(_data) != TYPE_DICTIONARY: continue

			if _data.has("player_id") and _data.player_id == self_id: continue

			var _msg_type = _data.get("type", "")

			if _msg_type == "assign_id":
				self_id = str(_data.player_id)

			if not EventBus.has_signal(_msg_type):
				if not _warned.has(_msg_type):
					_warned[_msg_type] = true
					push_warning("неизвестный тип сообщения: %s" % _msg_type)
				continue

			EventBus.emit_signal(_msg_type, _data)

	elif _state == WebSocketPeer.STATE_CLOSED:
		if _connected:
			print("Соединение закрыто")
			_connected = false

func is_online() -> bool:
	return _connected

func send(message: Dictionary) -> void:
	if _connected:
		_websocket.send_text(JSON.stringify(message))
