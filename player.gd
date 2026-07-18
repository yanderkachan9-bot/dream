extends CharacterBody3D

@export var speed: float = 4.0
@export var turn_speed: float = 8.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	var input_dir := Vector3.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.z = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	if input_dir.length() > 0:
		input_dir = input_dir.normalized()
		var target_angle: float = atan2(input_dir.x, input_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	velocity = input_dir * speed
	move_and_slide()
