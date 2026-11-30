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


func _pause():
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SoundManager.play_pause_snapshot()


func _resume():
	visible = false
	get_tree().paused = false
	SoundManager.play_back()
	SoundManager.stop_pause_snapshot()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		if get_tree().paused == true:
			_resume()
		else:
			_pause()


func _on_settings_button_pressed() -> void:
	SoundManager.play_click()
	settings_menu.visible = true


func _on_resume_button_pressed() -> void:
	_resume()


func _on_exit_button_pressed() -> void:
	# TODO añadir diálogo de confirmación
	SoundManager.stop_ambiente()
	SoundManager.stop_pause_snapshot()
	SoundManager.play_click()
	get_tree().paused = false
	get_tree().change_scene_to_packed(load("uid://lblen380snyu"))
