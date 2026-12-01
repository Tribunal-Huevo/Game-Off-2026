extends Label

@export var file_path: String = "res://resources/Text/dialogo.txt"
@export var dialogue_root: CanvasItem # Opcional: el nodo contenedor del diálogo (ej. $"../..")

var wait_time: float = 0.05
var new_text: String

var is_writing := false
var skip_text := false
var _run_id: int = 0

signal dialogue_finished

func _ready() -> void:
	var imagen = $"../../BotonBasico"
	
	var alto_deseado = get_viewport_rect().size.y *0.4
	imagen.scale.y = alto_deseado / imagen.texture.get_height()
	
	if dialogue_root == null and get_parent() != null and get_parent().get_parent() is CanvasItem:
		dialogue_root = get_parent().get_parent() as CanvasItem
	start_dialogue()

func start_dialogue() -> void:
	_run_id += 1
	var current_run := _run_id
	skip_text = false
	is_writing = false
	text = ""
	visible = true
	if dialogue_root != null:
		dialogue_root.visible = true

	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		print("Error al abrir el archivo")
		return

	new_text = file.get_as_text()
	file.close()

	is_writing = true
	var i := 0

	while i < new_text.length():
		if current_run != _run_id or not is_inside_tree():
			return

		# Final del bloque
		if new_text[i] == "#":
			is_writing = false
			skip_text = false

			await get_tree().process_frame
			if current_run != _run_id or not is_inside_tree():
				return

			while not Input.is_action_just_pressed("ui_accept"):
				await get_tree().process_frame
				if current_run != _run_id or not is_inside_tree():
					return

			text = ""

			# Saltar salto de línea después del #
			if i + 1 < new_text.length():
				if new_text[i + 1] == "\r":
					i += 1
				if i + 1 < new_text.length() and new_text[i + 1] == "\n":
					i += 1

			is_writing = true
			i += 1
			continue

		# Si se ha pulsado Enter/ui_accept, escribir sin esperar
		if skip_text:
			text += new_text[i]
			i += 1
			continue

		# Escritura normal
		text += new_text[i]
		i += 1

		await get_tree().create_timer(wait_time).timeout

	if current_run == _run_id and is_inside_tree():
		is_writing = false
		if dialogue_root != null:
			dialogue_root.visible = false
			dialogue_finished.emit()
		else:
				visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		if is_writing:
			skip_text = true

func reset_dialogue() -> void:
	start_dialogue()


func _on_game_manager_game_reset() -> void:
	reset_dialogue()
