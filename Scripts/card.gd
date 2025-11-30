extends Button

# Signals
signal flip_animation_finished
signal card_pressed(card) # Notify main script when this card is pressed

# Card properties
var card_value = ""
var is_revealed = false
var is_matched = false
var is_flipping = false

# UI references
@onready var label: Label = $Label

# Animation settings
const FLIP_DURATION = 0.2
const FONT_SIZE_PADDING = 4.0
const FONT_SIZE_SCALE_FACTOR = 0.7

func _ready():
	# Initialize card UI
	text = ""
	prepare_stylebox_overrides()

	if not is_instance_valid(label):
		printerr("ERROR: Label node not found or not valid at path $Label for card: ", name)
		return

	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = "?"

	# Connect signals
	pressed.connect(_on_pressed)
	resized.connect(_on_resized)

	# Ensure font size is set on startup
	_on_resized()

# Handle button press
func _on_pressed():
	emit_signal("card_pressed", self)

# StyleBox override to remove padding
func prepare_stylebox_overrides():
	var states = ["normal", "hover", "pressed", "disabled", "focus"]
	for state_name in states:
		var stylebox = get_theme_stylebox(state_name)
		if not stylebox:
			push_warning("No stylebox found for state: " + state_name + " on Button " + name)
			continue

		var new_stylebox = stylebox.duplicate()
		if new_stylebox.has_method("set_content_margin_all"):
			new_stylebox.set_content_margin_all(0)
		else:
			# Fallback for older versions or custom StyleBoxes
			for margin in ["content_margin_left", "content_margin_right", "content_margin_top", "content_margin_bottom"]:
				if new_stylebox.has_meta(margin):
					new_stylebox.set_meta(margin, 0)

		add_theme_stylebox_override(state_name, new_stylebox)

# Adjust font size based on card size
func _on_resized():
	pivot_offset = size / 2.0
	adjust_font_size()

func adjust_font_size():
	if not is_instance_valid(label):
		return

	var available_width = size.x - (FONT_SIZE_PADDING * 2.0)
	var available_height = size.y - (FONT_SIZE_PADDING * 2.0)

	if available_width <= 0 or available_height <= 0:
		label.add_theme_font_size_override("font_size", 1)
		return

	var text_area_min_dimension = min(available_width, available_height)
	var new_font_size = int(text_area_min_dimension * FONT_SIZE_SCALE_FACTOR)
	if new_font_size < 1:
		new_font_size = 1

	label.add_theme_font_size_override("font_size", new_font_size)

# Set the value of the card (e.g., "A", "B", etc.)
func set_value(value: String):
	card_value = value

# Reveal the card with flip animation
func reveal():
	if is_flipping or is_revealed or is_matched:
		return

	is_flipping = true

	var tween = create_tween().set_parallel(false)

	# Flip to 0 (hidden)
	tween.tween_property(self, "scale:x", 0.0, FLIP_DURATION / 2.0).set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_flip_halfway_reveal)

	# Flip back to 1 (visible)
	tween.tween_property(self, "scale:x", 1.0, FLIP_DURATION / 2.0).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_flip_finished_reveal)

func _on_flip_halfway_reveal():
	if is_instance_valid(label):
		label.text = card_value
	is_revealed = true

func _on_flip_finished_reveal():
	is_flipping = false
	read_card()  # Speak card value after flip
	emit_signal("flip_animation_finished")

# Hide the card with flip animation
func hide_card():
	if is_flipping or not is_revealed or is_matched:
		return

	is_flipping = true

	var tween = create_tween().set_parallel(false)

	# Flip to 0 (hidden)
	tween.tween_property(self, "scale:x", 0.0, FLIP_DURATION / 2.0).set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_flip_halfway_hide)

	# Flip back to 1 (visible)
	tween.tween_property(self, "scale:x", 1.0, FLIP_DURATION / 2.0).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_flip_finished_hide)

func _on_flip_halfway_hide():
	if is_instance_valid(label):
		label.text = "?"

func _on_flip_finished_hide():
	is_flipping = false
	is_revealed = false
	emit_signal("flip_animation_finished")

# Disable card (e.g., after match)
func disable_card():
	is_matched = true
	disabled = true
	modulate = Color(0.5, 0.5, 0.5, 1)

# Read card value aloud using TTS
func read_card():
	# Check if TTS is enabled in game settings
	var game_settings = get_tree().root.get_node_or_null("GameSettings")
	
	if game_settings and not game_settings.tts_enabled:
		return

	if card_value.is_empty():
		return

	var voices = DisplayServer.tts_get_voices_for_language("en")
	if voices.size() > 0:
		var voice_id = voices[0]
		DisplayServer.tts_speak(card_value, voice_id)
	else:
		printerr("No English TTS voices found for TTS.")
