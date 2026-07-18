extends Area3D

signal book_opened
signal player_nearby(is_near: bool)

var player_inside: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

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
		book_opened.emit()
