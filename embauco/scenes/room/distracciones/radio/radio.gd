extends Node3D

@export var radio_animator: AnimationPlayer
@export var radio_loop_emitter: SoundEmitter
@export var radio_off_emitter: SoundEmitter
#@export var radio_event: Node 
#@export var radio_loop_event: Node 
#@export var radio_off_event: Node 

@export var radio_loop_duration: float = 5.0
var _radio_timer: Timer

# Provisional: borrar después
@export_range(5.0, 60.0) var min_wait_seconds: float 
@export_range(5.0, 120.0) var max_wait_seconds: float 
var _random_wait : float

var _is_radio_active: bool = false 

signal radio_start

# Provisional: la idea es que sea una IA de eventos lo que haga ue se dispare la radio y luego mammon la apague
# play_radio_loop() y stop_radio_loop()
func _ready() -> void:
	_random_wait = randf_range(min_wait_seconds, max_wait_seconds)
	_radio_timer = Timer.new()
	_radio_timer.one_shot = true
	_radio_timer.wait_time = radio_loop_duration
	_radio_timer.timeout.connect(_on_radio_timer_timeout)
	radio_animator.play("RESET")
	add_child(_radio_timer)

func _process(delta: float) -> void:
	_random_wait -= delta
	if (_random_wait <= 0) :
		play_radio_default()
		_random_wait = randf_range(min_wait_seconds, max_wait_seconds)

# Eventos 3D
func play_radio_default() -> void:
	# Este evento en FMOD durante 5 segundos y luego se para simulando el loop y el off
	encender_radio(5.0)

func encender_radio(duracion : float = radio_loop_duration) -> void:
	SoundManager.play_emitter3D(radio_loop_emitter)
	_is_radio_active = true
	_radio_timer.start(duracion)
	radio_animator.play("radio_distraction_five_seconds")
	emit_signal("radio_start")


func apagar_radio() -> void:
	SoundManager.play_emitter3D(radio_off_emitter)
	SoundManager.stop_emitter3D(radio_loop_emitter)
	_is_radio_active = false

func _on_radio_timer_timeout() -> void:
	_is_radio_active = false
	apagar_radio()

func get_is_radio_active() -> bool:
	return _is_radio_active

func reset_radio() -> void:
	_is_radio_active = false
	if _radio_timer != null:
		_radio_timer.stop()
	_random_wait = randf_range(min_wait_seconds, max_wait_seconds)
	SoundManager.stop_emitter3D(radio_loop_emitter)
	SoundManager.stop_emitter3D(radio_off_emitter)
	if radio_animator != null and radio_animator.has_animation("RESET"):
		radio_animator.play("RESET")


func _on_game_manager_game_reset() -> void:
	reset_radio()
