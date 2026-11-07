extends Node

#FIXME Placeholder
const _TEXTURES_DIR := "res://placeholders/mazo/all_cards/"

var _texture_array := Texture2DArray.new()


func _ready() -> void:
	print("Hola")
	_create_textures()


func _create_textures():
	var images: Array[Image] = []
	
	var dir := DirAccess.open(_TEXTURES_DIR)

	if dir == null:
		push_error("Carpeta no encontrada")

	dir.list_dir_begin()
	var file_name := dir.get_next()

	while file_name != "":
		if not dir.current_is_dir():
			if file_name.ends_with(".png"):
				var texture := load(_TEXTURES_DIR + file_name) as Texture2D

				if texture:
					images.append(texture.get_image())
		file_name = dir.get_next()
	dir.list_dir_end()

	if images.is_empty():
		push_error("No se encontraron imágenes")

	var error := _texture_array.create_from_images(images)

	if error != OK:
		push_error("Error creando Texture2DArray")
