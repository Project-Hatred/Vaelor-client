extends CanvasLayer

@onready var label = $MarginContainer/VBoxContainer/Label

func show_text(text: String):
	label.text = text
	label.visible = true
