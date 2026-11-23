extends Node

enum BackendMode { AUTO, FMOD, GODOT }

@export var backend_mode: BackendMode = BackendMode.AUTO
@export var fmod_backend_path: NodePath
@export var godot_backend_path: NodePath

var _active_backend: Node = null


func _ready() -> void:
	_setup_backend()


func _setup_backend() -> void:
	var fmod_node := get_node_or_null(fmod_backend_path) if not fmod_backend_path.is_empty() else get_node_or_null("FmodBackend")
	var godot_node := get_node_or_null(godot_backend_path) if not godot_backend_path.is_empty() else get_node_or_null("GodotBackend")

	var use_fmod := false
	match backend_mode:
		BackendMode.FMOD:
			use_fmod = fmod_node != null and Engine.has_singleton("FmodServer")
		BackendMode.GODOT:
			use_fmod = false
		BackendMode.AUTO:
			# En Web usamos Godot por defecto; en escritorio/plataformas con FmodServer usamos FMOD
			use_fmod = (not OS.has_feature("web")) and (fmod_node != null) and Engine.has_singleton("FmodServer")

	if use_fmod:
		_active_backend = fmod_node
		if godot_node:
			godot_node.process_mode = Node.PROCESS_MODE_DISABLED
		_active_backend.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		_active_backend = godot_node
		if fmod_node:
			fmod_node.process_mode = Node.PROCESS_MODE_DISABLED
		if _active_backend:
			_active_backend.process_mode = Node.PROCESS_MODE_INHERIT

	_call_backend("init_backend")


func _call_backend(method_name: String, args: Array = []) -> void:
	if _active_backend == null or not _active_backend.has_method(method_name):
		return
	_active_backend.callv(method_name, args)


func is_using_fmod() -> bool:
	return _active_backend != null and _active_backend.get("is_fmod_backend") == true


# --- Emisores genéricos 2D y 3D ---
func play_emitter3D(emitter: Node) -> void:
	_call_backend("play_emitter3D", [emitter])


func stop_emitter3D(emitter: Node) -> void:
	_call_backend("stop_emitter3D", [emitter])


func play_emitter2D(emitter: Node) -> void:
	_call_backend("play_emitter2D", [emitter])


func stop_emitter2D(emitter: Node) -> void:
	_call_backend("stop_emitter2D", [emitter])


# --- Eventos 2D ---
func play_hover() -> void:
	_call_backend("play_hover")


func play_click(sound_type: String = "accept") -> void:
	_call_backend("play_click", [sound_type])


func play_accept() -> void:
	_call_backend("play_accept")


func play_back() -> void:
	_call_backend("play_back")


func play_music_menu() -> void:
	_call_backend("play_music_menu")


func stop_music_menu() -> void:
	_call_backend("stop_music_menu")


# --- Eventos 3D / Ambiente ---
func play_ambiente() -> void:
	_call_backend("play_ambiente")


func stop_ambiente() -> void:
	_call_backend("stop_ambiente")


# --- Snapshots ---
func play_pause_snapshot() -> void:
	_call_backend("play_pause_snapshot")


func stop_pause_snapshot() -> void:
	_call_backend("stop_pause_snapshot")


# --- Parámetros globales ---
func set_global_tormenta(new_value: float) -> void:
	_call_backend("set_global_tormenta", [new_value])


func set_global_cobertura(new_value: float) -> void:
	_call_backend("set_global_cobertura", [new_value])


# --- Buses y volumen (0.0 a 100.0) ---
func set_master_volume(new_value: float) -> void:
	_call_backend("set_master_volume", [new_value])


func set_music_volume(new_value: float) -> void:
	_call_backend("set_music_volume", [new_value])


func set_sfx_volume(new_value: float) -> void:
	_call_backend("set_sfx_volume", [new_value])


func set_mute(toggled_on: bool) -> void:
	_call_backend("set_mute", [toggled_on])
	
func get_backend_mode() -> BackendMode:
	return backend_mode
