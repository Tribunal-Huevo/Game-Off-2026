extends Node3D

const SEPARACION_CARTAS := 0.14 #0.14
const MAX_CARTAS_POR_JUGADA := 4
const VIDAS_INICIALES := 3
const RONDAS_PARA_GANAR := 2

enum State { PLAYING, REVEALING, TURN_FINISHED, MATCH_FINISHED }

@onready var d_8: RigidBody3D = $Dados/Dice/D8
@onready var fila_mammon: Marker3D = $FilaMammon
@onready var fila_jugador: Marker3D = $FilaJugador
@export var play_card_mammon_sound_event: Node3D
@export  var play_card_player_sound_event: Node3D

#const SEPARACION_CARTAS: float = 0.08

signal die_step_ended(die_result: Card.Palos)
signal table_step_ended
signal radio_start
signal turn_resolved(player_score: int, mammon_score: int, player_won: bool, player_lives: int, mammon_lives: int)
signal round_finished(player_won: bool)
signal match_finished(player_won: bool)
signal manzanas_setup
signal player_caught(caught: bool, player_lives: int)
signal player_can_cheat

var player_lives := VIDAS_INICIALES
var mammon_lives := VIDAS_INICIALES
var player_rounds := 0
var mammon_rounds := 0
var _state := State.PLAYING
var player_won : bool
var _waiting_for_resolve_turn : bool = false
var _waiting_for_resolve_caught : bool = false

func _ready() -> void:
	_waiting_for_resolve_turn = false
	_waiting_for_resolve_caught = false

func _place_card(card: Card, row: Marker3D, card_state: Card.States) -> bool:
	if _state != State.PLAYING or row.get_child_count() >= MAX_CARTAS_POR_JUGADA:
		return false
	if card.get_parent() == fila_jugador or card.get_parent() == fila_mammon:
		return false

	if card.get_parent() != null:
		card.reparent(row)
	else:
		row.add_child(card)

	card.state = card_state
	card.scale = Vector3.ONE * 2.0
	# Recentramos la fila cada vez que entra una carta.
	var center := (row.get_child_count() - 1) / 2.0
	for index in row.get_child_count():
		var placed_card := row.get_child(index) as Card
		placed_card.position = Vector3(0, 0, (index - center) * SEPARACION_CARTAS)
	return true


func _on_player_hand_play_cards(cards: Array[Card]) -> void:
	for card in cards:
		if _place_card(card, fila_jugador, Card.States.REVEALED):
			card.rotation = Vector3(0, PI/2, 0)
			play_card_player_sound_event.play()


func _on_d_4_roll_finished(value: Card.Palos) -> void:
	print("Cara D4: ", str(value))


func _on_d_8_roll_finished(value: Card.Palos) -> void:
	var nombre_palo: Variant = Card.Palos.find_key(value)
	var texto_palo: String = str(nombre_palo) if nombre_palo != null else "DESCONOCIDO"
	print("Cara D8: %s (%d)" % [texto_palo, value])
	die_step_ended.emit(value)

func _on_game_manager_die_step() -> void:
	d_8.roll()


func _on_game_manager_table_step(_die_result: Card.Palos, _mammon_revealed_palo: Card.Palos) -> void:
	if _state != State.PLAYING or fila_jugador.get_child_count() == 0 or fila_mammon.get_child_count() == 0:
		return
	# Cerramos la jugada mientras giran las cartas.
	_state = State.REVEALING

	var reveals: Array[AnimationPlayer] = []
	for card: Card in fila_mammon.get_children():
		if card.state == Card.States.UNREVEALED:
			card.flip_card()
			reveals.append(card.animation_player)

	# Giran a la vez. Esperamos a las que sigan animándose.
	for reveal in reveals:
		if reveal.is_playing():
			await reveal.animation_finished
	# A lo mejor aquí meter una espera corta para procesar el turno y dar paso a la animación de la campana
	#_resolve_turn()


# Resta la vida al perderor
func _resolve_turn() -> void:
	_waiting_for_resolve_turn = true
	var player_score := _sum_row(fila_jugador)
	var mammon_score := _sum_row(fila_mammon)
	# Si hay empate, Mammon se lleva el turno.
	player_won = player_score > mammon_score
	if player_won:
		mammon_lives -= 1
	else:
		player_lives -= 1
	# Aquí meter la animación de la manzana / perder vida y esperar hasta que termine
	turn_resolved.emit(player_score, mammon_score, player_won, player_lives, mammon_lives)


func next_turn() -> void:
	if _state != State.TURN_FINISHED:
		return

	# Limpiamos las filas antes de que el gestor empiece el siguiente robo.
	_clear_table()

	# Solo recuperamos las vidas cuando empieza otra ronda.
	if player_lives == 0 or mammon_lives == 0:
		player_lives = VIDAS_INICIALES
		mammon_lives = VIDAS_INICIALES

	_state = State.PLAYING
	table_step_ended.emit()

func _clear_table() -> void:
	for row in [fila_mammon, fila_jugador]:
		for card in row.get_children():
			row.remove_child(card)
			card.queue_free()

func _on_radio_radio_start() -> void:
	emit_signal("radio_start")


func _sum_row(row: Marker3D) -> int:
	var score := 0
	for card: Card in row.get_children():
		score += card.value
	return score


func _on_mammon_hand_play_card(card: Card, rev: bool) -> void:
	if rev:
		if _place_card(card, fila_mammon, Card.States.REVEALED):
			if play_card_mammon_sound_event and play_card_mammon_sound_event.has_method("play"):
				play_card_mammon_sound_event.play()
	else:
		if _place_card(card, fila_mammon, Card.States.UNREVEALED):
					play_card_mammon_sound_event.play()


# Al terminar la animación que siga la ejecución normal de resolve_turn(). Conectar con señal y animación
# Comprueba quien ha ganado, le resta vida al otro y comprueba si se termina la partida
func _on_animator_manzanas_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"RESET":
		return

	var round_ended := player_lives <= 0 or mammon_lives <= 0
	if round_ended:
		if player_won:
			player_rounds += 1
		else:
			mammon_rounds += 1

	var match_ended := player_rounds >= RONDAS_PARA_GANAR or mammon_rounds >= RONDAS_PARA_GANAR

	if match_ended:
		_waiting_for_resolve_turn = false
		_state = State.MATCH_FINISHED
		match_finished.emit(player_won)
		return

	if round_ended:
		_waiting_for_resolve_turn = false
		_state = State.TURN_FINISHED
		round_finished.emit(player_won)
		return

	if _waiting_for_resolve_turn:
		_waiting_for_resolve_turn = false
		_state = State.TURN_FINISHED
		next_turn()
		return

	# Caso de trampa / animación de pillado
	player_can_cheat.emit()


func _on_game_manager_table_setup() -> void:
	# Limpiamos la mesa
	_clear_table()
	# Reseteamos Vidas
	player_lives = VIDAS_INICIALES
	mammon_lives = VIDAS_INICIALES
	_state = State.PLAYING
	# Reseteamos manzanas
	manzanas_setup.emit()
	# Permitimos hacer trampas
	player_can_cheat.emit()
	print("\n************\nSETUP MESA:\nRondas Player: ", player_rounds, "\nRondas Mammon: ", mammon_rounds, "\n************\n")


func _on_bell_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "touch":
		_resolve_turn()


func _on_mammon_player_caught(caught: bool) -> void:
	# Si lo pilla, activamos la resta de vida del player con la animación de la manzana y miramos si ha perdido
	if caught:
		player_lives -= 1
	player_caught.emit(caught, player_lives)
	#Podríamos dar feedback positivo si hace trampa y no le pilla


func _on_game_manager_game_reset() -> void:
	reset_table()
	
func reset_table() -> void:
	_clear_table()
	player_lives = VIDAS_INICIALES
	mammon_lives = VIDAS_INICIALES
	player_rounds = 0
	mammon_rounds = 0
	player_won = false
	_state = State.PLAYING
	_waiting_for_resolve_turn = false
	_waiting_for_resolve_caught = false
	manzanas_setup.emit()
	player_can_cheat.emit()
