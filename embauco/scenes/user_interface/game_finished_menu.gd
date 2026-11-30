extends Control

@export var tittle_label: Label
@export var main_menu_scene: PackedScene

signal retry_requested

func _ready() -> void:
	for child in $Buttons.find_children("*", "BaseButton", true, false):
		if child is BaseButton:
			child.mouse_entered.connect(_on_button_hover)
			child.focus_entered.connect(_on_button_hover)

func _on_button_hover() -> void:
	SoundManager.play_hover()

func set_tittle(text: String) -> void:
	tittle_label.text = text

func _on_exit_button_pressed() -> void:
	# TODO Añadir confirmación
	SoundManager.stop_ambiente()
	SoundManager.stop_pause_snapshot()
	SoundManager.play_click()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var target := main_menu_scene if main_menu_scene != null else load("uid://lblen380snyu") as PackedScene
	if target != null:
		get_tree().call_deferred("change_scene_to_packed", target)

func _on_retry_button_pressed() -> void:
	SoundManager.play_click()
	SoundManager.stop_music_menu()
	get_tree().paused = false
	visible = false
	retry_requested.emit()
