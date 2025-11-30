# FontSyncHBoxContainer.gd
extends HBoxContainer

const BUTTON_GROUP_NAME = "managed_font_buttons"

var _managed_buttons: Array[Control] = []

func _ready() -> void:
	if not resized.is_connected(_on_container_resized):
		resized.connect(_on_container_resized)

	call_deferred("_populate_and_update_fonts")

func _populate_managed_buttons() -> void:
	_managed_buttons.clear()

	for child in get_children():
		if child.is_in_group(BUTTON_GROUP_NAME) or \
		   (child.has_method("calculate_optimal_font_size") and child.has_method("apply_font_size")):

			_managed_buttons.append(child)

			if not child.font_parameters_changed.is_connected(_on_child_font_parameters_changed):
				child.font_parameters_changed.connect(_on_child_font_parameters_changed)

func _populate_and_update_fonts() -> void:
	_populate_managed_buttons()
	update_shared_font_size()

func _on_container_resized() -> void:
	call_deferred("update_shared_font_size")

func _on_child_font_parameters_changed() -> void:
	call_deferred("update_shared_font_size")

func update_shared_font_size() -> void:
	if _managed_buttons.is_empty():
		call_deferred("_populate_managed_buttons")
		return

	var min_size: float = INF

	for button_node in _managed_buttons:
		if not is_instance_valid(button_node):
			continue

		if not button_node.has_method("calculate_optimal_font_size"):
			printerr("Button '", button_node.name, "' missing 'calculate_optimal_font_size' method.")
			continue

		if not button_node.is_visible_in_tree():
			continue

		var optimal_size: float = button_node.calculate_optimal_font_size()
		if optimal_size < min_size:
			min_size = optimal_size

	# Fallback if no valid size found
	if min_size == INF:
		if !_managed_buttons.is_empty():
			var first_button = _managed_buttons[0]
			if first_button.has_meta("MIN_FONT_SIZE_CONST"):
				min_size = first_button.get_meta("MIN_FONT_SIZE_CONST")
			elif first_button.has_constant("MIN_FONT_SIZE"):
				min_size = first_button.MIN_FONT_SIZE
		if min_size == INF:
			min_size = 8.0 # Default fallback

	for button_node in _managed_buttons:
		if is_instance_valid(button_node) and button_node.has_method("apply_font_size"):
			button_node.apply_font_size(min_size)

func _child_entered_tree(node: Node) -> void:
	if node is Control and (node.is_in_group(BUTTON_GROUP_NAME) or node.has_method("calculate_optimal_font_size")):
		call_deferred("_populate_and_update_fonts")

func _child_exiting_tree(node: Node) -> void:
	if node in _managed_buttons:
		_managed_buttons.erase(node)
		call_deferred("update_shared_font_size")
