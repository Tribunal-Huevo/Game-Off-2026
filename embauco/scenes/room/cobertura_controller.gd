extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		SoundManager.set_global_cobertura(1.0)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		# Si el jugador está sentado en esta silla, ignoramos el evento de salida
		if "is_sitting" in body and body.is_sitting:
			return
		SoundManager.set_global_cobertura(0.0)
