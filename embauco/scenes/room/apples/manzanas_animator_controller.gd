extends Node3D

@export var manzanas_animator : AnimationPlayer

func _ready() -> void:
	manzanas_animator.play("RESET")

func _on_table_turn_resolved(player_score: int, mammon_score: int, player_won: bool, player_lives: int, mammon_lives: int) -> void:
	if player_won :
		match mammon_lives :
			2:
				manzanas_animator.play("BocadoMammon_1")
			1:
				manzanas_animator.play("BocadoMammon_2")
			0:
				manzanas_animator.play("BocadoMammon_3")
	else :
		match player_lives :
			2:
				manzanas_animator.play("BocadoPlayer_1")
			1:
				manzanas_animator.play("BocadoPlayer_2")
			0:
				manzanas_animator.play("BocadoPlayer_3")

func _on_table_manzanas_setup() -> void:
	manzanas_animator.play("RESET")


func _on_table_player_caught(caught: bool, player_lives: int) -> void:
	if caught:
		match player_lives :
			2:
				manzanas_animator.play("BocadoPlayer_1")
			1:
				manzanas_animator.play("BocadoPlayer_2")
			0:
				manzanas_animator.play("BocadoPlayer_3")
