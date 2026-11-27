extends Label

#@onready var audio = $"../../AudioStreamPlayer"
@export var file_path: String = "res://resources/Text/dialogo.txt"

var wait_time: float = 0.05
var new_text: String

func _ready():
	var file = FileAccess.open(file_path, FileAccess.READ)

	if file == null:
		print("Error al abrir el archivo")
		return

	new_text = file.get_as_text()
	file.close()

	text = ""

	for i in new_text.length():
		text += new_text[i]
		#TODO añadir que 
		await get_tree().create_timer(wait_time).timeout
