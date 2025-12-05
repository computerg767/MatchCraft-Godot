extends Control

func _ready():
	# Connect the "Exsisting Craft Game" button
	$VBoxContainer/HBoxContainer/ExsistingCraftedGameButton.pressed.connect(_on_exsisting_game_pressed)
	# Connect the "Craft New Game" button
	$VBoxContainer/HBoxContainer/CraftNewGameButton.pressed.connect(_on_craft_game_pressed)
	# Connect the "Exit" button
	$TopCenterButtons/ExitButton.pressed.connect(_on_exit_pressed)
	# Connect the "Back" button
	$TopCenterButtons/BackButton.pressed.connect(_on_back_pressed)
	
func _on_exit_pressed():
	get_tree().quit()

func _on_exsisting_game_pressed():
	get_tree().quit()
	
func _on_craft_game_pressed():
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_amount_selection.tscn")
	
func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/after_start_game_clicked.tscn")
