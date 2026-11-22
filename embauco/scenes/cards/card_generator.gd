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
	var mi3d := card.get_node("StandingModel/Front") as MeshInstance3D
	var mesh_object := mi3d.mesh as Mesh
	var material := mesh_object.surface_get_material(0) as Material
	
	material.set_shader_parameter("texture_array", _texture_array)
	material.set_shader_parameter("texture_index", index-1)
	
	mi3d = card.get_node("LayingModel/Front")
	mesh_object = mi3d.mesh
	material = mesh_object.surface_get_material(0)
	
	material.set_shader_parameter("texture_array", _texture_array)
	material.set_shader_parameter("texture_index", index-1)


func _create_textures() -> void:
	var images: Array[Image] = []
	var dir := DirAccess.open(_TEXTURES_DIR)

	if dir == null:
		push_error("Carpeta no encontrada: " + _TEXTURES_DIR)
		return

	var file_names := Array(dir.get_files())
	file_names.sort_custom(func(a, b):
		var id_a = int(a.get_slice("-", 0))
		var id_b = int(b.get_slice("-", 0))
		return id_a < id_b
	)

	var expected_size := Vector2i.ZERO

	for file_name in file_names:
		if not file_name.ends_with(".png"):
			continue
		
		var texture := load(_TEXTURES_DIR + file_name) as Texture2D
		
		if texture == null:
			push_error("No se pudo cargar la textura: " + file_name)
			return
		
		var image := texture.get_image()
		
		if image == null or image.is_empty():
			push_error("No se pudo obtener la imagen: " + file_name)
			return
		
		if image.is_compressed():
			if image.decompress() != OK:
				push_error("No se pudo descomprimir: " + file_name)
				return
		
		image.convert(Image.FORMAT_RGBA8)
		
		if images.is_empty():
			expected_size = image.get_size()
		elif image.get_size() != expected_size:
			push_error(
				"La imagen %s mide %s; se esperaba %s."
				% [file_name, image.get_size(), expected_size]
			)
			return
		
		if image.generate_mipmaps() != OK:
			push_error("No se pudieron generar mipmaps para: " + file_name)
			return
		
		#print(file_name, " - mipmaps: ", image.get_mipmap_count())
		images.append(image)
	
	if images.is_empty():
		push_error("No se encontraron imágenes PNG")
		return
	
	if _texture_array.create_from_images(images) != OK:
		push_error("Error creando Texture2DArray")
		return
	
	#print("Array de cartas creado con mipmaps")
