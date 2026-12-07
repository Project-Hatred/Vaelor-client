extends Control

@onready var username_input: LineEdit = $LineEdit

var username: String = ""

func _on_play_button_pressed() -> void:
	username = username_input.text

	var _data = await ApiClient.login(username, "1")
	if _data.has("error"):
		return push_error("Не могу зайти!")

	get_tree().change_scene_to_file("res://main.tscn")
