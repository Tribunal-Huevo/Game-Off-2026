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

@export_group("MusicMenu Fade & ADSR")
@export var music_fade_in: float = 1.5
@export var music_fade_out: float = 1.0
@export var music_adsr_enabled: bool = false
@export var music_attack: float = 1.2
@export var music_decay: float = 0.8
@export_range(0.0, 1.0, 0.01) var music_sustain: float = 0.85
@export var music_release: float = 1.0

@export_group("AmbienteLLuvia Fade & ADSR")
@export var lluvia_fade_in: float = 1.5
@export var lluvia_fade_out: float = 1.2
@export var lluvia_adsr_enabled: bool = false
@export var lluvia_attack: float = 1.0
@export var lluvia_decay: float = 1.0
@export_range(0.0, 1.0, 0.01) var lluvia_sustain: float = 0.9
@export var lluvia_release: float = 1.2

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

var _music_tween: Tween
var _lluvia_tween: Tween
var _lluvia_env_linear: float = 1.0

# Parámetros globales replicados
@export_range(0.0, 3.0, 1.0) var tormenta: float = 2.0
@export_range(0.0, 1.0, 1.0) var cobertura: float = 0.0

# Snapshot
@export var pause_ambiente_db: float = -4.0
@export var pause_lowpass_hz: float = 528.0
@export var cobertura_lowpass_hz: float = 1500.0
@export var normal_lowpass_hz: float = 20500.0

var _saved_ambiente_db: float = 0.0
var _saved_low_pass: float = 20500.0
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


func _kill_tween(t: Tween) -> void:
	if t and t.is_valid():
		t.kill()


func _min_db_floor() -> float:
	return -60.0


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


func play_music_menu(fade_in: float = -1.0) -> void:
	if music_menu_player == null or music_menu_player.stream == null:
		return

	_kill_tween(_music_tween)
	var dur_in := music_fade_in if fade_in < 0.0 else maxf(fade_in, 0.0)

	if not music_menu_player.playing:
		music_menu_player.volume_db = _min_db_floor()
		music_menu_player.play()

	var current_lin := db_to_linear(music_menu_player.volume_db)
	_music_tween = create_tween()

	if music_adsr_enabled:
		var atk := maxf(music_attack, 0.01)
		var dec := maxf(music_decay, 0.01)
		var sus_lin := clampf(music_sustain, 0.0001, 1.0)
		_music_tween.tween_method(
			func(v: float) -> void: music_menu_player.volume_db = linear_to_db(maxf(v, 0.0001)),
			current_lin,
			1.0,
			atk
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_music_tween.tween_method(
			func(v: float) -> void: music_menu_player.volume_db = linear_to_db(maxf(v, 0.0001)),
			1.0,
			sus_lin,
			dec
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		if dur_in <= 0.0:
			music_menu_player.volume_db = 0.0
			return
		_music_tween.tween_method(
			func(v: float) -> void: music_menu_player.volume_db = linear_to_db(maxf(v, 0.0001)),
			current_lin,
			1.0,
			dur_in
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func stop_music_menu(fade_out: float = -1.0) -> void:
	if music_menu_player == null:
		return

	_kill_tween(_music_tween)
	var dur_out := music_release if music_adsr_enabled else (music_fade_out if fade_out < 0.0 else maxf(fade_out, 0.0))

	if not music_menu_player.playing or dur_out <= 0.0:
		music_menu_player.stop()
		music_menu_player.volume_db = 0.0
		return

	var start_lin := db_to_linear(music_menu_player.volume_db)
	_music_tween = create_tween()
	_music_tween.tween_method(
		func(v: float) -> void: music_menu_player.volume_db = linear_to_db(maxf(v, 0.0001)),
		start_lin,
		0.0001,
		dur_out
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_music_tween.finished.connect(func() -> void:
		music_menu_player.stop()
		music_menu_player.volume_db = 0.0
	)


func fade_music_menu(target_linear: float, duration: float = 1.0, stop_when_zero: bool = false) -> void:
	if music_menu_player == null:
		return

	_kill_tween(_music_tween)
	var clamped_target := clampf(target_linear, 0.0, 1.0)

	if clamped_target > 0.0 and music_menu_player.stream and not music_menu_player.playing:
		music_menu_player.volume_db = _min_db_floor()
		music_menu_player.play()

	if duration <= 0.0:
		music_menu_player.volume_db = linear_to_db(maxf(clamped_target, 0.0001))
		if stop_when_zero and clamped_target <= 0.0:
			music_menu_player.stop()
		return

	var start_lin := db_to_linear(music_menu_player.volume_db)
	_music_tween = create_tween()
	_music_tween.tween_method(
		func(v: float) -> void: music_menu_player.volume_db = linear_to_db(maxf(v, 0.0001)),
		start_lin,
		maxf(clamped_target, 0.0001),
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if stop_when_zero and clamped_target <= 0.0:
		_music_tween.finished.connect(func() -> void:
			music_menu_player.stop()
		)


# --- Eventos 3D / Ambiente ---
func play_ambiente(fade_in: float = -1.0) -> void:
	_ambiente_activo = true
	_crujidos_loop_id += 1
	_stingers_loop_id += 1

	_start_lluvia_envelope(fade_in)
	_loop_crujidos(_crujidos_loop_id)
	_loop_stingers(_stingers_loop_id)
	_apply_ambiente_parameters()


func stop_ambiente(fade_out: float = -1.0) -> void:
	_ambiente_activo = false
	_crujidos_loop_id += 1
	_stingers_loop_id += 1

	_stop_lluvia_envelope(fade_out)

	if ambiente_crujidos_player and ambiente_crujidos_player.playing:
		ambiente_crujidos_player.stop()
	if ambiente_stingers_player and ambiente_stingers_player.playing:
		ambiente_stingers_player.stop()


func fade_ambiente_lluvia(target_linear: float, duration: float = 1.0, stop_when_zero: bool = false) -> void:
	if ambiente_lluvia_player == null:
		return

	_kill_tween(_lluvia_tween)
	var clamped_target := clampf(target_linear, 0.0, 1.0)

	if clamped_target > 0.0 and ambiente_lluvia_player.has_method("play"):
		var is_playing := bool(ambiente_lluvia_player.get("playing")) if "playing" in ambiente_lluvia_player else false
		if not is_playing:
			_lluvia_env_linear = 0.0001
			_apply_ambiente_parameters()
			ambiente_lluvia_player.play()

	if duration <= 0.0:
		_lluvia_env_linear = maxf(clamped_target, 0.0001)
		_apply_ambiente_parameters()
		if stop_when_zero and clamped_target <= 0.0 and ambiente_lluvia_player.has_method("stop"):
			ambiente_lluvia_player.stop()
		return

	_lluvia_tween = create_tween()
	_lluvia_tween.tween_method(
		func(v: float) -> void:
			_lluvia_env_linear = maxf(v, 0.0001)
			_apply_ambiente_parameters(),
		maxf(_lluvia_env_linear, 0.0001),
		maxf(clamped_target, 0.0001),
		duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if stop_when_zero and clamped_target <= 0.0:
		_lluvia_tween.finished.connect(func() -> void:
			if ambiente_lluvia_player and ambiente_lluvia_player.has_method("stop"):
				ambiente_lluvia_player.stop()
		)


func _start_lluvia_envelope(fade_in: float) -> void:
	if ambiente_lluvia_player == null:
		return

	_kill_tween(_lluvia_tween)
	var dur_in := lluvia_fade_in if fade_in < 0.0 else maxf(fade_in, 0.0)

	_lluvia_env_linear = 0.0001
	_apply_ambiente_parameters()
	if ambiente_lluvia_player.has_method("play"):
		ambiente_lluvia_player.play()

	_lluvia_tween = create_tween()
	if lluvia_adsr_enabled:
		var atk := maxf(lluvia_attack, 0.01)
		var dec := maxf(lluvia_decay, 0.01)
		var sus_lin := clampf(lluvia_sustain, 0.0001, 1.0)
		_lluvia_tween.tween_method(
			func(v: float) -> void:
				_lluvia_env_linear = maxf(v, 0.0001)
				_apply_ambiente_parameters(),
			0.0001,
			1.0,
			atk
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_lluvia_tween.tween_method(
			func(v: float) -> void:
				_lluvia_env_linear = maxf(v, 0.0001)
				_apply_ambiente_parameters(),
			1.0,
			sus_lin,
			dec
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		if dur_in <= 0.0:
			_lluvia_env_linear = 1.0
			_apply_ambiente_parameters()
			return
		_lluvia_tween.tween_method(
			func(v: float) -> void:
				_lluvia_env_linear = maxf(v, 0.0001)
				_apply_ambiente_parameters(),
			0.0001,
			1.0,
			dur_in
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_lluvia_envelope(fade_out: float) -> void:
	if ambiente_lluvia_player == null:
		return

	_kill_tween(_lluvia_tween)
	var dur_out := lluvia_release if lluvia_adsr_enabled else (lluvia_fade_out if fade_out < 0.0 else maxf(fade_out, 0.0))

	if dur_out <= 0.0:
		_lluvia_env_linear = 0.0001
		_apply_ambiente_parameters()
		if ambiente_lluvia_player.has_method("stop"):
			ambiente_lluvia_player.stop()
		return

	_lluvia_tween = create_tween()
	_lluvia_tween.tween_method(
		func(v: float) -> void:
			_lluvia_env_linear = maxf(v, 0.0001)
			_apply_ambiente_parameters(),
		maxf(_lluvia_env_linear, 0.0001),
		0.0001,
		dur_out
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_lluvia_tween.finished.connect(func() -> void:
		if ambiente_lluvia_player and ambiente_lluvia_player.has_method("stop"):
			ambiente_lluvia_player.stop()
	)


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
	var lp := _get_pause_lowpass(bus_idx)
	if lp:
		_saved_low_pass = lp.cutoff_hz
	_tween_pause(bus_idx, pause_ambiente_db, pause_lowpass_hz)


func stop_pause_snapshot() -> void:
	var bus_idx := AudioServer.get_bus_index(ambiente_bus_name)
	if bus_idx == -1:
		return
	_tween_pause(bus_idx, _saved_ambiente_db, _saved_low_pass)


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
			var bus_idx := AudioServer.get_bus_index(ambiente_bus_name)
			if bus_idx == -1:
				return
			_tween_pause(bus_idx, 0, cobertura_lowpass_hz)
		rain_db += linear_to_db(maxf(_lluvia_env_linear, 0.0001))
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

# En godot_backend.gd (el script de tu backend)
func reset_backend() -> void:
	_ambiente_activo = false
	_crujidos_loop_id += 1
	_stingers_loop_id += 1
	_kill_tween(_music_tween)
	_kill_tween(_lluvia_tween)
	_kill_tween(_pause_tween)
	if music_menu_player and music_menu_player.playing:
		music_menu_player.stop()
	if ambiente_crujidos_player and ambiente_crujidos_player.playing:
		ambiente_crujidos_player.stop()
	if ambiente_stingers_player and ambiente_stingers_player.playing:
		ambiente_stingers_player.stop()
	if ambiente_lluvia_player and ambiente_lluvia_player.has_method("stop"):
		ambiente_lluvia_player.stop()
