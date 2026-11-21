extends Control

func _ready() -> void:
	_safe_connect("VBoxContainer/HBoxContainer/ThreeButton", _on_pair_count_selected.bind(3))
	_safe_connect("VBoxContainer/HBoxContainer/FourButton", _on_pair_count_selected.bind(4))
	_safe_connect("VBoxContainer/HBoxContainer/FiveButton", _on_pair_count_selected.bind(5))
	_safe_connect("VBoxContainer/HBoxContainer2/SixButton", _on_pair_count_selected.bind(6))
	_safe_connect("VBoxContainer/HBoxContainer2/SevenButton", _on_pair_count_selected.bind(7))
	_safe_connect("VBoxContainer/HBoxContainer2/EightButton", _on_pair_count_selected.bind(8))
	_safe_connect("TopCenterButtons/ExitButton", _on_exit_pressed)
	_safe_connect("TopCenterButtons/BackButton", _on_back_pressed)

func _safe_connect(node_path: String, callable: Callable) -> void:
	var btn := get_node_or_null(node_path) as BaseButton
	if btn != null and not btn.pressed.is_connected(callable):
		btn.pressed.connect(callable)

func _on_pair_count_selected(pair_count: int) -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "selected_pair_count" in settings:
		settings.selected_pair_count = pair_count
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_three.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/after_craft_game_clicked.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
