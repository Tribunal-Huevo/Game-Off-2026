extends Node

# Buses de audio
@export var master_bus_name: String = "Master"
@export var music_bus_name: String = "Music"
@export var sfx_bus_name: String = "SFX"
@export var ambiente_bus_name: String = "SFX_Ambient"
@export var crujidos_bus_name: String = "Ambient_Crujidos"
@export var sfx_gameplay_bus_name: String = "SFX_Gameplay"
@export var sfx_ui_bus_name: String = "SFX_UI"
@export var sfx_ui_gameplay_bus_name: String = "SFX_UI_Gameplay"


# Reproductores 2D / Música
@export var music_menu_player: AudioStreamPlayer
@export var hover_player: AudioStreamPlayer
@export var accept_player: AudioStreamPlayer
@export var back_player: AudioStreamPlayer

# Reproductores de ambiente (puedes usar AudioStreamPlayer o AudioStreamPlayer3D)
@export var ambiente_lluvia_player: Node
@export var ambiente_crujidos_player: AudioStreamPlayer
@export var ambiente_stingers_player: AudioStreamPlayer

@export var min_crujido_delay: float = 4.0
@export var max_crujido_delay: float = 12.0
@export var crujido_pan_range: float = 0.65
@export var crujido_base_db: float = 0.0
@export var crujido_db_jitter: float = 2.5

@export var min_stinger_delay: float = 8.0
@export var max_stinger_delay: float = 22.0

var _ambiente_activo: bool = false
var _crujidos_loop_id: int = 0
var _stingers_loop_id: int = 0

# Parámetros globales replicados
@export_range(0.0, 3.0, 1.0) var tormenta: float = 2.0
@export_range(0.0, 1.0, 1.0) var cobertura: float = 0.0

# Snapshot
@export var pause_ambiente_db: float = -4.0
@export var pause_lowpass_hz: float = 528.0
@export var normal_lowpass_hz: float = 20500.0

var _saved_ambiente_db: float = 0.0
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
	_ambiente_activo = true
	_crujidos_loop_id += 1
	_stingers_loop_id += 1

	if ambiente_lluvia_player and ambiente_lluvia_player.has_method("play"):
		ambiente_lluvia_player.play()

	_loop_crujidos(_crujidos_loop_id)
	_loop_stingers(_stingers_loop_id)
	_apply_ambiente_parameters()


func stop_ambiente() -> void:
	_ambiente_activo = false
	_crujidos_loop_id += 1
	_stingers_loop_id += 1

	if ambiente_lluvia_player and ambiente_lluvia_player.has_method("stop"):
		ambiente_lluvia_player.stop()
	if ambiente_crujidos_player and ambiente_crujidos_player.playing:
		ambiente_crujidos_player.stop()
	if ambiente_stingers_player and ambiente_stingers_player.playing:
		ambiente_stingers_player.stop()

func _get_crujidos_panner() -> AudioEffectPanner:
	var bus_idx := AudioServer.get_bus_index(crujidos_bus_name)
	if bus_idx == -1:
		return null
	for i in range(AudioServer.get_bus_effect_count(bus_idx)):
		var fx := AudioServer.get_bus_effect(bus_idx, i)
		if fx is AudioEffectPanner:
			return fx as AudioEffectPanner
	return null


func _loop_crujidos(loop_id: int) -> void:
	while _ambiente_activo and loop_id == _crujidos_loop_id and is_inside_tree():
		var wait_time := randf_range(min_crujido_delay, max_crujido_delay)
		await get_tree().create_timer(wait_time).timeout
		if not _ambiente_activo or loop_id != _crujidos_loop_id or not is_inside_tree():
			return

		if ambiente_crujidos_player and ambiente_crujidos_player.stream:
			var panner := _get_crujidos_panner()
			if panner:
				panner.pan = randf_range(-crujido_pan_range, crujido_pan_range)
			ambiente_crujidos_player.play()


func _loop_stingers(loop_id: int) -> void:
	while _ambiente_activo and loop_id == _stingers_loop_id and is_inside_tree():
		var wait_time := randf_range(min_stinger_delay, max_stinger_delay)
		await get_tree().create_timer(wait_time).timeout
		if not _ambiente_activo or loop_id != _stingers_loop_id or not is_inside_tree():
			return

		if ambiente_stingers_player and ambiente_stingers_player.stream:
			ambiente_stingers_player.play()

# --- Snapshots ---
# Crea y/o devuelve un pasabaja para el Snapshot de Pausa
func _get_pause_lowpass(bus_idx: int) -> AudioEffectLowPassFilter:
	for i in range(AudioServer.get_bus_effect_count(bus_idx)):
		var fx := AudioServer.get_bus_effect(bus_idx, i)
		if fx is AudioEffectLowPassFilter:
			return fx as AudioEffectLowPassFilter
	return null


func _tween_pause(bus_idx: int, target_db: float, target_hz: float) -> void:
	if _pause_tween and _pause_tween.is_valid():
		_pause_tween.kill()

	_pause_tween = create_tween().set_parallel(true)
	_pause_tween.tween_method(
		func(db: float): AudioServer.set_bus_volume_db(bus_idx, db),
		AudioServer.get_bus_volume_db(bus_idx),
		target_db,
		0.25
	)

	var lp := _get_pause_lowpass(bus_idx)
	if lp:
		# tween_method: llama repetidamente a una función
		_pause_tween.tween_method(
			func(hz: float): lp.cutoff_hz = hz, # 1. Qué hacer en cada paso
			lp.cutoff_hz,						# 2. Valor inicial
			target_hz,							# 3. Valor final
			0.25								# 4. Duración en segundos
		)

func play_pause_snapshot() -> void:
	var bus_idx := AudioServer.get_bus_index(ambiente_bus_name)
	if bus_idx == -1:
		return
	_saved_ambiente_db = AudioServer.get_bus_volume_db(bus_idx)
	_tween_pause(bus_idx, pause_ambiente_db, pause_lowpass_hz)


func stop_pause_snapshot() -> void:
	var bus_idx := AudioServer.get_bus_index(ambiente_bus_name)
	if bus_idx == -1:
		return
	_tween_pause(bus_idx, _saved_ambiente_db, normal_lowpass_hz)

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

	if ambiente_crujidos_player and "volume_db" in ambiente_crujidos_player:
		ambiente_crujidos_player.volume_db = -4.0 if cobertura > 0.5 else -18.0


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
