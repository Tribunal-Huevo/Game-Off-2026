extends Node

@export var atico_environment : Node3D
@export var sotano_environment : Node3D
@export var player : Node 

signal room_changed

func _ready() -> void:
	atico_environment.visible = false
	sotano_environment.visible = true

# Cambia todo el escenario, pero la idea es que en un futuro sea poco a poco
func _toggle_environment() -> void:
	atico_environment.visible = !atico_environment.visible 
	sotano_environment.visible = !sotano_environment.visible 


func _on_table_round_finished(player_won: bool) -> void:
	# TODO. Cambiar poco a poco, no de golpe y con algún efectillo visual que de mal rollo
	# Tomar como ejemplo P.T. o Layers of Fear
	#Iniciamos la animación del shader en el Player
	if player and player.has_method(&"start_room_transition"):
		player.start_room_transition()
	else:
		_on_player_fade_black_reached()

func _on_player_fade_black_reached() -> void:
	_toggle_environment()
	room_changed.emit()

func _on_game_manager_game_reset() -> void:
	if player and player.has_method(&"start_room_transition"):
		player.start_room_transition()
	else:
		_on_player_fade_black_reached()
