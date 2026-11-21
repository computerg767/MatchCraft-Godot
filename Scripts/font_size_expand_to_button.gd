# font_size_expand_to_button.gd
extends Button

signal font_parameters_changed

@onready var label: Label = get_node_or_null("Label")

const MIN_FONT_SIZE: float = 8.0
const PADDING_FACTOR: float = 0.95
const MAX_FONT_SEARCH_ITERATIONS: int = 30

func _ready() -> void:
	if label == null:
		push_error("Button '%s' requires a child Label node named 'Label'." % name)
		return

	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_CHAR
	label.autowrap_mode = TextServer.AUTOWRAP_OFF

	if not resized.is_connected(_on_button_resized):
		resized.connect(_on_button_resized)

	call_deferred("emit_signal", "font_parameters_changed")

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
		call_deferred("emit_signal", "font_parameters_changed")

func _on_button_resized() -> void:
	font_parameters_changed.emit()

func set_button_text(new_text: String) -> void:
	if label == null:
		push_error("Label node not found for set_button_text on '%s'." % name)
		return

	if label.text != new_text:
		label.text = new_text
		font_parameters_changed.emit()

func calculate_optimal_font_size() -> float:
	if label == null or not is_inside_tree():
		return MIN_FONT_SIZE

	var base_font: Font = label.get_theme_font("font")
	if base_font == null:
		push_error("Label has no valid theme font for button '%s'." % name)
		return MIN_FONT_SIZE

	var button_size: Vector2 = size
	var text_content: String = label.text

	if button_size.x <= 1.0 or button_size.y <= 1.0 or text_content.is_empty() or not is_visible_in_tree():
		return MIN_FONT_SIZE

	var available_width: float = button_size.x * PADDING_FACTOR
	var available_height: float = button_size.y * PADDING_FACTOR

	var min_font_size_calc_limit: float = maxf(MIN_FONT_SIZE, button_size.y * 0.1)
	var low_font_size: int = int(min_font_size_calc_limit)
	var high_font_size: int = int(maxf(float(low_font_size + 1), available_height * 1.5))
	var best_size_found: int = low_font_size
	var iterations: int = 0

	while low_font_size <= high_font_size and iterations < MAX_FONT_SEARCH_ITERATIONS:
		iterations += 1
		var current_check_size: int = maxi(int(MIN_FONT_SIZE), low_font_size + (high_font_size - low_font_size) / 2)
		var text_size: Vector2 = base_font.get_string_size(text_content, HORIZONTAL_ALIGNMENT_CENTER, -1, current_check_size)

		if text_size.x <= available_width and text_size.y <= available_height:
			best_size_found = current_check_size
			low_font_size = current_check_size + 1
		else:
			high_font_size = current_check_size - 1

	return maxf(float(best_size_found), MIN_FONT_SIZE)

func apply_font_size(new_float_size: float) -> void:
	if label == null:
		push_error("Label not found for apply_font_size on button '%s'." % name)
		return

	var target_int_size: int = maxi(int(MIN_FONT_SIZE), int(maxf(new_float_size, 1.0)))
	if label.has_theme_font_size_override("font_size"):
		var current_override_val: int = label.get_theme_font_size("font_size")
		if current_override_val == target_int_size:
			return

	label.add_theme_font_size_override("font_size", target_int_size)
