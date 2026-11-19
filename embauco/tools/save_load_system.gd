class_name SaveLoadSystem
extends Resource

#const SAVE_GAME_PATH := "user://savegame.tres"

# Ejemplos
#export var character: Resource
#export var inventory: Resource
#export var map_name: String = ""
#export var inventory: Vector2 = Vector2.ZERO

#@export var settings_data: Resource

#func save_game() -> void:
	#ResourceSaver.save(self, SAVE_GAME_PATH)
#
#static func load_game() -> Resource:
	#if ResourceLoader.exists(SAVE_GAME_PATH):
		#return load(SAVE_GAME_PATH)
	#return null

const SAVE_PATH := "user://settings.tres"

static func save_settings(data: SettingsData) -> void:
	ResourceSaver.save(data, SAVE_PATH)

static func load_settings() -> SettingsData:
	if ResourceLoader.exists(SAVE_PATH):
		var loaded_data = load(SAVE_PATH)
		if loaded_data is SettingsData:
			return loaded_data
	# Si no existe o falla, devolvemos unos ajustes por defecto
	return SettingsData.new()
