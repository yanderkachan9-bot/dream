extends StaticBody3D

@export var plank_count: int = 20
@export var plank_size: Vector3 = Vector3(2.6, 0.25, 1.0)
@export var gap: float = 0.1
@export var wall_shorten_at_end: float = 4.5

func _ready() -> void:
	for i in range(plank_count):
		var z_pos: float = -i * (plank_size.z + gap)
		_add_plank(z_pos)
	_add_side_walls()
	_add_start_wall()

func _add_plank(z_pos: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = plank_size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = Vector3(0, 0, z_pos)
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = plank_size
	collision.shape = box_shape
	collision.position = Vector3(0, 0, z_pos)
	add_child(collision)

func _add_side_walls() -> void:
	var full_length: float = plank_count * (plank_size.z + gap)
	var wall_length: float = full_length - wall_shorten_at_end
	var start_edge: float = plank_size.z / 2.0
	var wall_height: float = 4.0

	for side in [-1, 1]:
		var wall := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.2, wall_height, wall_length)
		wall.shape = shape
		wall.position = Vector3(
			side * (plank_size.x / 2.0 + 0.1),
			wall_height / 2.0 - 0.3,
			start_edge - wall_length / 2.0
		)
		add_child(wall)

func _add_start_wall() -> void:
	var wall := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(plank_size.x + 0.4, 4.0, 0.2)
	wall.shape = shape
	wall.position = Vector3(0, 1.7, plank_size.z / 2.0 + 0.3)
	add_child(wall)
