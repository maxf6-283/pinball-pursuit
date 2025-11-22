extends RigidBody2D

var lower_limit = 1000

var cheat_mode = false

func _ready():
	$Roll.play()
	$Roll2.play(0.3)
	$Roll3.play(0.6)
	$Roll4.play(0.9)
	$Roll5.play(1.2)

func _physics_process(delta) -> void:
	if position.y > lower_limit:
		linear_velocity.y = min(-abs(linear_velocity.y), -700)
		if abs(linear_velocity.x) < 100:
			linear_velocity.x = linear_velocity.x / abs(linear_velocity.x) * 100
	
	if position.y < lower_limit - 1000:
		lower_limit -= 1000
		get_tree().get_first_node_in_group("scorable").next_screen()
		
	var volume = linear_velocity.length() / 1000
	var pitch = 0.5 + 0.5 * linear_velocity.length() / 1000
	
	$Roll.volume_linear = volume
	$Roll2.volume_linear = volume
	$Roll3.volume_linear = volume
	$Roll4.volume_linear = volume
	$Roll5.volume_linear = volume
	
	$Roll.pitch_scale = pitch
	$Roll2.pitch_scale = pitch
	$Roll3.pitch_scale = pitch
	$Roll4.pitch_scale = pitch
	$Roll5.pitch_scale = pitch
	
	if cheat_mode:
		var diff = get_global_mouse_position() - global_position
		linear_velocity += diff * delta * 10


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("collide"):
		$Hit.play(0.33)
		if body.is_in_group("scorecollide") and linear_velocity.length() > 100:
			get_tree().get_first_node_in_group("scorable").add_score(10)
			var new_label = $Label.duplicate();
			get_parent().add_child(new_label)
			new_label.visible = true
			new_label.global_position = global_position - new_label.size/2
			var score_tween = create_tween();
			score_tween.set_ease(Tween.EASE_IN_OUT)
			score_tween.tween_property(new_label, "position", new_label.position + Vector2(0, -100.0), 1.0)
			score_tween.parallel().tween_property(new_label, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
			score_tween.tween_callback(func(): new_label.queue_free())
			score_tween.play()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cheat_mode"):
		cheat_mode = not cheat_mode
		print("CHEAT MODE ENABLED")
