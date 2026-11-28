extends Control

@export var tittle_label: Label

func _ready() -> void:
	# Recorre todos los botones hijos de $Buttons y les conecta el hover automáticamente
	for child in $Buttons.find_children("*", "BaseButton", true, false):
		if child is BaseButton:
			child.mouse_entered.connect(_on_button_hover)
			child.focus_entered.connect(_on_button_hover)

func _on_button_hover() -> void:
	SoundManager.play_hover()

func set_tittle(text : String) -> void:
	tittle_label.text = text

func _on_exit_button_pressed() -> void:
	# TODO añadir diálogo de confirmación
	SoundManager.stop_ambiente()
	SoundManager.stop_pause_snapshot()
	SoundManager.play_click()
	get_tree().paused = false
	get_tree().change_scene_to_packed(load("uid://lblen380snyu"))


func _on_retry_button_pressed() -> void:
	SoundManager.play_click()
	SoundManager.stop_music_menu()
	# Recargar de nuevo la escena actual
	get_tree().reload_current_scene()
