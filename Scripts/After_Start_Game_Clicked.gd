extends Control

var load_prebuilt_game = preload("res://Scenes/main.tscn")

func _ready():
	# Connect the "Craft Game" button
	$VBoxContainer/HBoxContainer/CraftGameButton.pressed.connect(_on_craft_game_pressed)
	# Connect the "Exsisting Game" button
	$VBoxContainer/HBoxContainer/ExsistingGameButton.pressed.connect(_on_exsisting_game_pressed)
	# Connect the "Exit" button
	$ExitButton.pressed.connect(_on_exit_pressed)
	
func _on_exit_pressed():
	get_tree().quit()

func _on_exsisting_game_pressed():
	var game_scene = load_prebuilt_game.instantiate()
	if get_tree().current_scene:
		get_tree().current_scene.queue_free()  # Remove the welcome screen
	get_tree().root.add_child(game_scene)  # Load the main game scene
	
func _on_craft_game_pressed():
	get_tree().quit()
	
