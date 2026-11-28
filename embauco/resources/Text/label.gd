extends Label

#@onready var audio = $"../../AudioStreamPlayer"
@export var file_path: String = "res://resources/Text/dialogo.txt"

var wait_time: float = 0.05
var new_text: String

var is_writing := false
var skip_text := false

func _ready():
	var file = FileAccess.open(file_path, FileAccess.READ)

	if file == null:
		print("Error al abrir el archivo")
		return

	new_text = file.get_as_text()
	file.close()

	text = ""
	is_writing = true

	var i = 0

	while i < new_text.length():

		# Final del bloque
		if new_text[i] == "#":
			is_writing = false
			skip_text = false

			await get_tree().process_frame

			while not Input.is_action_just_pressed("ui_accept"):
				await get_tree().process_frame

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

		# Si se ha pulsado Enter, escribir sin esperar
		if skip_text:
			text += new_text[i]
			i += 1
			continue

		# Escritura normal
		text += new_text[i]
		i += 1

		await get_tree().create_timer(wait_time).timeout

	is_writing = false
	$"../..".queue_free()


func _input(event):
	if event.is_action_pressed("ui_accept"):
		if is_writing:
			skip_text = true
