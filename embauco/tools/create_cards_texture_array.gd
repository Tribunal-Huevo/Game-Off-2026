@tool
class_name CreateCardsTextureArray
extends EditorScript

const TEXTURES_DIR := "res://assets/sprites/all_cards/"
const OUTPUT_PATH := "res://resources/card_texture_array.res"


func _run() -> void:
	print("Create Cards Textures Resource")
	_generate_texture_array()


func _generate_texture_array() -> void:
	var images: Array[Image] = []
	var dir := DirAccess.open(TEXTURES_DIR)
	
	if dir == null:
		push_error("Carpeta no encontrada: " + TEXTURES_DIR)
		return
	
	var file_names := Array(dir.get_files())
	
	file_names = file_names.filter(
		func(file_name: String) -> bool:
			return file_name.get_extension().to_lower() == "png"
	)
	
	file_names.sort_custom(
		func(a: String, b: String) -> bool:
			var id_a := int(a.get_basename().get_slice("-", 0))
			var id_b := int(b.get_basename().get_slice("-", 0))
			return id_a < id_b
	)
	
	var expected_size := Vector2i.ZERO
	
	for file_name in file_names:
		var texture := load(TEXTURES_DIR + file_name) as Texture2D
	
		if texture == null:
			push_error("No se pudo cargar: " + file_name)
			return
	
		var image := texture.get_image()
	
		if image == null or image.is_empty():
			push_error("Imagen inválida: " + file_name)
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
			push_error("No se pudieron generar mipmaps: " + file_name)
			return
	
		images.append(image)
	
	if images.is_empty():
		push_error("No se encontraron imágenes PNG.")
		return
	
	var texture_array := Texture2DArray.new()
	
	var error := texture_array.create_from_images(images)
	
	if error != OK:
		push_error("Error creando Texture2DArray.")
		return
	
	var save_error := ResourceSaver.save(
		texture_array,
		OUTPUT_PATH,
		ResourceSaver.FLAG_COMPRESS
	)
	
	if save_error != OK:
		push_error("Error guardando Texture2DArray: " + OUTPUT_PATH)
		return
	
	print(
		"Texture2DArray generado correctamente: ",
		OUTPUT_PATH,
		" (",
		images.size(),
		" capas)"
	)
