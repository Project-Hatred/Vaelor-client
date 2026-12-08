extends Control

@onready var username_input: LineEdit = $Username
@onready var password_input: LineEdit = $Password

func _on_play_button_pressed() -> void:
	var _username: String = username_input.text
	var _password: String = password_input.text

	var _data = await ApiClient.login(_username, _password)
	if _data.has("error"):
		return push_error("Не могу зайти!")

	get_tree().change_scene_to_file("res://main.tscn")
