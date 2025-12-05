extends Control

var after_start_game_clicked_scene = preload("res://Scenes/after_start_game_clicked.tscn")

func _ready():
	# Connect the "Start Game" button
	$VBoxContainer/HBoxContainer/StartGameButton.pressed.connect(_on_start_game_pressed)
	# Connect the "Instructions" button
	$VBoxContainer/HBoxContainer/SettingsButton.pressed.connect(_on_instructions_pressed)
	# Connect the "Exit" button
	$ExitButton.pressed.connect(_on_exit_pressed)
	
	# Set the VBoxContainer height to 50% of the screen height (your original positioning)
	$VBoxContainer.anchor_top = 0
	$VBoxContainer.anchor_bottom = 1
	$VBoxContainer.offset_top = 0
	$VBoxContainer.offset_bottom = 0

func _on_start_game_pressed():
	var game_scene = after_start_game_clicked_scene.instantiate()
	if get_tree().current_scene:
		get_tree().current_scene.queue_free()  # Remove the welcome screen
	get_tree().root.add_child(game_scene)  # Load the main game scene

func _on_instructions_pressed():
	$SettingPopup.show()

func _on_exit_pressed():
	get_tree().quit()

func _on_SettingPopup_close_pressed():
	var popup_window = $SettingPopup # This is your Window node
	if popup_window is Window: # Good practice to confirm type
		popup_window.hide() # This is the preferred way to close/hide a Window
	else:
		# Fallback if it wasn't actually a Window, though you said it is
		popup_window.visible = false
