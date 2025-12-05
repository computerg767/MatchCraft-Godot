extends Control

func _ready():
	# Connect the "Craft Game" button
	$VBoxContainer/HBoxContainer/CraftGameButton.pressed.connect(_on_craft_game_pressed)
	# Connect the "Exsisting Game" button
	$VBoxContainer/HBoxContainer/ExsistingGameButton.pressed.connect(_on_exsisting_game_pressed)
	# Connect the "Exit" button
	$TopCenterButtons/ExitButton.pressed.connect(_on_exit_pressed)
	# Connect the "Back" button
	$TopCenterButtons/BackButton.pressed.connect(_on_back_pressed)
	
func _on_exit_pressed():
	get_tree().quit()

func _on_exsisting_game_pressed():
	# This handles everything: removing the old scene and adding the new one
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
	
func _on_craft_game_pressed():
	get_tree().change_scene_to_file("res://Scenes/after_craft_game_clicked.tscn")
	
func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/welcome_screen.tscn")
