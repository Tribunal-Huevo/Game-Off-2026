extends Control

@onready var play_button: Button = $Buttons/PlayButton
const BASEMENT = preload("uid://o2xwd4a126ke")


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_node(BASEMENT.instantiate())


func _on_settings_button_pressed() -> void:
	pass # TODO Llamada al menú de settings


func _on_exit_button_pressed() -> void:
	get_tree().quit()
