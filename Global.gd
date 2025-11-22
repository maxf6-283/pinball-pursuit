extends Node

var flippers_enabled = false
var can_get_points = false
var ball_count = 0
var lower_limit = 1000
var scoring_multiplier: int = 1

func str_num(number: int) -> String:
	var num_str: String = str(abs(number))
	var result: String = ""
	var count: int = 0

	for i in range(num_str.length() - 1, -1, -1):
		result = num_str[i] + result
		count += 1
		if count % 3 == 0 and i != 0:
			result = "," + result

	if number < 0:
		result = "-" + result

	return result
