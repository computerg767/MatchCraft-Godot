extends Control

# Exported variables
@export var card_scene: PackedScene

# Game data
var values = ["A", "A", "B", "B", "C", "C", "D", "D",
			  "E", "E", "F", "F", "G", "G", "H", "H"]

# Game state
var selected_cards: Array[Node] = []
var is_processing: bool = false # Replaces is_checking_match for better control

# ======================
# Lifecycle Methods
# ======================
func _ready():
	connect_ui_buttons()
	values.shuffle()
	
	# Connect to window resize so we can adjust card sizes dynamically
	get_tree().root.size_changed.connect(_on_screen_resized)
	
	spawn_cards()

# ======================
# UI Connections
# ======================
func connect_ui_buttons():
	$TopCenterButtons/ExitButton.pressed.connect(_on_exit_pressed)
	$TopCenterButtons/PauseButton.pressed.connect(_on_pause_pressed)
	var setting_popup = $SettingPopup
	if setting_popup is Window:
		setting_popup.close_requested.connect(_on_SettingPopup_close_pressed)

# ======================
# Card Management
# ======================
func spawn_cards():
	var grid: GridContainer = $PanelContainer/GameManager
	if not grid:
		printerr("ERROR: GridContainer not found!")
		return
		
	# Clear existing
	for child in grid.get_children():
		child.queue_free()
		
	# Spawn
	for value in values:
		var card_instance = card_scene.instantiate()
		card_instance.add_to_group("cards")
		
		# Set value and connect
		if card_instance.has_method("set_value"):
			card_instance.set_value(value)
			card_instance.card_pressed.connect(on_card_selected)
			grid.add_child(card_instance)
	
	# Force an layout update immediately after spawning
	# We wait one frame for the Grid to calculate its initial state
	await get_tree().process_frame
	_update_card_layout()

# ======================
# NEW: Layout Management
# ======================
func _on_screen_resized():
	_update_card_layout()

# Listen for the Settings signal (You need to call this when dropdown changes)
func apply_shape_settings(index: int):
	GameSettings.card_shape_mode = index
	# Tell cards to update their internal logic
	get_tree().call_group("cards", "set_shape_mode", index)
	# Recalculate sizes to fit screen
	_update_card_layout()

func _update_card_layout():
	var grid: GridContainer = $PanelContainer/GameManager
	var cards = get_tree().get_nodes_in_group("cards")
	
	if cards.is_empty():
		return

	# 0 = Rectangle, 1 = Square
	if GameSettings.card_shape_mode == 0: # RECTANGLE
		# Reset grid to expand
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		
		# Reset cards to fill available space
		for card in cards:
			card.custom_minimum_size = Vector2.ZERO
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.size_flags_vertical = Control.SIZE_EXPAND_FILL
			
	elif GameSettings.card_shape_mode == 1: # SQUARE
		# 1. Get available screen space
		# We use the PanelContainer size if available, otherwise Viewport
		var available_size = $PanelContainer.size
		if available_size == Vector2.ZERO:
			available_size = get_viewport_rect().size
		
		# --- FIX FOR OVERLAP ---
		# Your buttons are 150px. We use 160px for a small buffer.
		# We multiply by 2 because centering splits the empty space between top and bottom.
		# Subtracting 320px ensures we have 160px of clear space at the top.
		var top_ui_height = 160.0 
		var usable_height = available_size.y - (top_ui_height * 2.0)
			
		# 2. Assume a 4x4 Grid (Standard for 16 cards)
		var columns = 4
		var rows = 4
		
		# 3. Calculate max possible width and height per card
		# Subtracting a little padding (e.g. 20px) to be safe
		var max_w = (available_size.x / columns) - 10
		var max_h = (usable_height / rows) - 10
		
		# Prevent negative sizes if window is very small
		if max_h < 50: max_h = 50 
		
		# 4. Pick the SMALLER of the two to ensure it fits both ways
		var side_length = min(max_w, max_h)
		
		# 5. Apply this size to the Grid and Cards
		# Shrink the grid so it centers nicely
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		
		for card in cards:
			card.custom_minimum_size = Vector2(side_length, side_length)
			# Tell card NOT to stretch, just be the size we told it
			card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			card.size_flags_vertical = Control.SIZE_SHRINK_CENTER

# ======================
# Match Logic (Centralized)
# ======================
func on_card_selected(card: Node):
	# If we are already processing a turn, or card is already revealed, do nothing.
	if is_processing or card.is_revealed or card.is_matched:
		return

	# Lock the board immediately
	is_processing = true
	
	selected_cards.append(card)
	card.reveal() # Tell the card to flip
	await card.flip_animation_finished # Wait for flip and TTS to finish

	# If only one card is selected, unlock the board for the next selection
	if selected_cards.size() == 1:
		is_processing = false
	# If two cards are selected, check for a match
	elif selected_cards.size() == 2:
		await get_tree().create_timer(0.5).timeout # Small delay before checking
		
		var card1 = selected_cards[0]
		var card2 = selected_cards[1]
		
		if card1.card_value == card2.card_value: # Match
			card1.disable_card()
			card2.disable_card()
			selected_cards.clear()
			is_processing = false # Unlock board for next turn
		else: # Mismatch
			card1.hide_card()
			card2.hide_card()
			# Wait for both cards to finish flipping back
			await card1.flip_animation_finished
			await card2.flip_animation_finished
			selected_cards.clear()
			is_processing = false # Unlock board for next turn

# ======================
# UI Event Handlers
# ======================
func _on_exit_pressed():
	get_tree().quit()

func _on_pause_pressed():
	var popup = $SettingPopup
	if popup:
		popup.show()

func _on_SettingPopup_close_pressed():
	var popup_window = $SettingPopup
	if popup_window is Window:
		popup_window.hide()
	elif popup_window:
		popup_window.visible = false
