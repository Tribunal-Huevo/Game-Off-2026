extends StaticBody3D

@export var interaction_area: Area3D
@export var _sit_position: Marker3D

var player: Player 
var occupant: Player = null # Para quitarle la colisión al player cuando se sienta etc
var standing_neck_y: float # Posición del cuello al estara de pie
var standing_position: Vector3
var standing_neck_pitch: float

# FIXME Lo que sea que Esco se ha cargado al meter el modelo nuevo esto está fixed ya
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

# H ,hacemos toggle de el jugador se sienta o se pone de pie
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_H and event.pressed and not event.echo:
		if is_instance_valid(occupant):
			_stand_up()
			get_viewport().set_input_as_handled()
		else:
			if is_instance_valid(player) and player.current_chair == null:
				_sit_down(player)
				get_viewport().set_input_as_handled()

# Limita giro horizontal
func _input(event: InputEvent) -> void:
	if is_instance_valid(occupant) and event is InputEventMouseMotion:
		occupant.rotate_y(-event.relative.x * occupant.MOUSE_SENS)
		var relative_yaw := wrapf(occupant.global_rotation.y - global_rotation.y, -PI, PI)
		occupant.global_rotation.y = global_rotation.y + clampf(relative_yaw, deg_to_rad(-45.0), deg_to_rad(45.0))


func _sit_down(player_to_sit: Player) -> void:
	occupant = player_to_sit
	
	#Guardar la posición y la cámara para restaurarlas cuando nos levantemos
	standing_neck_y = player_to_sit.neck.position.y
	standing_neck_pitch = player_to_sit.neck.rotation.x
	standing_position = player_to_sit.global_position
	
	player_to_sit.current_chair = self # Bool para sentarse o no
	player_to_sit.get_node("CollisionShape3D").set_deferred("disabled", true)
	
	# Colocamos al jugador en la silla y cámara hacia la mesa
	player_to_sit.global_position = _sit_position.global_position + Vector3.UP * 0.7
	player_to_sit.velocity = Vector3.ZERO
	player_to_sit.global_rotation.y = global_rotation.y
	player_to_sit.neck.rotation.x = deg_to_rad(-12.0)
	player_to_sit.neck.position.y = standing_neck_y - 0.6 # Al estar sentado
	# Cursor para interactuar con las cartas
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _stand_up() -> void:
	#Restaurar cámara etc
	occupant.neck.position.y = standing_neck_y
	occupant.neck.rotation.x = standing_neck_pitch
	occupant.global_position = standing_position
	occupant.get_node("CollisionShape3D").set_deferred("disabled", false)
	
	occupant.current_chair = null
	occupant = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player=body
	
	
func _on_body_exited(body: Node3D) -> void:
	if body == Player:
		player=null
