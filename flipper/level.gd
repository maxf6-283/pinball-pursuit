extends Node2D

var level: int = 0
var started: bool = false

@onready var ball_init_pos = $Ball.global_position

func add_score(points: int):
	$Camera/Ui.score_goal += points

func move_screens(n: int):
	level += n
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property($Camera, "position", Vector2(324, 500 - level * 1000), 1.0)

func next_screen():
	move_screens(1)
	$Camera/NextLevel.play()

func prev_screen():
	move_screens(-1)

func _ready() -> void:
	get_tree().paused = true
	$Camera/Ui.highscore = get_highscore();
	$Camera/Ui.recenter_highscore()
	$Camera/Ui.seconds_remaining = round($LevelTimer.wait_time)

func _input(event: InputEvent) -> void:
	if (not started) and (event is InputEventKey) and (event.is_pressed()):
		started = true
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property($Camera/Start, "position", Vector2(0, 500), 1.0)
		tween.parallel().tween_property($Camera/Start, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		tween.parallel().tween_property($Camera/Title, "position", Vector2(0, -500), 1.0)
		tween.parallel().tween_property($Camera/Title, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		$Camera/Ui.shrink_highscore_in_tween(tween, 1.0)
		tween.tween_callback(func():
			get_tree().paused = false
			$Camera/Start.hide()
			$Camera/Title.hide()
			$LevelTimer.start()
			$UiUpdateTimer.start()
			Global.flippers_enabled = true
			Global.can_get_points = true
			$Ball.global_position = ball_init_pos
			$Ball.linear_velocity = Vector2(0, 0)
			$Ball.angular_velocity = 0
			$Ball.freeze = false
		)
		tween.play()

func set_highscore(score):
	var file = FileAccess.open("user://highscore.txt", FileAccess.WRITE)
	file.store_line(str(score))

func get_highscore() -> int:
	if FileAccess.file_exists("user://highscore.txt"):
		var file = FileAccess.open("user://highscore.txt", FileAccess.READ)
		return int(file.get_line())
	else:
		return 0


func _on_level_timer_timeout() -> void:
	#lose control
	Global.flippers_enabled = false
	#stop ticking
	$Camera/Ui/Ticking.stop()
	$Ball.in_fall_mode = true


func _on_ui_update_timer_timeout() -> void:
	$Camera/Ui.seconds_remaining = round($LevelTimer.time_left)


func _on_ball_fell_all_the_way() -> void:
	Global.can_get_points = false
	set_highscore($Camera/Ui.highscore)
	$Camera/Ui.score_goal = 0
	$Camera/Start.show()
	$Camera/Title.show()
	$UiUpdateTimer.stop()
	$Ball.freeze = true
	$Camera/Ui.seconds_remaining = round($LevelTimer.wait_time)
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property($Camera/Start, "position", Vector2(0, 0), 1.0)
	tween.parallel().tween_property($Camera/Title, "position", Vector2(0, 0), 1.0)
	tween.parallel().tween_property($Camera/Title, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property($Camera/Start, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property($Ball, "global_position", ball_init_pos, 1.0)
	$Camera/Ui.grow_highscore_in_tween(tween, 1.0)
	tween.tween_callback(func():
		get_tree().paused = true
		$Ball.in_fall_mode = false
		started = false
	)
	tween.play()
