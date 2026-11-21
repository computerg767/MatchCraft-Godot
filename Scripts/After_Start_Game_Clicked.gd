extends Control

func _ready() -> void:
	_safe_connect("VBoxContainer/HBoxContainer/CraftGameButton", _on_craft_game_pressed)
	_safe_connect("VBoxContainer/HBoxContainer/ExsistingGameButton", _on_existing_game_pressed)
	_safe_connect("TopCenterButtons/ExitButton", _on_exit_pressed)
	_safe_connect("TopCenterButtons/BackButton", _on_back_pressed)

func _safe_connect(node_path: String, callable: Callable) -> void:
	var btn := get_node_or_null(node_path) as BaseButton
	if btn != null and not btn.pressed.is_connected(callable):
		btn.pressed.connect(callable)

func _on_existing_game_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_craft_game_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/after_craft_game_clicked.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/welcome_screen.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
