extends CanvasLayer

@onready var label = $MarginContainer/VBoxContainer/Label

@onready var chatlog: RichTextLabel = $RichTextLabel
@onready var chatinput: LineEdit = $LineEdit

func _ready() -> void:
	EventBus.chat_message.connect(chat_log)
	chatinput.text_submitted.connect(send_chat_msg)

func show_text(text: String):
	label.text = text
	label.visible = true

func chat_log(payload: Dictionary):
	chatlog.append_text("\n [%s] %s" % [payload.player_id, payload.text])

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and not chatinput.has_focus():
		chatinput.grab_focus()
		get_viewport().set_input_as_handled()

func send_chat_msg(msg: String) -> void:
	chatinput.release_focus()
	if msg.strip_edges().is_empty():
		chatinput.clear()
		return

	var _data = {"type": "chat_message", "player_id": ApiClient.token, "text": msg}
	chat_log(_data)
	Network.send(_data)
	chatinput.clear()
