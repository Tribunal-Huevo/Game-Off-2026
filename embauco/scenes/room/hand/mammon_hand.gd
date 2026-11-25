class_name MammonHand
extends Hand

@export var copy_scale: bool = false
var _target_node: Node3D

# TODO Cambiar a play_cards(cards: Array[Card], revealed: bool)
# Si el bool es true, se revela la primera carta del Array
signal play_card(card: Card, rev: bool)

func _ready() -> void:
	_target_node = get_tree().get_first_node_in_group("posicion_cartas_mammon") as Node3D

func _process(_delta: float) -> void:
	if not is_instance_valid(_target_node):
		return

	if copy_scale:
		global_transform = _target_node.global_transform
	else:
		global_position = _target_node.global_position
		#global_basis = _target_node.global_basis


func play_card_mammon(card: Card, rev:bool) -> void:
	play_card.emit(card,rev)
	

func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self and card != null:
		_organize_hand()
