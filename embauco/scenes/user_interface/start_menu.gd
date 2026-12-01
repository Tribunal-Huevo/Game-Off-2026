extends Control

@onready var play_button: Button = $Buttons/PlayButton

@export var settings_menu: Node

const LOADING_SCREEN := preload("uid://dmj3w26hg57qc")

func _ready() -> void:
	SoundManager.play_music_menu()
	# Recorre todos los botones hijos de $Buttons y les conecta el hover automáticamente
	for child in $Buttons.find_children("*", "BaseButton", true, false):
		if child is BaseButton:
			child.mouse_entered.connect(_on_button_hover)
			child.focus_entered.connect(_on_button_hover)


func _on_button_hover() -> void:
	SoundManager.play_hover()


func _on_play_button_pressed() -> void:
	SoundManager.play_click()
	SoundManager.stop_music_menu()
	get_tree().change_scene_to_packed(LOADING_SCREEN)


func _on_settings_button_pressed() -> void:
	SoundManager.play_click()
	settings_menu.visible = true


func _on_exit_button_pressed() -> void:
	SoundManager.play_click()
	get_tree().quit()
