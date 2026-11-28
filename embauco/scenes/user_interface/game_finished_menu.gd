extends Control

@export var settings_menu: Node

func _ready() -> void:
	# Recorre todos los botones hijos de $Buttons y les conecta el hover automáticamente
	for child in $Buttons.find_children("*", "BaseButton", true, false):
		if child is BaseButton:
			child.mouse_entered.connect(_on_button_hover)
			child.focus_entered.connect(_on_button_hover)

func _on_button_hover() -> void:
	SoundManager.play_hover()


func _on_exit_button_pressed() -> void:
	# TODO añadir diálogo de confirmación
	SoundManager.stop_ambiente()
	SoundManager.stop_pause_snapshot()
	SoundManager.play_click()
	get_tree().paused = false
	get_tree().change_scene_to_packed(load("uid://lblen380snyu"))
