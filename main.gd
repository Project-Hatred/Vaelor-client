extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $CanvasLayer

func _ready() -> void:
	player.is_assigned.connect(hud.show_text)

#func _process(delta: float) -> void:
#	pass
