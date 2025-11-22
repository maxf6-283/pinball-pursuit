extends Node2D

func add_score(points: int):
	$Camera/Score.score_goal += points

func next_screen():
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Camera, "position", $Camera.position + Vector2(0, -1000), 1.0)
	$Camera/NextLevel.play()
