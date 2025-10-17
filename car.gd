extends CharacterBody3D

@export var speed := 20.0
@export var rotation_speed := 2.0  # radians per second
@export var acceleration := 10.0   # forward/backward acceleration
@export var turn_acceleration := 5.0  # rotation acceleration

var current_forward := 0.0
var current_turn := 0.0

func _physics_process(delta: float) -> void:
	# Input
	var target_forward := Input.get_action_strength("forward") - Input.get_action_strength("backward")
	var target_turn := Input.get_action_strength("left") - Input.get_action_strength("right")
	
	# Smooth forward/backward acceleration
	current_forward = lerp(current_forward, target_forward, delta * acceleration)
	
	# Smooth turning acceleration
	current_turn = lerp(current_turn, target_turn, delta * turn_acceleration)
	
	# Move forward/backward
	if current_forward != 0:
		velocity = -global_transform.basis.z * current_forward * speed
	else:
		velocity = Vector3.ZERO
	
	move_and_slide()
	
	# Rotate left/right
	rotation.y += current_turn * rotation_speed * delta
	
	# Adjust height to terrain
	if get_parent().terrain_map:
		var y = Utils.srgb_to_linear(get_parent().terrain_map.get_pixel(position.x, position.z).r) * 255.0
		position.y = lerp(position.y, y, delta * 20.0)
		
	print(velocity.length())
