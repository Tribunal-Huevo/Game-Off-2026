extends Control


func _pause():
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _resume():
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		_pause()


func _on_settings_button_pressed() -> void:
	pass # TODO Añadir settings


func _on_resume_button_pressed() -> void:
	_resume()


func _on_exit_button_pressed() -> void:
	# TODO añadir diálogo de confirmación
	get_tree().paused = false
	get_tree().change_scene_to_file("res://source/user_interface/start_menu.tscn")
