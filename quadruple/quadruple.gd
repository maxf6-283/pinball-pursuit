extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		queue_free()
		Global.scoring_multiplier = 4
		var img = $Quadruple
		remove_child(img)
		get_parent().add_child(img)
		var tween = get_parent().create_tween()
		tween.tween_property(img, "scale", Vector2(2.0, 2.0), 1.0)
		tween.parallel().tween_property(img, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		tween.tween_callback(img.queue_free)
		tween.play()
		var powerup = $PowerUp
		remove_child(powerup)
		get_parent().add_child(powerup)
		powerup.play()
		powerup.finished.connect(func(): powerup.queue_free())
