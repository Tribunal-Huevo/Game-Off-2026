extends Control

@export var settings_menu: Node

var _locked_by_game_finished: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child in $Buttons.find_children("*", "BaseButton", true, false):
		if child is BaseButton:
			child.mouse_entered.connect(_on_button_hover)
			child.focus_entered.connect(_on_button_hover)

func _unhandled_key_input(event: InputEvent) -> void:
	if _locked_by_game_finished:
		return
	if event.is_action_pressed("esc"):
		if get_tree().paused:
			_resume()
		else:
			_pause()

func _on_button_hover() -> void:
	SoundManager.play_hover()

func _pause() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SoundManager.play_pause_snapshot()

func _resume() -> void:
	visible = false
	get_tree().paused = false
	SoundManager.play_back()
	SoundManager.stop_pause_snapshot()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_settings_button_pressed() -> void:
	SoundManager.play_click()
	if settings_menu != null and settings_menu is CanvasItem:
		(settings_menu as CanvasItem).visible = true

func _on_resume_button_pressed() -> void:
	_resume()

func _on_exit_button_pressed() -> void:
	SoundManager.stop_ambiente()
	SoundManager.stop_pause_snapshot()
	SoundManager.play_click()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_packed(load("uid://lblen380snyu"))


func reset_pause_menu() -> void:
	_locked_by_game_finished = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	get_tree().paused = false
	if settings_menu != null and is_instance_valid(settings_menu) and settings_menu is CanvasItem:
		(settings_menu as CanvasItem).visible = false
	SoundManager.stop_pause_snapshot()

func _on_game_manager_game_reset() -> void:
	reset_pause_menu()

func set_game_finished_locked(locked: bool) -> void:
	_locked_by_game_finished = locked
	if locked:
		visible = false
		if settings_menu != null and is_instance_valid(settings_menu) and settings_menu is CanvasItem:
			(settings_menu as CanvasItem).visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
	else:
		process_mode = Node.PROCESS_MODE_ALWAYS
