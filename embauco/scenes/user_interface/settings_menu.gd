extends Control

@export var masterValueLabel: Label
@export var musicValueLabel: Label
@export var sfxValueLabel: Label

@export var masterSlider: HSlider
@export var musicSlider: HSlider
@export var sfxSlider: HSlider
@export var muteCheckBox: CheckBox
@export var fullScreenCheckBox: CheckBox
@export var resolutionOption: OptionButton

var current_settings: SettingsData

func _ready() -> void:
	# Cargar los datos al iniciar la escena
	current_settings = SaveLoadSystem.load_settings()
	apply_settings_to_ui()

# Aplica los valores leídos del archivo a los elementos visuales y al juego
func apply_settings_to_ui() -> void:
	# Sliders y etiquetas
	masterSlider.value = current_settings.master_volume
	musicSlider.value = current_settings.music_volume
	sfxSlider.value = current_settings.sfx_volume
	
	masterValueLabel.text = str(int(current_settings.master_volume))
	musicValueLabel.text = str(int(current_settings.music_volume))
	sfxValueLabel.text = str(int(current_settings.sfx_volume))
	
	# Checkboxes y opciones
	muteCheckBox.button_pressed = current_settings.is_muted
	fullScreenCheckBox.button_pressed = current_settings.is_fullscreen
	resolutionOption.selected = current_settings.resolution_index
	
	# Aplicar cambios reales al motor
	SoundManager.set_mute(current_settings.is_muted)
	SoundManager.set_master_volume(current_settings.master_volume)
	SoundManager.set_music_volume(current_settings.music_volume)
	SoundManager.set_sfx_volume(current_settings.sfx_volume)
	
	var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if current_settings.is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)

# Alterna entre fullscreen o window
func toggle_fullscreen():
	var mode := DisplayServer.window_get_mode()
	var is_window: bool = mode != DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_window else DisplayServer.WINDOW_MODE_WINDOWED)

# Para poder hacer toggle fullscreen con F11
#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("Fullscreen"):
		#toggle_fullscreen()

# --- Señales de los controles ---
func _on_mute_check_box_toggled(toggled_on: bool) -> void:
	current_settings.is_muted = toggled_on
	SoundManager.set_mute(toggled_on)
	#SoundManager.play_click()

func _on_master_slider_value_changed(value: float) -> void:
	current_settings.master_volume = value
	SoundManager.set_master_volume(value)
	masterValueLabel.set_text(str(int(value)))

func _on_music_slider_value_changed(value: float) -> void:
	current_settings.music_volume = value
	SoundManager.set_music_volume(value)
	musicValueLabel.set_text(str(int(value)))

func _on_sfx_slider_value_changed(value: float) -> void:
	current_settings.sfx_volume = value
	SoundManager.set_sfx_volume(value)
	sfxValueLabel.set_text(str(int(value)))

func _on_full_screen_check_box_toggled(toggled_on: bool) -> void:
	current_settings.is_fullscreen = toggled_on
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if toggled_on else DisplayServer.WINDOW_MODE_WINDOWED)
	#SoundManager.play_click()

func _on_resolution_option_item_selected(index: int) -> void:
	current_settings.resolution_index = index
	match index:
		0: DisplayServer.window_set_size(Vector2i(1920, 1080))
		1: DisplayServer.window_set_size(Vector2i(1600, 900))
		2: DisplayServer.window_set_size(Vector2i(1280, 720))
	#SoundManager.play_click()

func _on_back_button_pressed() -> void:
	# Cargar los datos guardados
	visible = false
	SoundManager.play_back()

func _on_save_button_pressed() -> void:
	SaveLoadSystem.save_settings(current_settings)
	SoundManager.play_click()

# Hovers
func _on_button_hover() -> void:
	SoundManager.play_hover()
	
func _on_back_button_mouse_entered() -> void:
	_on_button_hover()

func _on_save_button_mouse_entered() -> void:
	_on_button_hover()
