extends Node3D

const _VALUES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

@onready var deck_cards: Node3D = $DeckCards
@export var _card_generator: CardGenerator

# TODO Posiblemente eliminar @onready var card_spawn: Marker3D = $CardSpawn 
var _cards: Array[CardData] = []

signal card_drawn(card: Card, requester: Node)
signal draw_step_ended


func _ready() -> void:
	_generate_deck()


func _handle_draw(hand: Hand) -> void:
	var card := _draw_card(hand)
	card_drawn.emit(card, hand)


func _generate_deck() -> void:
	if _cards: # Array not empty for some reason
		push_error("Posible segunda llamada a _ready / array relleno antes de tiempo")
		return
	
	var id := 0
	for p in Card.Palos.values():
		for v in _VALUES:
			id += 1
			_cards.append(CardData.new_data(id, p, v))
	_cards.shuffle()


func _draw_card(parent: Node3D) -> Card:
	if _cards.size() != 0:
		var next_card: CardData = _cards.pop_back()
		var card_models := deck_cards.get_children()
		card_models[card_models.size() - 1].queue_free()
		card_models[card_models.size() - 2].queue_free() # TODO Dale una vuelta
		
		return _card_generator.create_card(next_card, parent)
	return null


func _on_game_manager_draw_step(mammon_hand: Hand, player_hand: Hand) -> void:
	_handle_draw(mammon_hand)
	_handle_draw(player_hand)
	draw_step_ended.emit()


# TODO Borrar métodos y los nodos que referencian
func _on_area_3d_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("interact"):
		var player_hand := get_tree().get_first_node_in_group("player_hand") as Node3D
		_handle_draw(player_hand)


func _on_mammon_draw_requested(mammon_hand: Node3D) -> void:
	_handle_draw(mammon_hand)
