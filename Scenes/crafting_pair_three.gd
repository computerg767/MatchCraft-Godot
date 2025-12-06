extends Control

func _ready():
	# Connect the "Exit" button
	$CenterContainer/TopCenterButtons/ExitButton.pressed.connect(_on_exit_pressed)
	# Connect the "Back" button
	$CenterContainer/TopCenterButtons/BackButton.pressed.connect(_on_back_pressed)

func _on_back_pressed():
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_amount_selection.tscn")

func _on_exit_pressed():
	get_tree().quit()
