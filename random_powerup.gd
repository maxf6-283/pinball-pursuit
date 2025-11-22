extends Node2D

@export var bounce_weight = 1.0
const bounce = preload("res://bounce/bounce.tscn")

@export var quadruple_weight = 1.0
const quadruple = preload("res://quadruple/quadruple.tscn")

@export var multiball_weight = 1.0
const multiball = preload("res://multiball/multiball.tscn")

func create_powerup():
	for child in get_children():
		child.free()
	
	var r = randf_range(0, bounce_weight + quadruple_weight + multiball_weight)
	var to_instantiate;
	r -= bounce_weight
	if r < 0:
		to_instantiate = bounce
	else:
		r -= quadruple_weight
		if r < 0:
			to_instantiate = quadruple
		else:
			r -= multiball_weight
			if r < 0:
				to_instantiate = multiball
	if not to_instantiate:
		print("ERROR BAD BAD BAD")
		return # we should never get here
	
	add_child(to_instantiate.instantiate())
