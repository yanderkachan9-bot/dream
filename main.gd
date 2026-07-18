extends Node3D

@onready var book_pedestal: Area3D = $BookPedestal
@onready var main_menu: CanvasLayer = $MainMenu
@onready var start_buttons: VBoxContainer = $MainMenu/Panel/StartButtons
@onready var pause_buttons: VBoxContainer = $MainMenu/Panel/PauseButtons
@onready var new_game_button: Button = $MainMenu/Panel/StartButtons/NewGameButton
@onready var load_game_button: Button = $MainMenu/Panel/StartButtons/LoadGameButton
@onready var start_exit_button: Button = $MainMenu/Panel/StartButtons/ExitButton2
@onready var continue_button: Button = $MainMenu/Panel/PauseButtons/ContinueButton
@onready var save_button: Button = $MainMenu/Panel/PauseButtons/Save
@onready var pause_exit_button: Button = $MainMenu/Panel/PauseButtons/ExitButton
@onready var fade_rect: ColorRect = $Fade/FadeRect
@onready var interact_prompt: Label = $HUD/InteractPrompt
@onready var fragment_counter: Label = $HUD/FragmentCounter

var game_started: bool = false
var is_transitioning: bool = false

func _ready() -> void:
	book_pedestal.book_opened.connect(_on_book_opened)
	book_pedestal.player_nearby.connect(_on_player_nearby)

	new_game_button.pressed.connect(_on_new_game_pressed)
	load_game_button.pressed.connect(_on_load_game_pressed)
	start_exit_button.pressed.connect(_on_exit_pressed)

	continue_button.pressed.connect(_on_continue_pressed)
	save_button.pressed.connect(_on_save_pressed)
	pause_exit_button.pressed.connect(_on_exit_pressed)

	GameManager.fragment_collected.connect(_on_fragment_collected)

func _unhandled_input(event: InputEvent) -> void:
	if game_started and not is_transitioning and Input.is_action_just_pressed("ui_cancel"):
		if main_menu.visible:
			await _fade_and_run(func(): main_menu.visible = false)
		else:
			await _fade_and_run(func():
				start_buttons.visible = false
				pause_buttons.visible = true
				main_menu.visible = true
			)

func _fade_and_run(mid_action: Callable) -> void:
	is_transitioning = true

	var tween_in := create_tween()
	tween_in.tween_property(fade_rect, "color:a", 1.0, 0.5)
	await tween_in.finished

	mid_action.call()

	var tween_out := create_tween()
	tween_out.tween_property(fade_rect, "color:a", 0.0, 0.5)
	await tween_out.finished

	is_transitioning = false

func _on_player_nearby(is_near: bool) -> void:
	if not game_started:
		interact_prompt.visible = is_near

func _on_book_opened() -> void:
	if game_started:
		return

	interact_prompt.visible = false
	await _fade_and_run(func():
		start_buttons.visible = true
		pause_buttons.visible = false
		main_menu.visible = true
	)

func _on_new_game_pressed() -> void:
	game_started = true
	main_menu.visible = false

func _on_load_game_pressed() -> void:
	print("Завантаження (поки що заглушка — реалізуємо у Фазі 4)")

func _on_continue_pressed() -> void:
	main_menu.visible = false

func _on_save_pressed() -> void:
	print("Гру збережено (поки що заглушка)")

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_fragment_collected(count: int) -> void:
	fragment_counter.text = "Фрагменти: %d/12" % count
