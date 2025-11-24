extends Area2D

var ball = preload("res://ball/ball.tscn")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		queue_free()
		var level = get_tree().get_first_node_in_group("scorable")
		var ball1 = ball.instantiate()
		var ball2 = ball.instantiate()
		level.add_child(ball1)
		level.add_child(ball2)
		level.extra_balls.append(ball1)
		level.extra_balls.append(ball2)
		ball1.position = body.position
		ball2.position = body.position
		ball1.linear_velocity = (body as RigidBody2D).linear_velocity.rotated(PI/2)
		ball2.linear_velocity = (body as RigidBody2D).linear_velocity.rotated(-PI/2)
		var img = $Multiball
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
