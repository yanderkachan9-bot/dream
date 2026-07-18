extends Area3D

signal opened(text: String)
signal player_nearby(is_near: bool)

@export_multiline var story_text: String = "Спогад, який ще не написано..."
@export var frame_color: Color = Color(0.3, 0.2, 0.15)
@export var canvas_color: Color = Color(0.8, 0.75, 0.65)

var player_inside: bool = false

func _ready() -> void:
	add_to_group("paintings")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_build_visual()

func _build_visual() -> void:
	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(1.6, 2.0, 0.15)
	frame.mesh = frame_mesh
	frame.material_override = _mat(frame_color)
	add_child(frame)

	var canvas := MeshInstance3D.new()
	var canvas_mesh := BoxMesh.new()
	canvas_mesh.size = Vector3(1.3, 1.7, 0.05)
	canvas.mesh = canvas_mesh
	canvas.position = Vector3(0, 0, 0.1)
	canvas.material_override = _mat(canvas_color)
	add_child(canvas)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.5, 2.5, 2.0)
	collision.shape = shape
	add_child(collision)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_inside = true
		player_nearby.emit(true)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_inside = false
		player_nearby.emit(false)

func _process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact"):
		opened.emit(story_text)

func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat
