extends Node

const is_fmod_backend: bool = false

@export var master_bus_name: String = "Master"
@export var music_bus_name: String = "Music"
@export var sfx_bus_name: String = "SFX"

# Reproductores 2D / Música
@export var music_menu_player: AudioStreamPlayer
@export var hover_player: AudioStreamPlayer
@export var accept_player: AudioStreamPlayer
@export var back_player: AudioStreamPlayer

# Reproductores de ambiente (puedes usar AudioStreamPlayer o AudioStreamPlayer3D)
@export var ambiente_lluvia_player: Node
@export var ambiente_interior_player: Node

# Parámetros globales replicados
@export_range(0.0, 3.0, 1.0) var tormenta: float = 0.0
@export_range(0.0, 1.0, 1.0) var cobertura: float = 0.0

var _pause_tween: Tween


func init_backend() -> void:
	_ensure_bus(music_bus_name, master_bus_name)
	_ensure_bus(sfx_bus_name, master_bus_name)


func _ensure_bus(bus_name: String, parent_bus: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		var parent_idx := AudioServer.get_bus_index(parent_bus)
		if parent_idx != -1:
			AudioServer.set_bus_send(idx, parent_bus)


# --- Emisores genéricos 2D y 3D ---
func play_emitter3D(emitter: Node) -> void:
	if emitter == null:
		return
	if emitter.has_method("play_3d"):
		emitter.play_3d()
	elif emitter.has_method("play"):
		emitter.play()


func stop_emitter3D(emitter: Node) -> void:
	if emitter == null:
		return
	if emitter.has_method("stop_3d"):
		emitter.stop_3d()
	elif emitter.has_method("stop"):
		emitter.stop()


func play_emitter2D(emitter: Node) -> void:
	if emitter == null:
		return
	if emitter.has_method("play_2d"):
		emitter.play_2d()
	elif emitter.has_method("play"):
		emitter.play()


func stop_emitter2D(emitter: Node) -> void:
	if emitter == null:
		return
	if emitter.has_method("stop_2d"):
		emitter.stop_2d()
	elif emitter.has_method("stop"):
		emitter.stop()


# --- Eventos 2D ---
func play_hover() -> void:
	if hover_player and hover_player.stream:
		hover_player.play()


func play_click(sound_type: String = "accept") -> void:
	if sound_type == "back":
		play_back()
	else:
		play_accept()


func play_accept() -> void:
	if accept_player and accept_player.stream:
		accept_player.play()


func play_back() -> void:
	if back_player and back_player.stream:
		back_player.play()


func play_music_menu() -> void:
	if music_menu_player and music_menu_player.stream and not music_menu_player.playing:
		music_menu_player.play()


func stop_music_menu() -> void:
	if music_menu_player and music_menu_player.playing:
		music_menu_player.stop()


# --- Eventos 3D / Ambiente ---
func play_ambiente() -> void:
	if ambiente_lluvia_player and ambiente_lluvia_player.has_method("play"):
		ambiente_lluvia_player.play()
	if ambiente_interior_player and ambiente_interior_player.has_method("play"):
		ambiente_interior_player.play()
	_apply_ambiente_parameters()


func stop_ambiente() -> void:
	if ambiente_lluvia_player and ambiente_lluvia_player.has_method("stop"):
		ambiente_lluvia_player.stop()
	if ambiente_interior_player and ambiente_interior_player.has_method("stop"):
		ambiente_interior_player.stop()


# --- Snapshots ---
func play_pause_snapshot() -> void:
	var music_idx := AudioServer.get_bus_index(music_bus_name)
	if music_idx != -1:
		if _pause_tween and _pause_tween.is_valid():
			_pause_tween.kill()
		_pause_tween = create_tween()
		_pause_tween.tween_method(
			func(db: float): AudioServer.set_bus_volume_db(music_idx, db),
			AudioServer.get_bus_volume_db(music_idx),
			-12.0,
			0.25
		)


func stop_pause_snapshot() -> void:
	var music_idx := AudioServer.get_bus_index(music_bus_name)
	if music_idx != -1:
		if _pause_tween and _pause_tween.is_valid():
			_pause_tween.kill()
		_pause_tween = create_tween()
		_pause_tween.tween_method(
			func(db: float): AudioServer.set_bus_volume_db(music_idx, db),
			AudioServer.get_bus_volume_db(music_idx),
			0.0,
			0.25
		)


# --- Parámetros globales ---
func set_global_tormenta(new_value: float) -> void:
	tormenta = clampf(new_value, 0.0, 3.0)
	_apply_ambiente_parameters()


func set_global_cobertura(new_value: float) -> void:
	cobertura = clampf(new_value, 0.0, 1.0)
	_apply_ambiente_parameters()


func _apply_ambiente_parameters() -> void:
	if ambiente_lluvia_player and "volume_db" in ambiente_lluvia_player:
		var rain_db := remap(tormenta, 0.0, 3.0, -24.0, 0.0)
		if cobertura > 0.5:
			rain_db -= 8.0
		ambiente_lluvia_player.volume_db = rain_db

	if ambiente_interior_player and "volume_db" in ambiente_interior_player:
		ambiente_interior_player.volume_db = -4.0 if cobertura > 0.5 else -18.0


# --- Buses y volumen ---
func set_master_volume(new_value: float) -> void:
	_set_bus_volume_from_slider(master_bus_name, new_value)


func set_music_volume(new_value: float) -> void:
	_set_bus_volume_from_slider(music_bus_name, new_value)


func set_sfx_volume(new_value: float) -> void:
	_set_bus_volume_from_slider(sfx_bus_name, new_value)


func _set_bus_volume_from_slider(bus_name: String, slider_value: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	if slider_value <= 0.0:
		AudioServer.set_bus_volume_db(idx, -80.0)
		return
	var db := remap(slider_value, 0.0, 100.0, -40.0, 0.0)
	AudioServer.set_bus_volume_db(idx, db)


func set_mute(toggled_on: bool) -> void:
	var idx := AudioServer.get_bus_index(master_bus_name)
	if idx != -1:
		AudioServer.set_bus_mute(idx, toggled_on)
