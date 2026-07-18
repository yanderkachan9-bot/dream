extends StaticBody3D

@export var length: float = 40.0
@export var width: float = 4.0
@export var height: float = 4.0

func _ready() -> void:
	_build_floor()
	_build_walls()
	_add_entrance_wall()

func _build_floor() -> void:
	var floor_mesh := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, 0.4, length)
	floor_mesh.mesh = mesh
	floor_mesh.position = Vector3(0, -0.2, -length / 2.0)
	floor_mesh.material_override = _mat(Color(0.85, 0.78, 0.68))
	add_child(floor_mesh)
	_add_collision(mesh.size, floor_mesh.position)

func _build_walls() -> void:
	for side in [-1, 1]:
		var wall := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.3, height, length)
		wall.mesh = mesh
		wall.position = Vector3(side * width / 2.0, height / 2.0 - 0.2, -length / 2.0)
		wall.material_override = _mat(Color(0.9, 0.85, 0.75))
		add_child(wall)
		_add_collision(mesh.size, wall.position)

func _add_entrance_wall() -> void:
	# Невидима стіна — лише колізія, без меша
	var size := Vector3(width + 0.4, height, 0.2)
	var pos := Vector3(0, height / 2.0 - 0.2, 0.5)
	_add_collision(size, pos)

func _add_collision(size: Vector3, pos: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.position = pos
	col.shape = shape
	add_child(col)

func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat
