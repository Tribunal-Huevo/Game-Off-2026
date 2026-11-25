class_name CardGenerator extends Node

const _CARD := preload("uid://b5yef0a0ojum1")

@export var texture_array: Texture2DArray


func create_card(card_data: CardData, parent: Node3D) -> Card:
	var new_card: Card = _CARD.instantiate()
	parent.add_child(new_card)
	
	new_card.palo = card_data.palo
	new_card.value = card_data.value
	
	_set_card_sprite(new_card, card_data.id)
	return new_card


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
