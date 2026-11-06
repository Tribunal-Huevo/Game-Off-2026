extends StaticBody3D

@export var interaction_area: Area3D
@export var _sit_position: Marker3D

var nearby_players: Array[Player] = []
var occupant: Player = null
var standing_neck_y: float # Posición del cuello al estara de pie
var standing_position: Vector3
var standing_neck_pitch: float

# Referencia histórica: el FIXME siguiente es anterior al arreglo de la silla.
# FIXME Lo que sea que Esco se ha cargado al meter el modelo nuevo
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_H and event.pressed and not event.echo:
		if is_instance_valid(occupant):
			_stand_up()
			get_viewport().set_input_as_handled()
		else:
			for player in nearby_players:
				if is_instance_valid(player) and player.current_chair == null:
					_sit_down(player)
					get_viewport().set_input_as_handled()
					break

func _input(event: InputEvent) -> void:
	if is_instance_valid(occupant) and event is InputEventMouseMotion:
		occupant.rotate_y(-event.relative.x * occupant.MOUSE_SENS)
		var relative_yaw := wrapf(occupant.global_rotation.y - global_rotation.y, -PI, PI)
		occupant.global_rotation.y = global_rotation.y + clampf(relative_yaw, deg_to_rad(-45.0), deg_to_rad(45.0))

func _sit_down(player: Player) -> void:
	occupant = player
	standing_neck_y = player.neck.position.y
	standing_neck_pitch = player.neck.rotation.x
	standing_position = player.global_position
	player.current_chair = self # Bool para sentarse o no
	player.get_node("CollisionShape3D").set_deferred("disabled", true)
	# Keep the capsule and camera above the stool, not inside its mesh.
	player.global_position = _sit_position.global_position + Vector3.UP * 0.7
	player.velocity = Vector3.ZERO
	player.global_rotation.y = global_rotation.y
	player.neck.rotation.x = deg_to_rad(-12.0)
	player.neck.position.y = standing_neck_y - 0.6 # Al estar sentado
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _stand_up() -> void:
	occupant.neck.position.y = standing_neck_y
	occupant.neck.rotation.x = standing_neck_pitch
	occupant.global_position = standing_position
	occupant.get_node("CollisionShape3D").set_deferred("disabled", false)
	occupant.current_chair = null
	occupant = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_body_entered(body: Node3D) -> void:
	if body is Player and not nearby_players.has(body):
		nearby_players.append(body)

func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		nearby_players.erase(body)
