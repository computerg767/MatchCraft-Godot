extends Control

@export var card_scene: PackedScene

const DEFAULT_PAIRS: Array[String] = ["A", "B", "C", "D", "E", "F", "G", "H"]

var deck_entries: Array[Dictionary] = []
var selected_cards: Array[Node] = []
var matched_pairs_count: int = 0
var total_pairs_count: int = 0
var is_processing: bool = false

func _ready() -> void:
	_connect_ui_buttons()
	get_viewport().size_changed.connect(_on_screen_resized)
	_build_deck()
	_spawn_cards()

func _connect_ui_buttons() -> void:
	var exit_btn := get_node_or_null("TopCenterButtons/ExitButton")
	if exit_btn is BaseButton:
		exit_btn.pressed.connect(_on_exit_pressed)

	var pause_btn := get_node_or_null("TopCenterButtons/PauseButton")
	if pause_btn is BaseButton:
		pause_btn.pressed.connect(_on_pause_pressed)

	var setting_popup := get_node_or_null("SettingPopup")
	if setting_popup is Window:
		setting_popup.close_requested.connect(_on_setting_popup_close_requested)

func _build_deck() -> void:
	deck_entries.clear()
	var settings := get_node_or_null("/root/GameSettings")

	# Use player-crafted cards when available; otherwise build pairs from default symbols
	if settings != null and settings.use_crafted_deck and not settings.crafted_deck.is_empty():
		for item in settings.crafted_deck:
			var label_text: String = str(item.get("text", "")).strip_edges()
			var tex: Texture2D = item.get("texture", null)
			if label_text.is_empty() and tex == null:
				label_text = "Card"
			var pair_id := "%s_%s" % [label_text, str(tex.get_rid()) if tex != null else "notex"]
			deck_entries.append({"id": pair_id, "text": label_text, "texture": tex})
			deck_entries.append({"id": pair_id, "text": label_text, "texture": tex})
	else:
		var pair_count := DEFAULT_PAIRS.size()
		if settings != null and "selected_pair_count" in settings:
			pair_count = clampi(settings.selected_pair_count, 2, DEFAULT_PAIRS.size())

		for i in range(pair_count):
			var symbol := DEFAULT_PAIRS[i]
			deck_entries.append({"id": symbol, "text": symbol, "texture": null})
			deck_entries.append({"id": symbol, "text": symbol, "texture": null})

	total_pairs_count = deck_entries.size() / 2
	matched_pairs_count = 0
	deck_entries.shuffle()

func _spawn_cards() -> void:
	if card_scene == null:
		push_error("Main scene is missing 'card_scene' PackedScene export.")
		return

	var grid := get_node_or_null("PanelContainer/GameManager") as GridContainer
	if grid == null:
		push_error("GridContainer not found at 'PanelContainer/GameManager'.")
		return

	# Choose balanced column count based on card count
	var card_count := deck_entries.size()
	var cols := 4
	if card_count <= 6:
		cols = 3
	elif card_count <= 12:
		cols = 4
	else:
		cols = ceili(sqrt(float(card_count)))
	grid.columns = maxi(1, cols)

	for child in grid.get_children():
		child.queue_free()
	selected_cards.clear()
	is_processing = false

	for entry in deck_entries:
		var card_instance := card_scene.instantiate()
		card_instance.add_to_group("cards")
		if card_instance.has_method("set_value"):
			card_instance.set_value(entry.get("text", ""), entry.get("texture", null))
		if card_instance.has_signal("card_pressed"):
			card_instance.card_pressed.connect(_on_card_selected)
		grid.add_child(card_instance)

	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "card_shape_mode" in settings:
		get_tree().call_group("cards", "set_shape_mode", settings.card_shape_mode)

	await get_tree().process_frame
	_update_card_layout()

func _on_screen_resized() -> void:
	_update_card_layout()

func apply_shape_settings(index: int) -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "card_shape_mode" in settings:
		settings.card_shape_mode = index
	get_tree().call_group("cards", "set_shape_mode", index)
	_update_card_layout()

func _update_card_layout() -> void:
	var grid := get_node_or_null("PanelContainer/GameManager") as GridContainer
	var panel := get_node_or_null("PanelContainer") as Control
	var cards := get_tree().get_nodes_in_group("cards")

	if grid == null or cards.is_empty():
		return

	var shape_mode := 0
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "card_shape_mode" in settings:
		shape_mode = settings.card_shape_mode

	if shape_mode == 0: # RECTANGLE
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		for card in cards:
			if card is Control:
				card.custom_minimum_size = Vector2.ZERO
				card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	else: # SQUARE
		var available_size := panel.size if (panel != null and panel.size != Vector2.ZERO) else get_viewport_rect().size
		var top_buffer := 160.0
		var usable_height := maxf(100.0, available_size.y - (top_buffer * 2.0))
		var columns := maxi(1, grid.columns)
		var rows := maxi(1, ceili(float(cards.size()) / float(columns)))

		var max_w := maxf(48.0, (available_size.x / float(columns)) - 12.0)
		var max_h := maxf(48.0, (usable_height / float(rows)) - 12.0)
		var side_length := minf(max_w, max_h)

		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for card in cards:
			if card is Control:
				card.custom_minimum_size = Vector2(side_length, side_length)
				card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				card.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _on_card_selected(card: Node) -> void:
	if is_processing or not is_instance_valid(card):
		return
	if card.is_revealed or card.is_matched or card in selected_cards:
		return

	is_processing = true
	selected_cards.append(card)
	card.reveal()
	await card.flip_animation_finished

	if not is_inside_tree() or not is_instance_valid(card):
		is_processing = false
		return

	if selected_cards.size() == 1:
		is_processing = false
		return

	if selected_cards.size() == 2:
		await get_tree().create_timer(0.5).timeout
		if not is_inside_tree():
			return

		var card1 := selected_cards[0]
		var card2 := selected_cards[1]
		selected_cards.clear()

		if is_instance_valid(card1) and is_instance_valid(card2) and card1.card_value == card2.card_value:
			card1.mark_matched()
			card2.mark_matched()
			matched_pairs_count += 1
			if matched_pairs_count >= total_pairs_count:
				_on_round_complete()
		else:
			if is_instance_valid(card1) and not card1.is_matched:
				card1.hide_card()
			if is_instance_valid(card2) and not card2.is_matched:
				card2.hide_card()
			if is_instance_valid(card1) and card1.is_flipping:
				await card1.flip_animation_finished
			if is_instance_valid(card2) and card2.is_flipping:
				await card2.flip_animation_finished

		is_processing = false

func _on_round_complete() -> void:
	# Reset or replay smoothly after a short beat
	await get_tree().create_timer(0.8).timeout
	if is_inside_tree():
		_build_deck()
		_spawn_cards()

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_pause_pressed() -> void:
	var popup := get_node_or_null("SettingPopup")
	if popup is Window:
		popup.popup_centered()
	elif popup is CanvasItem:
		popup.show()

func _on_setting_popup_close_requested() -> void:
	var popup := get_node_or_null("SettingPopup")
	if popup is Window:
		popup.hide()
	elif popup is CanvasItem:
		popup.hide()
