extends Node2D

var level: int = 0
var started: bool = false

@onready var ball_init_pos = $Ball.global_position

var score_clone: Node
var extra_balls: Array[Node] = []

@onready var main_ball = $Ball

enum Flipper {
	LEFT,
	RIGHT
}
@export var reset_code: Array[Flipper] = [Flipper.LEFT, Flipper.LEFT, Flipper.RIGHT, Flipper.RIGHT]
var reset_progress: int = 0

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
	for powerup in $Powerups.get_children():
		if powerup.create_powerup:
			powerup.create_powerup()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_flip"):
		if reset_progress < reset_code.size():
			if reset_code[reset_progress] == Flipper.LEFT:
				reset_progress += 1
			else:
				reset_progress = 0
		#TODO begin resetting

	if event.is_action_pressed("right_flip"):
		if reset_progress < reset_code.size():
			if reset_code[reset_progress] == Flipper.RIGHT:
				reset_progress += 1
			else:
				reset_progress = 0
			
	if (not started) and (event is InputEventKey) and (event.is_pressed()):
		started = true
		var tween = create_tween()
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property($Camera/Start, "position", Vector2(0, 500), 1.0)
		tween.parallel().tween_property($Camera/Start, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		tween.parallel().tween_property($Camera/Credit, "position", Vector2(-324, 432+500), 1.0)
		tween.parallel().tween_property($Camera/Credit, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		tween.parallel().tween_property($Camera/Title, "position", Vector2(0, -500), 1.0)
		tween.parallel().tween_property($Camera/Title, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		tween.parallel().tween_property($Camera/ColorRect, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		if score_clone:
			tween.parallel().tween_property(score_clone, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)
		$Camera/Ui.shrink_highscore_in_tween(tween, 1.0)
		tween.tween_callback(func():
			get_tree().paused = false
			$Camera/Start.hide()
			$Camera/Credit.hide()
			$Camera/Title.hide()
			$LevelTimer.start()
			$UiUpdateTimer.start()
			Global.flippers_enabled = true
			Global.can_get_points = true
			main_ball.global_position = ball_init_pos
			main_ball.freeze = false
			main_ball.linear_velocity = Vector2(0, 0)
			main_ball.angular_velocity = 0
			if score_clone:
				score_clone.queue_free()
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
	main_ball.in_fall_mode = true
	for ball in extra_balls:
		ball.in_fall_mode = true
	$Camera/Bell.play()


func _on_ui_update_timer_timeout() -> void:
	$Camera/Ui.seconds_remaining = round($LevelTimer.time_left)


func _on_ball_fell_all_the_way() -> void:
	if not Global.can_get_points:
		return
	Global.can_get_points = false
	set_highscore($Camera/Ui.highscore)
	score_clone = $Camera/Ui/Score.duplicate()
	$Camera.add_child(score_clone)
	score_clone.global_position = $Camera/Ui/Score.global_position
	score_clone.z_index = 100
	$Camera/Ui.score_goal = 0
	$Camera/Start.show()
	$Camera/Credit.show()
	$Camera/Title.show()
	$UiUpdateTimer.stop()
	main_ball.freeze = true
	for ball in extra_balls:
		ball.queue_free()
	extra_balls = []
	for powerup in $Powerups.get_children():
		if powerup.create_powerup:
			powerup.create_powerup()
	$Camera/Ui.seconds_remaining = round($LevelTimer.wait_time)
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property($Camera/Start, "position", Vector2(0, 0), 1.0)
	tween.parallel().tween_property($Camera/Credit, "position", Vector2(-324, 432), 1.0)
	tween.parallel().tween_property($Camera/Title, "position", Vector2(0, 0), 1.0)
	tween.parallel().tween_property($Camera/Title, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property($Camera/Start, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property($Camera/Credit, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property($Camera/ColorRect, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	tween.parallel().tween_property(main_ball, "global_position", ball_init_pos, 1.0)
	tween.parallel().tween_property(score_clone, "position", score_clone.position + Vector2(0, 350), 1.0)
	$Camera/Ui.grow_highscore_in_tween(tween, 1.0)
	tween.tween_callback(func():
		get_tree().paused = true
		main_ball.in_fall_mode = false
		started = false
	)
	tween.play()

func ball_deleted(ball: Node) -> void:
	if ball == main_ball:
		main_ball = extra_balls.pop_front()
		main_ball.fell_all_the_way.connect(_on_ball_fell_all_the_way)
	else:
		extra_balls = extra_balls.filter(func(b): return b != ball)
