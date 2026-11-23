extends Node

const is_fmod_backend: bool = true

# 2D Events
@export var music_menu_event: Node
@export var hover_event: Node
@export var accept_event: Node
@export var back_event: Node

# 3D Events
@export var ambienteLluvia_event: Node
@export var ambienteInterior_event: Node

# Global Parameters
@export_range(0.0, 3.0, 1.0) var tormenta: float = 0.0
@export_range(0.0, 1.0, 1.0) var cobertura: float = 0.0

# Snapshots
@export var pasuse_snapshot: Node

# Buses (dinámicos para evitar errores si se excluye addons/fmod en Web)
var _master_bus = null
var _music_bus = null
var _sfx_bus = null


func init_backend() -> void:
	if Engine.has_singleton("FmodServer"):
		_master_bus = FmodServer.get_bus("bus:/")
		_music_bus = FmodServer.get_bus("bus:/Music")
		_sfx_bus = FmodServer.get_bus("bus:/SFX")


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
	if hover_event and hover_event.has_method("play"):
		hover_event.play()


func play_click(sound_type: String = "accept") -> void:
	if sound_type == "back":
		play_back()
	else:
		play_accept()


func play_accept() -> void:
	if accept_event and accept_event.has_method("play"):
		accept_event.play()


func play_back() -> void:
	if back_event and back_event.has_method("play"):
		back_event.play()


func play_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("play"):
		music_menu_event.play()


func stop_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("stop"):
		music_menu_event.stop()


# --- Eventos 3D ---
func play_ambiente() -> void:
	if ambienteLluvia_event and ambienteLluvia_event.has_method("play"):
		ambienteLluvia_event.play()
	if ambienteInterior_event and ambienteInterior_event.has_method("play"):
		ambienteInterior_event.play()


func stop_ambiente() -> void:
	if ambienteLluvia_event and ambienteLluvia_event.has_method("stop"):
		ambienteLluvia_event.stop()
	if ambienteInterior_event and ambienteInterior_event.has_method("stop"):
		ambienteInterior_event.stop()


# --- Snapshots ---
func play_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("play"):
		pasuse_snapshot.play()


func stop_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("stop"):
		pasuse_snapshot.stop()


# --- Parámetros globales ---
func set_global_tormenta(new_value: float) -> void:
	tormenta = clampf(new_value, 0.0, 3.0)
	if Engine.has_singleton("FmodServer"):
		FmodServer.set_global_parameter_by_name("Tormenta", tormenta)


func set_global_cobertura(new_value: float) -> void:
	cobertura = clampf(new_value, 0.0, 1.0)
	if Engine.has_singleton("FmodServer"):
		FmodServer.set_global_parameter_by_name("Cobertura", cobertura)


# --- Buses y volumen ---
func set_master_volume(new_value: float) -> void:
	var bus = get_master_bus()
	if bus:
		bus.set_volume(slider_to_fmod_db(new_value))


func set_music_volume(new_value: float) -> void:
	var bus = get_music_bus()
	if bus:
		bus.set_volume(slider_to_fmod_db(new_value))


func set_sfx_volume(new_value: float) -> void:
	var bus = get_sfx_bus()
	if bus:
		bus.set_volume(slider_to_fmod_db(new_value))


func slider_to_fmod_db(value: float) -> float:
	if value <= 0.0:
		return 0.0
	var db := remap(value, 0.0, 100.0, -40.0, 0.0)
	return pow(10.0, db / 10.0)


func set_mute(toggled_on: bool) -> void:
	var bus = get_master_bus()
	if bus:
		bus.set_mute(toggled_on)


func get_master_bus():
	if not _master_bus and Engine.has_singleton("FmodServer"):
		_master_bus = FmodServer.get_bus("bus:/")
	return _master_bus


func get_music_bus():
	if not _music_bus and Engine.has_singleton("FmodServer"):
		_music_bus = FmodServer.get_bus("bus:/Music")
	return _music_bus


func get_sfx_bus():
	if not _sfx_bus and Engine.has_singleton("FmodServer"):
		_sfx_bus = FmodServer.get_bus("bus:/SFX")
	return _sfx_bus
