extends Area2D

@export var speed_boost = 2000.0

func _on_body_entered(body: Node2D) -> void:
	if Global.flippers_enabled and body.is_in_group("ball") and $Cooldown.is_stopped():
		$Cooldown.start()
		(body as RigidBody2D).linear_velocity += speed_boost * Vector2.from_angle(rotation - PI/2) - (body as RigidBody2D).linear_velocity.dot(Vector2.from_angle(rotation - PI/2)) * Vector2.from_angle(rotation - PI/2) * 0.8
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property($Booster, "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property($Booster, "scale", Vector2(1.0, 1.0), 0.1)
		tween.play()
		$Whoom.play()
