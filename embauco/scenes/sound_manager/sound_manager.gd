extends Node

# 2D Events
@export var music_menu_event: Node 
@export var hover_event: Node 
@export var accept_event: Node
@export var back_event: Node
# 3D Events
@export var ambienteLluvia_event: Node
@export var ambienteInterior_event: Node
# Global Parameters
@export_range(0.0, 3.0, 1.0) var tormenta: float
@export_range(0.0, 1.0, 1.0) var cobertura: float
# Snapshots
@export var pasuse_snapshot: Node

# Eventos 2D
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
		
func stop_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("stop"):
		pasuse_snapshot.stop()
		
func play_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("play"):
		music_menu_event.play()
		
func stop_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("stop"):
		music_menu_event.stop()
		
# Eventos 3D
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

# Snapshots
func play_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("play"):
		pasuse_snapshot.play()

# Parámetros
func set_global_tormenta(newValue: float) -> void:
	if (newValue > 3.0):
		newValue = 3.0
	elif (newValue < 0.0):
		newValue = 0.0
	tormenta = newValue
	FmodServer.set_global_parameter_by_name("Tormenta", tormenta)
	
func set_global_cobertura(newValue: float) -> void:
	if (newValue > 1.0):
		newValue = 1.0
	elif (newValue < 0.0):
		newValue = 0.0
	cobertura = newValue
	FmodServer.set_global_parameter_by_name("Cobertura", cobertura)
