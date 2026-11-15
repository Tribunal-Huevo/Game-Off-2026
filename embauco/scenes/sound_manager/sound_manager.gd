extends Node

@export var music_menu_event: Node 
@export var hover_event: Node 
@export var accept_event: Node
@export var back_event: Node

@export var pasuse_snapshot: Node

# Reproducir sonido de hover genérico
func play_hover() -> void:
	if hover_event and hover_event.has_method("play"):
		hover_event.play()

# Reproducir sonido según el tipo ("accept" o "back")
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

func play_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("play"):
		pasuse_snapshot.play()
		
func stop_pause_snapshot() -> void:
	if pasuse_snapshot and pasuse_snapshot.has_method("stop"):
		pasuse_snapshot.stop()
		
func play_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("play"):
		music_menu_event.play()
		
func stop_music_menu() -> void:
	if music_menu_event and music_menu_event.has_method("stop"):
		music_menu_event.stop()


#func set_event_parameter(String name, float value) -> void:
	#x_event.set_parameter(name, value)
