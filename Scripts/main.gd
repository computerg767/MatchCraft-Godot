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
		printerr("ERROR: GridContainer for cards ($PanelContainer/GameManager) not found!")
		return
		
	# Clear existing children
	for child in grid.get_children():
		child.queue_free()
		
	# Instantiate and add new cards
	for value in values:
		var card_instance = card_scene.instantiate()
		if card_instance.has_method("set_value"):
			card_instance.set_value(value)
			# The card will now call back to this script to handle selection
			card_instance.card_pressed.connect(on_card_selected)
			grid.add_child(card_instance)
		else:
			printerr("ERROR: Instantiated card_scene does not have 'set_value' method.")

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
