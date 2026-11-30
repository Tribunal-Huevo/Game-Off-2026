extends Node3D

@export var bell_emitter: Node
@export var bell_animator_controller: AnimationPlayer
@export var ray_length: float = 1.0
@export var collision_mask: int = 1
var player : Player

signal bell_touched

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		push_warning("No se encontró ningún nodo en el grupo 'player'")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_trigger_raycast()

func _trigger_raycast() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return

	# Dsde el puntero del ratón 
	var screen_pos := get_viewport().get_mouse_position()

	# O con mirilla en el centro de la pantalla
	# var viewport_size := get_viewport().get_visible_rect().size
	# var screen_pos := viewport_size * 0.5

	var origin := camera.project_ray_origin(screen_pos)
	var direction := camera.project_ray_normal(screen_pos)
	var end := origin + direction * ray_length

	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, end, collision_mask)
	# Si usamos Area3D en lugar de StaticBody3D, activar collide_with_areas:
	query.collide_with_areas = true

	var result := space_state.intersect_ray(query)
	if result.is_empty():
		return

	var collider: Object = result["collider"]
	# Comprueba si el impacto pertenece a este objeto Bell (o a un hijo suyo)
	if collider == self or is_ancestor_of(collider):
		_on_bell_clicked()

func _on_bell_clicked() -> void:
	if player.play_current_cards():
		bell_touched.emit()
		#animacion y sonido
		bell_emitter.play()
		bell_animator_controller.play("touch")


func interact():
	_on_bell_clicked()
