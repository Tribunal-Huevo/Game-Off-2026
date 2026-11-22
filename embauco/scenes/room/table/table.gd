extends Node3D
const OFSET_CENTER = 0.25			#Que tanto se distancian las cartas del centro de la mesa, aumentarlo las pone más cerca 
const RELATIVEZ = 0.25				#A mas alto más a la izquierda se ponen las cartas, la medida es respecto al centro de la mesa
const PADING = 1.3					#Multiplicador para hacer el pading entre las cartas situadas en la mesa
const MAX_CARDS = 4					#Maxima cantidad de cartas jugables por lado

@onready var d_8: RigidBody3D = $Dados/Dice/D8
@onready var timer_depruebas: Timer = $TimerDEPRUEBAS # HACK SOLO PARA PROBAR
@onready var fila_mammon: Marker3D = $FilaMammon
@onready var fila_jugador: Marker3D = $FilaJugador
@onready var play_card_mammon_sound_event: FmodEventEmitter3D = $Node/PlayCardEventMammon
@onready var play_card_player_sound_event: FmodEventEmitter3D = $Node/PlayCardEventPlayer

const SEPARACION_CARTAS: float = 0.08

signal die_step_ended(die_result: Card.Palos)
signal table_step_ended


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
	carta.rotation_degrees = Vector3(-90, 90, 0)
	carta.scale = Vector3.ONE * 2.0


# TODO Comentado porque me da pereza quitar lo que no funciona
#func _rules_check(carta:Card) -> bool:
	#var indice = ORDEN_CARTAS.find(carta.value)
	#var pila: Array = pilas[carta.palo]
#
	## Si el palo aún no está abierto, solo se puede jugar el 5.
	#if pila.is_empty():
		#return carta.value == 5
#
	## Debe estar presente la carta anterior o la siguiente en el orden.
	#for carta_en_mesa: Card in pila:
		#var indice_en_mesa = ORDEN_CARTAS.find(carta_en_mesa.value)
#
		#if abs(indice - indice_en_mesa) == 1:
			#return true
#
	#return false

#devuelve true si hay menos de MAX_CARDS cartas en el lado de mammon
func can_place_card_mammon() ->bool:
	return _cardsMammon.size()<MAX_CARDS

func _on_player_hand_play_card(card: Card) -> void:
	_place_card(card, true)
	if play_card_player_sound_event and play_card_player_sound_event.has_method("play"):
		play_card_player_sound_event.play()


func _on_mammon_hand_play_card(card: Card) -> void:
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
