extends RigidBody2D

@export var node_b: PhysicsBody2D
@export var max_angle = 30
@export var min_angle = -30

func _ready() -> void:
	$PinJoint2D.node_b = node_b.get_path()

@export var P = 1000
@export var D = 20
@export var max_speed = 15

@export var flipped = false
var flipping = false

@export var mirrored = false

func a(theta):
	return wrapf(theta, -PI, PI) 

func _physics_process(delta):
	var target_angle = deg_to_rad(max_angle) if ((flipping and Global.flippers_enabled) == flipped) != mirrored else deg_to_rad(min_angle)
	# Rotate toward target using angular velocity
	var diff = a(target_angle - rotation)
	if a(rotation - deg_to_rad(max_angle)) > 0.01:
		rotation = a(deg_to_rad(max_angle))
		if angular_velocity > 0:
			if angular_velocity > 3:
				$Clack.play(0.1)
			angular_velocity = -0.75 * abs(angular_velocity)
	if a(rotation - deg_to_rad(min_angle)) < -0.01:
		rotation = a(deg_to_rad(min_angle))
		if angular_velocity < 0:
			if angular_velocity < -3:
				$Clack.play(0.1)
			angular_velocity = 0.75 * abs(angular_velocity)

	angular_velocity += diff * P * delta - angular_velocity * delta * D
	angular_velocity = clampf(angular_velocity, -max_speed, max_speed)

func _input(event):
	var event_name = "right_flip" if flipped else "left_flip"
	if event.is_action_pressed(event_name):
		flipping = true
	elif event.is_action_released(event_name):
		flipping = false


func _on_visible_on_screen_enabler_2d_screen_entered() -> void:
	$Clack.stop()
