class_name CardGenerator extends Node

#FIXME Placeholder
const _TEXTURES_DIR := "res://placeholders/mazo/all_cards/"
const _CARD := preload("uid://b5yef0a0ojum1")

var _texture_array := Texture2DArray.new()


func _ready() -> void:
	_create_textures()


func create_card(card_data: CardData, parent: Node3D) -> Card:
	var new_card: Card = _CARD.instantiate()
	parent.add_child(new_card)
	
	new_card.palo = card_data.palo
	new_card.value = card_data.value
	
	_set_card_sprite(new_card, card_data.id)
	return new_card


#FIXME Añadir segundo sprite del otro estado de la carta
func _set_card_sprite(card: Card, index: int) -> void:
	var mi3d := card.get_node("Front") as MeshInstance3D
	var quadMesh := mi3d.mesh as QuadMesh
	var material := quadMesh.surface_get_material(0) as Material
	
	material.set_shader_parameter("texture_array", _texture_array)
	material.set_shader_parameter("texture_index", index-1)


func _create_textures():
	var images: Array[Image] = []
	var dir := DirAccess.open(_TEXTURES_DIR)

	if dir == null:
		push_error("Carpeta no encontrada")

	dir.list_dir_begin()
	var file_names := Array(dir.get_files())
	file_names.sort_custom(func(a, b):
		var id_a = int(a.get_slice("-", 0))
		var id_b = int(b.get_slice("-", 0))
		return id_a < id_b
	)

	for file_name in file_names:
		#if not dir.current_is_dir():
		if file_name.ends_with(".png"):
			print(file_name)
			var texture := load(_TEXTURES_DIR + file_name) as Texture2D
			if texture:
				images.append(texture.get_image())
		#file_name = dir.get_next()
		
	dir.list_dir_end()

	if images.is_empty():
		push_error("No se encontraron imágenes")

	if _texture_array.create_from_images(images) != OK:
		push_error("Error creando Texture2DArray")
