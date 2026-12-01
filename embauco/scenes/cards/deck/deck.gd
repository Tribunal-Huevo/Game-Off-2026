extends Node3D

const _VALUES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

@export var shift_label: Label3D
@onready var deck_cards: Node3D = $DeckCards
@onready var card_spawn: Marker3D = $CardSpawn 
@export var _card_generator: CardGenerator
@export var initial_hand: int = 7
@export var shift_sound_event: Node3D
@export var deck_animator: AnimationPlayer

var _cards: Array[CardData] = []
var _cards_setup: Array[CardData] = []

signal card_drawn(card: Card, requester: Node)
signal draw_step_ended
signal draw_setup_ended

func _ready() -> void:
	shift_label.visible = false
	_generate_deck()

func _handle_draw(hand: Hand) -> void:
	var card := _draw_card()
	if card != null:
		await _animate_draw(card, hand)
		
		card.reparent(hand)
		card.state = Card.States.ON_HAND
		card_drawn.emit(card, hand)


func _animate_draw(card: Card, destination: Node3D):
	card.state = Card.States.UNREVEALED
	card.global_position = card_spawn.global_position
	card.visible = true
	
	var direction := (destination.global_position - card.global_position).normalized()
	card.global_rotation.y = atan2(direction.x, direction.z)
	
	var target_pos := Vector3(
		destination.global_position.x,
		card_spawn.global_position.y,
		destination.global_position.z,
	)
	
	var tween := card.create_tween()
	tween.tween_property(
		card,
		"global_position",
		target_pos,
		0.6
	).set_trans(Tween.TRANS_CUBIC)#.set_ease(Tween.EASE_OUT)
	
	tween.tween_callback(func(): card.state = Card.States.ON_HAND)
	await tween.finished


func _generate_deck() -> void:
	if not _cards_setup.is_empty():
		push_error("Posible segunda llamada a _ready / array relleno antes de tiempo")
		return
	
	var id := 0
	for p in Card.Palos.values():
		for v in _VALUES:
			id += 1
			_cards_setup.append(CardData.new_data(id, p, v))


func reset_deck() -> void:
	_cards = _cards_setup.duplicate()
	_cards.shuffle()
	shift_label.visible = false


func _draw_card() -> Card:
	if _cards.size() != 0:
		var next_card: CardData = _cards.pop_back()
		var card_models := deck_cards.get_children()
		card_models[card_models.size() - 1].queue_free()
		card_models[card_models.size() - 2].queue_free() # TODO Dale una vuelta
		
		return _card_generator.create_card(next_card, self)
	return null


func _on_player_hand_swap_top_card_requested(card: Card) -> void:
	if _cards.is_empty() or card.state != Card.States.ON_HAND or card.card_data == null:
		return
	# Sonido y animación
	shift_sound_event.play()
	deck_animator.play("shift_animation")
	
	var next_card: CardData = _cards.back()
	# La carta que damos se queda arriba para el próximo robo.
	_cards[-1] = card.card_data
	_card_generator.set_card_data(card, next_card)


func _on_game_manager_draw_step(mammon_hand: Hand, player_hand: Hand) -> void:
	_handle_draw(mammon_hand)
	_handle_draw(player_hand)
	draw_step_ended.emit()


func _on_mammon_draw_requested(mammon_hand: Node3D) -> void:
	_handle_draw(mammon_hand)


func _on_game_manager_draw_setup(mammon_hand: Hand, player_hand: Hand) -> void:
	reset_deck()
	for i in range(initial_hand):
		_handle_draw(mammon_hand)
		_handle_draw(player_hand)
	# Puede que aquí fuera alguna animación y al terminar se emitiera su señal
	draw_setup_ended.emit()


func _on_card_can_shift(can_shift: bool, card: Card) -> void:
	# TODO. Si quisieramos hacer algo con la carta, ahí la tenemos
	shift_label.visible = can_shift


func reset_all_deck() -> void:
	reset_deck()
	if deck_animator != null and deck_animator.has_animation("RESET"):
		deck_animator.play("RESET")


func _on_game_manager_game_reset() -> void:
	reset_all_deck()
