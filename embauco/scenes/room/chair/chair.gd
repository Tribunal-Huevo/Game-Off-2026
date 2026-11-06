extends StaticBody3D

@export var interaction_area: Area3D
@export var _sit_position: Marker3D

var nearby_players: Array[Player] = []
var occupant: Player = null
var standing_neck_y: float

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
		occupant.rotation.y = clampf(occupant.rotation.y, deg_to_rad(-45.0), deg_to_rad(45.0))

func _sit_down(player: Player) -> void:
	occupant = player
	standing_neck_y = player.neck.position.y
	player.current_chair = self
	player.global_position = _sit_position.global_position
	player.velocity = Vector3.ZERO
	player.neck.position.y = standing_neck_y - 0.6
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _stand_up() -> void:
	occupant.neck.position.y = standing_neck_y
	occupant.current_chair = null
	occupant = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_body_entered(body: Node3D) -> void:
	if body is Player and not nearby_players.has(body):
		nearby_players.append(body)

func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		nearby_players.erase(body)
