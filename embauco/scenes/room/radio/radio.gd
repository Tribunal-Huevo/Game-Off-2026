extends Node3D

@export var radio_event: Node 
@export var radio_loop_event: Node 
@export var radio_off_event: Node 

@export var _is_radio_active: bool = false 
# Provisional: borrar después
@export_range(5.0, 60.0) var min_wait_seconds: float 
@export_range(5.0, 120.0) var max_wait_seconds: float 
var random_wait : float

# Provisional: la idea es que sea una IA de eventos lo que haga ue se dispare la radio y luego mammon la apague
# play_radio_loop() y stop_radio_loop()
func _ready() -> void:
	random_wait = randf_range(min_wait_seconds, max_wait_seconds)

func _process(delta: float) -> void:
	random_wait -= delta
	if (random_wait <= 0) :
		play_radio()
		random_wait = randf_range(min_wait_seconds, max_wait_seconds)

# Eventos 3D
func play_radio() -> void:
	if radio_event and radio_event.has_method("play"):
		radio_event.play()

func play_radio_loop() -> void:
	if radio_loop_event and radio_loop_event.has_method("play"):
		radio_loop_event.play()
		_is_radio_active = true
		
func stop_radio_loop() -> void:
	if radio_off_event and radio_off_event.has_method("play"):
		radio_off_event.play()
	if radio_loop_event and radio_loop_event.has_method("stop"):
		radio_loop_event.stop()
	_is_radio_active = false
