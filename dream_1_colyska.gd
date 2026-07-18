extends Node3D

@export var room_half_width: float = 20.0
@export var room_entrance_z: float = 10.0
@export var room_back_z: float = -30.0
@export var room_wall_height: float = 40.0
@export var door_width: float = 4.0
@export var door_height: float = 5.0

var interact_prompt: Label
var dialogue_panel: Panel
var dialogue_label: Label
var item_prompt: Label
var fade_rect: ColorRect

var dialogue_open: bool = false
var returning: bool = false

func _ready() -> void:
	_build_environment()
	_build_floor()
	_build_giant_chair()
	_build_giant_table()
	_build_cradle()
	_build_walls()
	_connect_ui_and_signals()

func _connect_ui_and_signals() -> void:
	interact_prompt = find_child("InteractPrompt", true, false)
	dialogue_panel = find_child("DialoguePanel", true, false)
	dialogue_label = find_child("DialogueLabel", true, false)
	item_prompt = find_child("ItemPrompt", true, false)
	fade_rect = find_child("FadeRect", true, false)

	if dialogue_panel:
		dialogue_panel.visible = false
	if item_prompt:
		item_prompt.visible = false

	for painting in get_tree().get_nodes_in_group("paintings"):
		painting.opened.connect(_on_painting_opened)
		painting.player_nearby.connect(_on_painting_nearby)

	var collectible: Area3D = find_child("Collectible", true, false)
	if collectible:
		collectible.player_nearby.connect(_on_item_nearby)
		collectible.collected.connect(_on_item_collected)

func _unhandled_input(event: InputEvent) -> void:
	if dialogue_open and Input.is_action_just_pressed("ui_cancel"):
		dialogue_panel.visible = false
		dialogue_open = false

func _on_painting_nearby(is_near: bool) -> void:
	if not dialogue_open and interact_prompt:
		interact_prompt.visible = is_near

func _on_painting_opened(text: String) -> void:
	if dialogue_label:
		dialogue_label.text = text
	if dialogue_panel:
		dialogue_panel.visible = true
	if interact_prompt:
		interact_prompt.visible = false
	dialogue_open = true

func _on_item_nearby(is_near: bool) -> void:
	if item_prompt:
		item_prompt.visible = is_near

func _on_item_collected() -> void:
	if returning:
		return
	returning = true
	if item_prompt:
		item_prompt.visible = false

	if fade_rect:
		var tween := create_tween()
		tween.tween_property(fade_rect, "color:a", 1.0, 0.8)
		await tween.finished

	GameManager.collect_fragment()
	get_tree().change_scene_to_file("res://main.tscn")

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.95, 0.87, 0.75)
	env.fog_enabled = false
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.93, 0.82)
	env.ambient_light_energy = 1.1

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var light := DirectionalLight3D.new()
	light.light_color = Color(1.0, 0.95, 0.85)
	light.light_energy = 1.0
	light.rotation_degrees = Vector3(-50, -20, 0)
	add_child(light)

func _build_floor() -> void:
	var floor_mesh := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(40, 0.4, 40)
	floor_mesh.mesh = mesh
	floor_mesh.position = Vector3(0, -0.2, -10)
	floor_mesh.material_override = _mat(Color(0.93, 0.84, 0.68))
	add_child(floor_mesh)

	var floor_body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	col.shape = shape
	col.position = floor_mesh.position
	floor_body.add_child(col)
	add_child(floor_body)

func _build_giant_chair() -> void:
	var chair := StaticBody3D.new()
	add_child(chair)

	var seat := MeshInstance3D.new()
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(4, 0.6, 4)
	seat.mesh = seat_mesh
	seat.position = Vector3(-8, 2, -8)
	seat.material_override = _mat(Color(0.82, 0.42, 0.3))
	chair.add_child(seat)
	_add_collision(chair, seat_mesh.size, seat.position)

	var back := MeshInstance3D.new()
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(4, 5, 0.6)
	back.mesh = back_mesh
	back.position = Vector3(-8, 4.5, -10)
	back.material_override = _mat(Color(0.82, 0.42, 0.3))
	chair.add_child(back)
	_add_collision(chair, back_mesh.size, back.position)

func _build_giant_table() -> void:
	var table := StaticBody3D.new()
	add_child(table)

	var top := MeshInstance3D.new()
	var top_mesh := CylinderMesh.new()
	top_mesh.top_radius = 3.0
	top_mesh.bottom_radius = 3.0
	top_mesh.height = 0.4
	top.mesh = top_mesh
	top.position = Vector3(7, 3, -5)
	top.material_override = _mat(Color(0.78, 0.58, 0.32))
	table.add_child(top)
	_add_collision(table, Vector3(6, 0.4, 6), top.position)

	var leg := MeshInstance3D.new()
	var leg_mesh := CylinderMesh.new()
	leg_mesh.top_radius = 0.5
	leg_mesh.bottom_radius = 0.6
	leg_mesh.height = 3.0
	leg.mesh = leg_mesh
	leg.position = Vector3(7, 1.5, -5)
	leg.material_override = _mat(Color(0.6, 0.42, 0.24))
	table.add_child(leg)
	_add_collision(table, Vector3(1.0, 3.0, 1.0), leg.position)

func _build_cradle() -> void:
	var cradle := StaticBody3D.new()
	add_child(cradle)

	var body := MeshInstance3D.new()
	var body_mesh := CylinderMesh.new()
	body_mesh.top_radius = 2.5
	body_mesh.bottom_radius = 1.8
	body_mesh.height = 2.5
	body.mesh = body_mesh
	body.position = Vector3(-2, 1.2, -18)
	body.material_override = _mat(Color(0.88, 0.86, 0.92))
	cradle.add_child(body)
	_add_collision(cradle, Vector3(5.0, 2.5, 5.0), body.position)

func _build_walls() -> void:
	var wall_length: float = room_entrance_z - room_back_z

	_add_wall(
		Vector3(-room_half_width, room_wall_height / 2.0 - 0.2, (room_entrance_z + room_back_z) / 2.0),
		Vector3(0.3, room_wall_height, wall_length)
	)
	_add_wall(
		Vector3(room_half_width, room_wall_height / 2.0 - 0.2, (room_entrance_z + room_back_z) / 2.0),
		Vector3(0.3, room_wall_height, wall_length)
	)
	_add_wall(
		Vector3(0, room_wall_height / 2.0 - 0.2, room_back_z),
		Vector3(room_half_width * 2.0, room_wall_height, 0.3)
	)
	_build_front_wall()

func _build_front_wall() -> void:
	var door_half: float = door_width / 2.0
	var segment_width: float = room_half_width - door_half

	_add_wall(
		Vector3(-(door_half + segment_width / 2.0), room_wall_height / 2.0 - 0.2, room_entrance_z),
		Vector3(segment_width, room_wall_height, 0.3)
	)
	_add_wall(
		Vector3(door_half + segment_width / 2.0, room_wall_height / 2.0 - 0.2, room_entrance_z),
		Vector3(segment_width, room_wall_height, 0.3)
	)

	var lintel_height: float = room_wall_height - door_height
	_add_wall(
		Vector3(0, door_height + lintel_height / 2.0 - 0.2, room_entrance_z),
		Vector3(door_width, lintel_height, 0.3)
	)

func _add_wall(pos: Vector3, size: Vector3) -> void:
	var wall_body := StaticBody3D.new()
	add_child(wall_body)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = _mat(Color(0.9, 0.85, 0.75))
	wall_body.add_child(mesh_instance)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.position = pos
	col.shape = shape
	wall_body.add_child(col)

func _add_collision(parent: StaticBody3D, size: Vector3, pos: Vector3) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = pos
	parent.add_child(col)

func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat
