extends Control

#@onready var progress_bar: ProgressBar = $ProgressBar
#@export var next_scene_path: String

#var progress: Array[float] = []
const BASEMENT_SCENE := "uid://o2xwd4a126ke"


func _process(_delta: float) -> void:
	var b_scene := load(BASEMENT_SCENE)
	get_tree().change_scene_to_packed(b_scene)
	#ResourceLoader.load_threaded_request(next_scene_path)
#
#
#func _process(_delta: float) -> void:
	#var status = ResourceLoader.load_threaded_get_status(next_scene_path, progress)
	#
	#match status:
		#ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			#var pct = progress[0] * 100
			#progress_bar.value = pct
		#ResourceLoader.THREAD_LOAD_LOADED:
			#if visible:
				#var scene = ResourceLoader.load_threaded_get(next_scene_path)
				#get_tree().change_scene_to_packed(scene)
