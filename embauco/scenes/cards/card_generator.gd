class_name CardGenerator extends Node

const _CARD := preload("uid://b5yef0a0ojum1")

@export var texture_array: Texture2DArray
@export var deck: Node3D

func create_card(card_data: CardData, parent: Node3D) -> Card:
	var new_card: Card = _CARD.instantiate()
	parent.add_child(new_card)
	set_card_data(new_card, card_data)
	
	if deck != null:
		# Conectar la señal de la carta a un método del Deck
		new_card.can_shift_signal.connect(deck._on_card_can_shift.bind(new_card))
		# Opcional: si quisieramos que el Deck sepa cuándo se destruye la carta
		#new_card.tree_exiting.connect(deck._on_card_exiting.bind(new_card))
	
	return new_card


func set_card_data(card: Card, card_data: CardData) -> void:
	card.card_data = card_data
	card.palo = card_data.palo
	card.value = card_data.value
	_set_card_sprite(card, card_data.id)


func _set_card_sprite(card: Card, index: int) -> void:
	var mi3d := card.get_node("StandingModel/Front") as MeshInstance3D
	var mesh_object := mi3d.mesh as Mesh
	var material := mesh_object.surface_get_material(0) as ShaderMaterial
	
	material.set_shader_parameter("texture_array", texture_array)
	material.set_shader_parameter("texture_index", index - 1)
	
	mi3d = card.get_node("LayingModel/Front")
	mesh_object = mi3d.mesh
	material = mesh_object.surface_get_material(0) as ShaderMaterial
	
	material.set_shader_parameter("texture_array", texture_array)
	material.set_shader_parameter("texture_index", index - 1)
