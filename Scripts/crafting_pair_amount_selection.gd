extends Control

func _ready():
	# Connect the "Three" button
	$VBoxContainer/HBoxContainer/ThreeButton.pressed.connect(_on_three_pressed)
	# Connect the "Four" button
	$VBoxContainer/HBoxContainer/FourButton.pressed.connect(_on_four_pressed)
	# Connect the "Five" button
	$VBoxContainer/HBoxContainer/FiveButton.pressed.connect(_on_five_pressed)
	# Connect the "Six" button
	$VBoxContainer/HBoxContainer2/SixButton.pressed.connect(_on_six_pressed)
	# Connect the "Seven" button
	$VBoxContainer/HBoxContainer2/SevenButton.pressed.connect(_on_seven_pressed)
	# Connect the "Eight" button
	$VBoxContainer/HBoxContainer2/EightButton.pressed.connect(_on_eight_pressed)
	# Connect the "Exit" button
	$TopCenterButtons/ExitButton.pressed.connect(_on_exit_pressed)
	# Connect the "Back" button
	$TopCenterButtons/BackButton.pressed.connect(_on_back_pressed)
	
func _on_exit_pressed():
	get_tree().quit()
	
func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/after_craft_game_clicked.tscn")

func _on_three_pressed():
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_three.tscn")
	
func _on_four_pressed():
	get_tree().quit()

func _on_five_pressed():
	get_tree().quit()

func _on_six_pressed():
	get_tree().quit()

func _on_seven_pressed():
	get_tree().quit()
	
func _on_eight_pressed():
	get_tree().quit()
