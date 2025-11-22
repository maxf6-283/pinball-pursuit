extends Control

@export var score: int = 0:
	set(s):
		score = s
		$Score.text = Global.str_num(s)
		if s > highscore:
			highscore = s
@export var highscore: int:
	set(s):
		highscore = s
		$Highscore.text = "Highscore: " + Global.str_num(s)

@export var seconds_remaining: int = 60:
	set(s):
		seconds_remaining = s
		var seconds_str = str(seconds_remaining % 60)
		if seconds_str.length() < 2:
			seconds_str = "0" + seconds_str
		@warning_ignore("integer_division")
		$Time.text = str(seconds_remaining / 60) + ":" + seconds_str
		if s < 15:
			$TimeFlash.start()
			_on_time_flash_timeout()
			if not $Ticking.playing and s > 0:
				$Ticking.play()
				$Ticking.volume_linear = 0.01
				var tween = create_tween()
				tween.tween_property($Ticking, "volume_linear", 10.0, 0.5)
				tween.play()
		else:
			$TimeFlash.stop()
			$Ticking.stop()
			$Time.modulate = Color(1.0, 1.0, 1.0)

var score_goal = score

func _ready() -> void:
	score = 0

func recenter_highscore():
	$Highscore.size.x = 0
	$Highscore.position.x = 324 - $Highscore.size.x / 2
	
func _process(_delta) -> void:
	if score_goal > score:
		score += ceil((score_goal - score) * 0.5)
	else:
		score += floor((score_goal - score) * 0.5)

func shrink_highscore_in_tween(tween: Tween, duration: float) -> void:
	tween.parallel().tween_property($Highscore, "position", Vector2(8, 8), duration)
	tween.parallel().tween_property($Highscore, "scale", Vector2(0.4, 0.4), duration)
func grow_highscore_in_tween(tween: Tween, duration: float) -> void:
	$Highscore.scale = Vector2(1.0, 1.0)
	tween.parallel().tween_property($Highscore, "position", Vector2(324 - $Highscore.size.x / 2, 450), duration)
	$Highscore.scale = Vector2(0.4, 0.4)
	tween.parallel().tween_property($Highscore, "scale", Vector2(1.0, 1.0), duration)

func _on_time_flash_timeout() -> void:
	if $Time.modulate == Color(1.0, 1.0, 1.0):
		$Time.modulate = Color(1.0, 0.0, 0.0)
	else:
		$Time.modulate = Color(1.0, 1.0, 1.0)
