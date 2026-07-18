extends StaticBody3D

@export var radius: float = 6.0
@export var pillar_width: float = 0.9
@export var pillar_height: float = 6.0
@export var gap_between_pillars: float = 4.5

func _ready() -> void:
	_add_pillar(-1)
	_add_pillar(1)
	_add_top_beam(1.0, pillar_height - 0.3)
	_add_top_beam(0.85, pillar_height + 1.0)

func _add_pillar(side: int) -> void:
	var pos := Vector3(side * gap_between_pillars / 2.0, pillar_height / 2.0 - 0.3, -radius)

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(pillar_width, pillar_height, pillar_width)
	mesh_instance.mesh = box
	mesh_instance.position = pos
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	collision.position = pos
	collision.shape = shape
	add_child(collision)

func _add_top_beam(width_scale: float, height: float) -> void:
	var pos := Vector3(0, height, -radius)

	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3((gap_between_pillars + pillar_width) * width_scale, 1.0, pillar_width)
	mesh_instance.mesh = box
	mesh_instance.position = pos
	add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	collision.position = pos
	collision.shape = shape
	add_child(collision)
