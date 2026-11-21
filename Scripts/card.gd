extends Button

# Emitted when reveal or hide flip animation finishes (including TTS if triggered on reveal)
signal flip_animation_finished
# Emitted when the player clicks/taps this card
signal card_pressed(card)

enum CardShape { RECTANGLE = 0, SQUARE = 1 }

var current_shape: CardShape = CardShape.RECTANGLE
var card_value: String = ""
var card_texture: Texture2D = null
var is_revealed: bool = false
var is_matched: bool = false
var is_flipping: bool = false

@onready var label: Label = $Label
@onready var artwork: TextureRect = get_node_or_null("Artwork")

const FLIP_DURATION: float = 0.2
const FONT_SIZE_PADDING: float = 4.0
const FONT_SIZE_SCALE_FACTOR: float = 0.7

func _ready() -> void:
	add_to_group("cards")
	text = ""
	_prepare_stylebox_overrides()

	if not is_instance_valid(label):
		push_error("Card '%s' is missing child Label node '$Label'." % name)
		return

	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text = "?"

	if is_instance_valid(artwork):
		artwork.visible = false

	pressed.connect(_on_pressed)
	resized.connect(_on_resized)

	# Defer initial font sizing until container layout settles
	call_deferred("_adjust_font_size")

func set_shape_mode(index: int) -> void:
	current_shape = clampi(index, CardShape.RECTANGLE, CardShape.SQUARE) as CardShape

	if current_shape == CardShape.RECTANGLE:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		custom_minimum_size = Vector2.ZERO
	elif current_shape == CardShape.SQUARE:
		# Let the parent board controller calculate exact side length to avoid feedback loops
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	call_deferred("_adjust_font_size")

func _on_pressed() -> void:
	if is_flipping or is_matched:
		return
	card_pressed.emit(self)

func _prepare_stylebox_overrides() -> void:
	var states := ["normal", "hover", "pressed", "disabled", "focus"]
	for state_name in states:
		var stylebox := get_theme_stylebox(state_name)
		if stylebox == null:
			continue

		var duplicated := stylebox.duplicate() as StyleBox
		if duplicated is StyleBoxFlat:
			duplicated.content_margin_left = 0
			duplicated.content_margin_right = 0
			duplicated.content_margin_top = 0
			duplicated.content_margin_bottom = 0
		elif duplicated.has_method("set_content_margin_all"):
			duplicated.set_content_margin_all(0)

		add_theme_stylebox_override(state_name, duplicated)

func _on_resized() -> void:
	# Keep horizontal flip centered around the card's midpoint
	pivot_offset = size * 0.5
	_adjust_font_size()

func _adjust_font_size() -> void:
	if not is_instance_valid(label):
		return

	var available_width: float = size.x - (FONT_SIZE_PADDING * 2.0)
	var available_height: float = size.y - (FONT_SIZE_PADDING * 2.0)

	if available_width <= 0.0 or available_height <= 0.0:
		label.add_theme_font_size_override("font_size", 1)
		return

	var min_dimension: float = minf(available_width, available_height)
	var new_font_size: int = maxi(1, int(min_dimension * FONT_SIZE_SCALE_FACTOR))
	label.add_theme_font_size_override("font_size", new_font_size)

func set_value(value: String, tex: Texture2D = null) -> void:
	card_value = value
	card_texture = tex
	if is_instance_valid(artwork) and card_texture != null:
		artwork.texture = card_texture

func reveal() -> void:
	if is_flipping or is_revealed or is_matched:
		return

	is_flipping = true
	var half_duration := FLIP_DURATION * 0.5
	var tween := create_tween()

	tween.tween_property(self, "scale:x", 0.0, half_duration).set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_flip_halfway_reveal)
	tween.tween_property(self, "scale:x", 1.0, half_duration).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_flip_finished_reveal)

func _on_flip_halfway_reveal() -> void:
	if is_instance_valid(label):
		label.text = card_value
	if is_instance_valid(artwork) and card_texture != null:
		artwork.visible = true
		label.visible = card_value.is_empty()
	is_revealed = true

func _on_flip_finished_reveal() -> void:
	is_flipping = false
	_read_card_aloud()
	flip_animation_finished.emit()

func hide_card() -> void:
	if is_flipping or not is_revealed or is_matched:
		return

	is_flipping = true
	var half_duration := FLIP_DURATION * 0.5
	var tween := create_tween()

	tween.tween_property(self, "scale:x", 0.0, half_duration).set_ease(Tween.EASE_IN)
	tween.tween_callback(_on_flip_halfway_hide)
	tween.tween_property(self, "scale:x", 1.0, half_duration).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_flip_finished_hide)

func _on_flip_halfway_hide() -> void:
	if is_instance_valid(label):
		label.visible = true
		label.text = "?"
	if is_instance_valid(artwork):
		artwork.visible = false
	is_revealed = false

func _on_flip_finished_hide() -> void:
	is_flipping = false
	flip_animation_finished.emit()

func mark_matched() -> void:
	is_matched = true
	disabled = true
	modulate = Color(0.55, 0.55, 0.55, 1.0)

# Backwards-compatible alias
func disable_card() -> void:
	mark_matched()

func _read_card_aloud() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "tts_enabled" in settings and not settings.tts_enabled:
		return

	if card_value.strip_edges().is_empty():
		return

	var voices := DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():
		push_warning("No English TTS voices available on this device.")
		return

	DisplayServer.tts_speak(card_value, voices[0])
