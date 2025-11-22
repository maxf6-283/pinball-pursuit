extends Control

@export var score: int = 0:
	set(s):
		score = s
		update_label()

var score_goal = score

func update_label():
	$Label.text = str(score)

func _ready() -> void:
	score = 0
	
func _process(_delta) -> void:
	score += ceil((score_goal - score) * 0.5)
