extends Control

func _ready() -> void:
	_safe_connect("VBoxContainer/HBoxContainer/ExsistingCraftedGameButton", _on_existing_crafted_game_pressed)
	_safe_connect("VBoxContainer/HBoxContainer/CraftNewGameButton", _on_craft_new_game_pressed)
	_safe_connect("TopCenterButtons/ExitButton", _on_exit_pressed)
	_safe_connect("TopCenterButtons/BackButton", _on_back_pressed)

func _safe_connect(node_path: String, callable: Callable) -> void:
	var btn := get_node_or_null(node_path) as BaseButton
	if btn != null and not btn.pressed.is_connected(callable):
		btn.pressed.connect(callable)

func _on_existing_crafted_game_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_craft_new_game_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_amount_selection.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/after_start_game_clicked.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
