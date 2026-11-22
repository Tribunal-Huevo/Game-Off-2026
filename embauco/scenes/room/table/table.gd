extends Node3D

@onready var d_8: RigidBody3D = $Dados/Dice/D8
@onready var timer_depruebas: Timer = $TimerDEPRUEBAS # HACK SOLO PARA PROBAR
@onready var fila_mammon: Marker3D = $FilaMammon
@onready var fila_jugador: Marker3D = $FilaJugador
@onready var play_card_mammon_sound_event: FmodEventEmitter3D = $Node/PlayCardEventMammon
@onready var play_card_player_sound_event: FmodEventEmitter3D = $Node/PlayCardEventPlayer

const SEPARACION_CARTAS: float = 0.08

signal die_step_ended(die_result: Card.Palos)
signal table_step_ended

# HACK SOLO PARA PROBAR
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("test_card_rotation"):
		for card: Card in fila_mammon.get_children():
			card.flip_card()


func _place_card(carta: Card, is_player: bool) -> void:
	# Por tema de debugging esto se mantiene comentado ESTO SE TIENE QUE IR FUERA DE AQUI NO TIENE SENTIDO SI EL MALO O EL PLAYER COMPRUEBAN ANTES DE LANZAR
	# HABLAR A NONI POR SI NO LO HAS ENTENDIDO
	#if(!_rules_check(carta)): 
	#	return
	
	var marcador: Marker3D = fila_jugador if is_player else fila_mammon
	
	# La carta pasa a ser hija de la mesa.
	if carta.get_parent() != null:
		carta.reparent(marcador)
	else: # Si una carta no viene de una mano (si más adelante se nos ocurre alguna trampa o algo por parte del demonio pues eso)
		marcador.add_child(carta)
	
	carta.position = Vector3(0, 0, 0)
	# Dejamos la carta tumbada sobre la mesa, con el anverso hacia arriba.
	#carta.rotation_degrees = Vector3(-90, 90, 0)
	carta.scale = Vector3.ONE * 2.0


func _on_player_hand_play_card(card: Card) -> void:
	card.state = Card.States.REVEALED
	_place_card(card, true)
	if play_card_player_sound_event and play_card_player_sound_event.has_method("play"):
		play_card_player_sound_event.play()


func _on_mammon_hand_play_card(card: Card, rev:bool) -> void:
	card.state = Card.States.UNREVEALED
	_place_card(card, false)
	if play_card_mammon_sound_event and play_card_mammon_sound_event.has_method("play"):
		play_card_mammon_sound_event.play()


func _on_d_4_roll_finished(value: Card.Palos) -> void:
	print("Cara D4: ", str(value))
	

func _on_d_8_roll_finished(value: Card.Palos) -> void:
	print("Cara D8: ", str(value))
	die_step_ended.emit(value)


func _on_game_manager_die_step() -> void:
	d_8.roll()


func _on_game_manager_table_step(die_result: Card.Palos, mammon_revealed_palo: Card.Palos) -> void:
	timer_depruebas.start()


func _on_timer_depruebas_timeout() -> void:
	fila_mammon.get_child(0).queue_free()
	fila_jugador.get_child(0).queue_free()
	print("LOOPEAR")
	table_step_ended.emit()
