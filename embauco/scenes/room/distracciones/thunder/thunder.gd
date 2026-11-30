extends Node3D

@export var rayo_emitter: Node 
@export var rayo_animation: AnimationPlayer 
const THUNDER_ANIMATIONS: Array[StringName] = [
	&"thunder_animation",
	&"thunder_animation_2",
	&"thunder_animation_3",
]

@export_range(5.0, 60.0) var min_wait_seconds: float 
@export_range(5.0, 120.0) var max_wait_seconds: float 
# Distancia mínima absoluta desde 0 (ej. 50 -> excluye entre -50 y 50)
@export_range(0.0, 100.0) var min_abs_x_position: float = 50.0
@export_range(100.0, 1000.0) var max_abs_x_position: float = 200.0
@export_range(0.0, 100.0) var min_abs_z_position: float = 50.0
@export_range(100.0, 1000.0) var max_abs_z_position: float = 200.0

var random_wait: float
var random_position: Vector3 

signal thunder_start

func _ready() -> void:
	random_wait = randf_range(min_wait_seconds, max_wait_seconds)

func _process(delta: float) -> void:
	random_wait -= delta
	if random_wait <= 0:
		var x_pos := _random_signed_range(min_abs_x_position, max_abs_x_position)
		var z_pos := _random_signed_range(min_abs_z_position, max_abs_z_position)
		random_position = Vector3(x_pos, 0.0, z_pos)
		
		#print("Rango X: ±[", min_abs_x_position, ", ", max_abs_x_position, "] | Rango Z: ±[", min_abs_z_position, ", ", max_abs_z_position, "]")
		#print("Random Thunder Position: ", random_position)
		
		global_position = random_position
		play_rayo()
		play_animation_rayo()
		random_wait = randf_range(min_wait_seconds, max_wait_seconds)
		emit_signal("thunder_start")

func _random_signed_range(min_abs: float, max_abs: float) -> float:
	# Asegura que min_abs no supere a max_abs
	var low := minf(min_abs, max_abs)
	var high := maxf(min_abs, max_abs)
	var sign_ := -1.0 if randf() < 0.5 else 1.0
	return sign_ * randf_range(low, high)

# Emitter 3D
func play_rayo() -> void:
	SoundManager.play_emitter3D(rayo_emitter)

func play_animation_rayo() -> void:
	if rayo_animation == null:
		return
	var anim_name: StringName = THUNDER_ANIMATIONS.pick_random()
	rayo_animation.play(anim_name)

func reset_thunder() -> void:
	random_wait = randf_range(min_wait_seconds, max_wait_seconds)
	if rayo_animation != null and rayo_animation.has_animation("RESET"):
		rayo_animation.play("RESET")

func _on_game_manager_game_reset() -> void:
	reset_thunder()
