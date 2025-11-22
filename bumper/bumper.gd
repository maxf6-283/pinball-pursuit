extends AnimatableBody2D

@export var launch_velocity = 1000.0
@export var points: int = 1000

@onready var label_pos = $Label.position

func _ready() -> void:
	$Label.text = Global.str_num(points)
	$Label.position = -$Label.size/2

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		var tween: Tween = create_tween()
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property($Bumper, "scale", Vector2(1.2/4, 1.2/4), 0.1)
		tween.parallel().tween_property($Label, "scale", Vector2(1.2, 1.2), 0.1)
		tween.parallel().tween_property($Label, "position", label_pos * 1.2, 0.1)
		tween.tween_property($Bumper, "scale", Vector2(1.0/4, 1.0/4), 0.1)
		tween.parallel().tween_property($Label, "scale", Vector2(1.0, 1.0), 0.1)
		tween.parallel().tween_property($Label, "position", label_pos, 0.1)
		tween.play()
		(body as RigidBody2D).linear_velocity += (body.global_position - global_position).normalized() * launch_velocity * (1.0 if Global.flippers_enabled else 0.5)
		$Sound.play()
		
		var new_label = $Label.duplicate();
		add_child(new_label)
		new_label.z_index = 50
		if Global.scoring_multiplier != 1:
			new_label.text += " x" + str(Global.scoring_multiplier)
		var score_tween = create_tween();
		score_tween.set_ease(Tween.EASE_IN_OUT)
		score_tween.tween_property(new_label, "position", new_label.position + Vector2(0, -100.0), 1.0)
		score_tween.parallel().tween_property(new_label, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		score_tween.tween_callback(func(): new_label.queue_free())
		score_tween.play()
		
		get_tree().get_first_node_in_group("scorable").add_score(points * Global.scoring_multiplier)
	
