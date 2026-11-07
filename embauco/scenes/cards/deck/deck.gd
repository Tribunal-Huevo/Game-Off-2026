extends Node3D

const _VALUES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

@export var card_generator: CardGenerator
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
		push_error("Posible segunda llamada a _ready / array relleno antes de tiempo")
		return

	var id := 0
	for p in Card.Palos.values():
		for v in _VALUES:
			id += 1
			_cards.append(CardData.new_data(id, p, v))
	#_cards.shuffle()


func get_nex_card(parent: Node3D) -> Card:
	#var c = Card.new_card(_cards.pop_back())
	var c = card_generator.create_card(_cards.pop_back(), parent)
	print("Robado %s de %s" % [c.value, c.palo])
	return c


func get_deck_size() -> int:
	return _cards.size()
