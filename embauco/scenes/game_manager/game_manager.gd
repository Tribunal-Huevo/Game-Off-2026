extends Node

@export var mammon_hand: Node3D
@export var player_hand: Node3D

var _current_state: GameStates

var _die_result: Card.Palos
var _mammon_revealed_palo: Card.Palos
#var initialized := false

signal game_started
signal draw_step(mammon_hand: Hand, player_hand: Hand)
signal draw_setup(mammon_hand: Hand, player_hand: Hand)
signal die_step
signal mammon_step(die_result: Card.Palos)
signal player_step
signal table_step(die_result: Card.Palos, mammon_revealed_palo: Card.Palos)
signal game_finished(player_won: bool)
signal table_setup
signal game_reset

enum GameStates {
	DRAW_CARD,
	ROLL_DIE,
	MAMMON_PLAYS,
	PLAYER_PLAYS,
	CARDS_PLAYED,
	GAME_FINISHED,
	PILLAO_TOLAI,
}

func reset_game_manager() -> void:
	_current_state = GameStates.DRAW_CARD
	_die_result = Card.Palos.OROS
	_mammon_revealed_palo = Card.Palos.OROS
	#initialized = false

func _setup() -> void:
	table_setup.emit()
	draw_setup.emit(mammon_hand, player_hand)

## HACK temporal para probar
#func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("mammon_draws") && (_current_state != GameStates.GAME_FINISHED):
		#if not initialized:
			#initialized = true

func _start_game() -> void:
	_setup()

func _next_step() -> void:
	print(GameStates.find_key(_current_state))
	match _current_state:
		GameStates.DRAW_CARD:
			_draw_step()
		GameStates.ROLL_DIE:
			_die_step()
		GameStates.MAMMON_PLAYS:
			_mammon_step()
		GameStates.PLAYER_PLAYS:
			_player_step()
		GameStates.CARDS_PLAYED:
			print("")
			_table_step()
		GameStates.GAME_FINISHED:
			_table_step()

func _draw_step() -> void: # Both mammon and player draw
	draw_step.emit(mammon_hand, player_hand)

func _die_step() -> void: # We roll the die to set the potentiated palo
	die_step.emit() # Get current potentiated palo

func _mammon_step() -> void: # Mammon chooses and plays his cards (Maybe revealing one)
	mammon_step.emit(_die_result) # Pass current potentiated palo, get mammon's revealed palo

func _player_step() -> void: # Player chooses and plays cards
	player_step.emit() # CARDS_PLAYED The table chooses winning hand and deals damage -> REPEAT / WIN / LOSE

func _table_step() -> void:
	table_step.emit(_die_result, _mammon_revealed_palo)

func _game_finished() -> void:
	game_finished.emit()
	
# TODO Posible función necesaria
#func _mammon_te_pilla():
	#pass

func _on_deck_draw_step_ended() -> void:
	_current_state = GameStates.ROLL_DIE
	_next_step()

func _on_table_die_step_ended(die_result: Card.Palos) -> void:
	_current_state = GameStates.MAMMON_PLAYS
	_die_result = die_result
	_next_step()

func _on_mammon_step_ended(revealed_palo: Card.Palos) -> void:
	_current_state = GameStates.PLAYER_PLAYS
	_mammon_revealed_palo = revealed_palo
	_next_step()

func _on_player_step_ended() -> void:
	_current_state = GameStates.CARDS_PLAYED
	_next_step()

func _on_table_table_step_ended() -> void:
	_current_state = GameStates.DRAW_CARD
	_next_step()

func _on_deck_draw_setup_ended() -> void:
	_current_state = GameStates.ROLL_DIE
	_next_step()

func _on_table_round_finished(player_won: bool) -> void:
	# TODO Meter animaciones y/o transiuciones y seguir con la siguiente ronda
	pass

func _on_table_match_finished(player_won: bool) -> void:
	# TODO Transición a vídeo, historia, texto o animación final
	print("\n************\nFIN PARTIDA. ¿Ha ganado el jugador?: ", player_won)
	_current_state = GameStates.GAME_FINISHED
	game_finished.emit(player_won)

func _on_environment_room_changed() -> void:
# TODO Meter animaciones y/o transiuciones y seguir con la siguiente ronda
	pass

func _on_player_fade_black_reached() -> void:
# TODO Meter animaciones y/o transiciones y seguir con la siguiente ronda
	_setup()

func _on_mammon_player_caught(caught: bool) -> void:
	# Screamer: animación + sonido
	# Manzana, Bajar Vida al player y comprobar si ha perdido
	pass


func _on_game_finished_retry_requested() -> void:
	SoundManager.reset_sound_manager()
	reset_game_manager()
	game_reset.emit()
	#initialized = true
	call_deferred("_start_game")


func _on_label_dialogue_finished() -> void:
	_start_game()
	game_started.emit()
