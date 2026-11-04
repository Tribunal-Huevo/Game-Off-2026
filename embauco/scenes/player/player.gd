extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENS: float = 0.01

@onready var neck: Node3D = $Neck
@onready var standing_neck_y:float = neck.position.y # Posición del cuello al estara de pie
@onready var sitting_neck_y:float = neck.position.y - 0.6 # Al estar sentado

var _is_playing: bool = false # Bool para sentarse o no
var nearby_chair:StaticBody3D = null

func _input(event: InputEvent) -> void:
	# Toggle para sentarse/ponerse de pie
	if event is InputEventKey:
		if event.keycode == KEY_H and event.pressed and not event.echo:
			if _is_playing:
				_is_playing = false
			elif nearby_chair != null:
				global_position = nearby_chair.get_sit_position()
				_is_playing = true
			if _is_playing:
				neck.position.y=sitting_neck_y
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			else:
				neck.position.y=standing_neck_y
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if event is InputEventMouseMotion:
		var mouse_motion: Vector2 = event.relative
		rotate_y(-(mouse_motion.x * MOUSE_SENS))
		if _is_playing:
			rotation.y = clampf(rotation.y, deg_to_rad(-45.0), deg_to_rad(45.0))
		neck.rotate_x(-(mouse_motion.y) * MOUSE_SENS)
		neck.rotation.x = deg_to_rad(clamp(rad_to_deg(neck.rotation.x), -90, 50))

func _physics_process(delta: float) -> void:
	
	if _is_playing:
		velocity.x=0.0
		velocity.z=0.0
		move_and_slide()
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backwards")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
