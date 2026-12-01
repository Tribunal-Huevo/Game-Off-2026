class_name MammonHand
extends Hand

@export var copy_scale: bool = false
var _target_node: Node3D

signal play_card(card: Card, rev: bool)

func _ready() -> void:
	_target_node = get_tree().get_first_node_in_group("posicion_cartas_mammon") as Node3D
	#HAND_WIDTH = 0.5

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
	_organize_hand()
	

func _on_deck_card_drawn(card: Card, requester: Node) -> void:
	if requester == self and card != null:
		_organize_hand()

func _on_game_manager_table_setup() -> void:
	_discard_hand()

func _on_game_manager_game_reset() -> void:
	reset_hand()

func _organize_hand() -> void:
	var i = 1
	for card in get_children():
		var hand_ratio = 0.5
		var num_hijos = get_child_count()
		
		if num_hijos > 1:
			hand_ratio = float(card.get_index())/float(get_child_count()-1)
			
		var destination = global_transform
		var handSize:float = float(num_hijos) / float(REFERENCE_HAND)
		handSize *= HAND_WIDTH
		
		if handSize > HAND_WIDTH:
			handSize = HAND_WIDTH
			
		destination.origin.z += curve.sample(hand_ratio) * handSize
		if i % 2 == 0:
			destination.origin.x += 0.2
		else:
			destination.origin.x -= 0.2
			
		card.global_transform = destination
