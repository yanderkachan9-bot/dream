extends StaticBody3D

@export var radius: float = 7.2
@export var wall_width: float = 3.2
@export var wall_height: float = 6.0
@export var wall_thickness: float = 0.9

func _ready() -> void:
	var angles: Array = [0.8, 2.3, -0.8, -2.3]
	for angle in angles:
		_add_wall(angle)

func _add_wall(angle: float) -> void:
	var pos := Vector3(sin(angle) * radius, wall_height / 2.0 - 0.3, cos(angle) * radius)

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(wall_width, wall_height, wall_thickness)
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.rotation.y = angle
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	collision.position = pos
	collision.rotation.y = angle
	collision.shape = shape
	add_child(collision)
