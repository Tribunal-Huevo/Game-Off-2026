extends Node3D

const _VALUES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

@onready var card_spawn: Marker3D = $CardSpawn
var _cards: Array[CardData] = []

signal draw_card(deck: Node)

func _ready() -> void:
	add_to_group("Deck")
	_generate_deck()


func _on_area_3d_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event.is_action_pressed("interact"):
		#var new_card = Card.new_card(_cards.pop_back())
		#add_child(new_card)
		#new_card.position = card_spawn.position
		draw_card.emit(self)
	pass


func _generate_deck() -> void:
	if _cards: # Array not empty for some reason
		print("BUG (deck.gd): Posible segunda llamada a _ready / array relleno antes de tiempo")
		print(_cards)
		return

	var id := 0
	for p in Card.Palos.values():
		for v in _VALUES:
			id += 1
			_cards.append(CardData.new_data(id, p, v))
	print(_cards)
	
func get_nex_card() -> Card:
	var c = Card.new_card(_cards.pop_back())
	return c

func get_deck_size() -> int:
	return _cards.size()
