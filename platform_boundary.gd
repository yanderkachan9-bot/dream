extends StaticBody3D

@export var radius: float = 6.2
@export var segments: int = 20
@export var wall_height: float = 4.0
@export var entrance_gap_segments: int = 3

func _ready() -> void:
	_add_boundary()

func _add_boundary() -> void:
	var segment_length: float = (2.0 * PI * radius / segments) * 1.15
	var entrance_index: int = segments / 2
	var half_gap: int = entrance_gap_segments / 2

	for i in range(segments):
		
		if abs(i - entrance_index) <= half_gap:
			continue

		var angle: float = i * 2.0 * PI / segments
		var pos := Vector3(sin(angle) * radius, wall_height / 2.0 - 0.3, cos(angle) * radius)

		var wall := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(segment_length, wall_height, 0.3)
		wall.shape = shape
		wall.position = pos
		wall.rotation.y = angle
		add_child(wall)
