extends Control

@onready var username_input: LineEdit = $Username
@onready var password_input: LineEdit = $Password


var username: String = ""
var password: String = ""

func _on_play_button_pressed() -> void:
	username = username_input.text
	password = password_input.text

	var _data = await ApiClient.login(username, password)
	if _data.has("error"):
		return push_error("Не могу зайти!")

	get_tree().change_scene_to_file("res://main.tscn")
