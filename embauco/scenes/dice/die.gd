extends RigidBody3D

@export var raycasts_parent: Node
@onready var raycasts := raycasts_parent.get_children()
@onready var roll_sound_event : FmodEventEmitter3D = $RollEvent

@export var impulse_strength: float = 2.5
@export var spin_strength: float = 6.0
@export var lift_height: float = 0.2

var is_rolling: bool = false
var start_pos: Vector3
signal roll_finished(value: Card.Palos)


func _ready():
	start_pos = global_position


func _input(event):
	if event.is_action_pressed("die_roll") && !is_rolling:
		roll()


func roll():
	# Reset State
	sleeping = false
	freeze = false
	global_position = start_pos + Vector3.UP * lift_height
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	
	# Rotación inicial aleatoria
	transform.basis = Basis(Vector3.RIGHT, randf_range(0.0, TAU)) * transform.basis
	transform.basis = Basis(Vector3.UP, randf_range(0.0, TAU)) * transform.basis
	transform.basis = Basis(Vector3.FORWARD, randf_range(0.0, TAU)) * transform.basis
	
	# Impulso horizontal + ligero arco hacia arriba
	var dir = Vector3(
		randf_range(-1.0, 1.0),
		randf_range(0.15, 0.45),
		randf_range(-1.0, 1.0)
	).normalized()
	
	apply_central_impulse(dir * impulse_strength)
	
	# Giro aleatorio en 3 ejes
	var random_torque = Vector3(
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0),
		randf_range(-1.0, 1.0)
	).normalized() * spin_strength
	
	apply_torque_impulse(random_torque)
	
	is_rolling = true
	if roll_sound_event and roll_sound_event.has_method("play"):
		roll_sound_event.play()


func _on_sleeping_state_changed() -> void:
	if sleeping:
		var landed_on_side := false
		for raycast in raycasts:
			if raycast.is_colliding():
				roll_finished.emit(raycast.target_value)
				is_rolling = false
				landed_on_side = true
		# Si se queda de canto lo rolleamos de nuevo
		if !landed_on_side:
			roll()
