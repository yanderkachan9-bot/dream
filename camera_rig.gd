extends Node3D

@export var target_path: NodePath
@export var offset: Vector3 = Vector3(0, 3, 6)
@export var follow_speed: float = 5.0

var target: Node3D

func _ready() -> void:
	target = get_node(target_path)

func _process(delta: float) -> void:
	var desired_position: Vector3 = target.global_position + offset
	global_position = global_position.lerp(desired_position, follow_speed * delta)
	look_at(target.global_position + Vector3(0, 1, 0), Vector3.UP)
