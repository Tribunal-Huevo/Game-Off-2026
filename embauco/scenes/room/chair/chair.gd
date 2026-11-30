extends StaticBody3D

@export var interaction_area: Area3D
@export var _sit_position: Marker3D
@export var sit_on_start: bool = true

var player: Player
var occupant: Player = null
var standing_neck_y: float
var standing_position: Vector3
var standing_neck_pitch: float

var seated_neck_y: float
var seated_neck_pitch: float
var seated_global_y: float
var standing_fov: float

signal chair_interact(sit_down: bool)

func _ready() -> void:
	if interaction_area != null:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)

	if sit_on_start:
		await get_tree().process_frame
		var target_player := player
		if target_player == null and interaction_area != null:
			for body in interaction_area.get_overlapping_bodies():
				if body is Player:
					target_player = body
					player = body
					break
		if is_instance_valid(target_player):
			_sit_down(target_player)

func _sit_down(player_to_sit: Player) -> void:
	if not is_instance_valid(player_to_sit) or _sit_position == null:
		return

	occupant = player_to_sit
	standing_neck_y = occupant.neck.position.y
	standing_neck_pitch = occupant.neck.rotation.x
	standing_position = occupant.global_position

	var camera := occupant.neck.get_node_or_null("Camera3D") as Camera3D
	if camera != null:
		standing_fov = camera.fov
		camera.fov = 45.0

	occupant.current_chair = self
	occupant.is_sitting = true
	var col := occupant.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col != null:
		col.set_deferred("disabled", true)

	occupant.global_position = _sit_position.global_position + Vector3.UP * 0.7
	occupant.velocity = Vector3.ZERO

	seated_neck_y = standing_neck_y - 0.6
	seated_neck_pitch = deg_to_rad(-12.0)
	seated_global_y = global_rotation.y
	occupant.global_rotation.y = seated_global_y
	occupant.neck.rotation.x = seated_neck_pitch
	occupant.neck.position.y = seated_neck_y

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	chair_interact.emit(true)

func _stand_up() -> void:
	if not is_instance_valid(occupant):
		occupant = null
		return

	occupant.neck.position.y = standing_neck_y
	occupant.neck.rotation.x = standing_neck_pitch
	occupant.global_position = standing_position
	var col := occupant.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if col != null:
		col.set_deferred("disabled", false)

	occupant.current_chair = null
	occupant.is_sitting = false

	var camera := occupant.neck.get_node_or_null("Camera3D") as Camera3D
	if camera != null:
		camera.fov = standing_fov

	occupant = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	chair_interact.emit(false)

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player = body

func _on_body_exited(body: Node3D) -> void:
	if body == player:
		player = null

func get_seated_neck_y() -> float:
	return seated_neck_y

func get_seated_neck_pitch() -> float:
	return seated_neck_pitch

func get_seated_global_y() -> float:
	return seated_global_y

func reset_chair() -> void:
	var target: Player = occupant if is_instance_valid(occupant) else player
	if target == null and interaction_area != null:
		for body in interaction_area.get_overlapping_bodies():
			if body is Player:
				target = body
				player = body
				break

	if is_instance_valid(target) and _sit_position != null:
		occupant = target
		occupant.current_chair = self
		occupant.is_sitting = true
		occupant.velocity = Vector3.ZERO
		occupant.global_position = _sit_position.global_position + Vector3.UP * 0.7

		seated_neck_y = standing_neck_y - 0.6 if standing_neck_y != 0.0 else occupant.neck.position.y
		seated_neck_pitch = deg_to_rad(-12.0)
		seated_global_y = global_rotation.y
		occupant.global_rotation.y = seated_global_y
		occupant.neck.rotation.x = seated_neck_pitch
		occupant.neck.position.y = seated_neck_y

		var camera := occupant.neck.get_node_or_null("Camera3D") as Camera3D
		if camera != null:
			camera.fov = 45.0

		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		chair_interact.emit(true)


func _on_game_manager_game_reset() -> void:
	reset_chair()
