extends Control

@export var page_count: int = 3
@export var top_bar_height: int = 150
@export var font_size: int = 100
@export var icon_texture: Texture2D = preload("res://icon.svg")

var _scroll_container: ScrollContainer
var _page_list: VBoxContainer
var _page_references: Array[Dictionary] = []
var _import_target_page_index: int = -1
var _is_snapping: bool = false

var file_dialog: FileDialog

func _ready() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null and "selected_pair_count" in settings:
		page_count = maxi(1, int(settings.selected_pair_count))

	_build_ui_skeleton()
	_setup_file_dialog()
	get_viewport().size_changed.connect(_on_screen_resized)
	call_deferred("_generate_pages")

func _build_ui_skeleton() -> void:
	var main_layout := VBoxContainer.new()
	main_layout.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_layout.add_theme_constant_override("separation", 0)
	add_child(main_layout)

	# Header bar
	var header := ColorRect.new()
	header.color = Color(1, 1, 1, 0)
	header.custom_minimum_size.y = top_bar_height

	var header_hbox := HBoxContainer.new()
	header_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_theme_constant_override("separation", 24)

	var btn_back := Button.new()
	if ResourceLoader.exists("res://Assets/back-arrow-128.png"):
		btn_back.icon = load("res://Assets/back-arrow-128.png")
	else:
		btn_back.text = "Back"
	btn_back.flat = true
	btn_back.pressed.connect(_on_back_pressed)

	var btn_exit := Button.new()
	if ResourceLoader.exists("res://Assets/x-mark-128.png"):
		btn_exit.icon = load("res://Assets/x-mark-128.png")
	else:
		btn_exit.text = "Exit"
	btn_exit.flat = true
	btn_exit.pressed.connect(_on_exit_pressed)

	header_hbox.add_child(btn_back)
	header_hbox.add_child(btn_exit)
	header.add_child(header_hbox)
	main_layout.add_child(header)

	# Scroll area for pages
	_scroll_container = ScrollContainer.new()
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll_container.scroll_ended.connect(_on_scroll_ended)
	main_layout.add_child(_scroll_container)

	_page_list = VBoxContainer.new()
	_page_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_list.add_theme_constant_override("separation", 0)
	_scroll_container.add_child(_page_list)

func _setup_file_dialog() -> void:
	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.add_filter("*.png; PNG Image")
	file_dialog.add_filter("*.jpg; JPG Image")
	file_dialog.add_filter("*.jpeg; JPEG Image")
	file_dialog.add_filter("*.webp; WebP Image")
	file_dialog.add_filter("*.svg; SVG Image")
	file_dialog.min_size = Vector2i(800, 600)
	file_dialog.display_mode = FileDialog.DISPLAY_THUMBNAILS
	file_dialog.add_theme_font_size_override("font_size", 32)
	file_dialog.add_theme_constant_override("icon_max_width", 128)
	file_dialog.add_theme_constant_override("v_separation", 24)
	file_dialog.add_theme_constant_override("h_separation", 24)
	# Connect only file_selected (not dir_selected) so picking a folder does not treat it as an image
	file_dialog.file_selected.connect(_on_file_selected)
	file_dialog.canceled.connect(_on_file_dialog_canceled)
	add_child(file_dialog)

func _generate_pages() -> void:
	for child in _page_list.get_children():
		child.queue_free()
	_page_references.clear()

	# Index 0: Front/Back card cover
	_page_list.add_child(_create_front_page())

	# Indices 1..page_count: Craftable card pairs
	for i in range(page_count):
		_page_list.add_child(_create_single_page(i + 1))

	await get_tree().process_frame
	_on_screen_resized()

func _create_front_page() -> Control:
	var page_root := PanelContainer.new()
	page_root.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	page_root.clip_contents = true

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	page_root.add_child(layout)

	var texture_rect := TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2.ZERO
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(texture_rect)

	var footer := VBoxContainer.new()
	footer.size_flags_vertical = Control.SIZE_SHRINK_END

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	var btn := Button.new()
	btn.text = "Import Front Card ..."
	btn.add_theme_font_size_override("font_size", font_size)
	btn.pressed.connect(_on_import_front_button_pressed)

	footer.add_child(btn)
	margin.add_child(footer)
	layout.add_child(margin)

	_page_references.append({
		"root": page_root,
		"texture_rect": texture_rect,
		"button": btn
	})
	return page_root

func _create_single_page(card_number: int) -> Control:
	var page_root := PanelContainer.new()
	page_root.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	page_root.clip_contents = true

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	page_root.add_child(layout)

	var texture_rect := TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2.ZERO
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(texture_rect)

	var footer := VBoxContainer.new()
	footer.size_flags_vertical = Control.SIZE_SHRINK_END

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	var line_edit := LineEdit.new()
	line_edit.placeholder_text = "Input Card #%d Text ..." % card_number
	line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_edit.add_theme_font_size_override("font_size", font_size)
	line_edit.text_changed.connect(_on_text_changed.bind(card_number))

	var btn := Button.new()
	btn.text = "Import Card #%d ..." % card_number
	btn.add_theme_font_size_override("font_size", font_size)
	btn.pressed.connect(_on_import_button_pressed.bind(card_number))

	footer.add_child(line_edit)
	footer.add_child(btn)
	margin.add_child(footer)
	layout.add_child(margin)

	_page_references.append({
		"root": page_root,
		"texture_rect": texture_rect,
		"line_edit": line_edit,
		"button": btn
	})
	return page_root

func _on_import_button_pressed(page_idx: int) -> void:
	_import_target_page_index = page_idx
	_open_platform_file_picker()

func _on_import_front_button_pressed() -> void:
	_import_target_page_index = 0
	_open_platform_file_picker()

func _open_platform_file_picker() -> void:
	if Engine.has_singleton("NativeDialogs") and ClassDB.class_exists("NativeFileDialog"):
		var dialog = ClassDB.instantiate("NativeFileDialog")
		dialog.title = "Select Card Image"
		dialog.mode = 0 # FILE_MODE_OPEN_FILE
		dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp ; Images")
		dialog.file_selected.connect(_on_native_file_selected)
		dialog.show()
	else:
		DisplayServer.file_dialog_show(
			"Select Image", "", "", false,
			DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
			["*.png", "*.jpg", "*.jpeg", "*.webp"],
			_on_file_selected
		)

func _on_native_file_selected(path: String) -> void:
	if path.is_empty() or _import_target_page_index < 0:
		_import_target_page_index = -1
		return

	var image := Image.load_from_file(path)
	if image != null and not image.is_empty():
		var texture := ImageTexture.create_from_image(image)
		update_page_texture(_import_target_page_index, texture)

	_import_target_page_index = -1

func _on_text_changed(new_text: String, page_idx: int) -> void:
	print("Page ", page_idx, " input: ", new_text)

func update_page_texture(index: int, new_texture: Texture2D) -> void:
	var tex_rect := get_page_element(index, "texture_rect") as TextureRect
	if tex_rect != null:
		tex_rect.texture = new_texture

func get_page_input_text(index: int) -> String:
	var input := get_page_element(index, "line_edit") as LineEdit
	if input != null:
		return input.text
	return ""

func get_page_element(index: int, element_key: String) -> Node:
	if index >= 0 and index < _page_references.size():
		return _page_references[index].get(element_key)
	return null

func save_crafted_deck_to_settings() -> void:
	var settings := get_node_or_null("/root/GameSettings")
	if settings == null or not settings.has_method("set_crafted_cards"):
		return

	var cards_payload: Array[Dictionary] = []
	for i in range(1, _page_references.size()):
		var txt := get_page_input_text(i).strip_edges()
		var tex_rect := get_page_element(i, "texture_rect") as TextureRect
		var tex: Texture2D = tex_rect.texture if tex_rect != null else null
		if not txt.is_empty() or (tex != null and tex != icon_texture):
			cards_payload.append({
				"text": txt if not txt.is_empty() else ("Card %d" % i),
				"texture": tex
			})

	settings.set_crafted_cards(cards_payload)

func _on_screen_resized() -> void:
	await get_tree().process_frame
	if _scroll_container == null or _page_list == null:
		return
	var visible_height: float = _scroll_container.size.y
	var visible_width: float = _scroll_container.size.x
	if visible_height < 50.0:
		return
	for page in _page_list.get_children():
		if page is Control:
			page.custom_minimum_size = Vector2(visible_width, visible_height)

func _on_scroll_ended() -> void:
	if _is_snapping or _scroll_container == null:
		return
	var page_height: float = _scroll_container.size.y
	if page_height <= 0.0:
		return
	var current_y: float = float(_scroll_container.scroll_vertical)
	var page_index: int = int(round(current_y / page_height))
	var target_y: float = float(page_index) * page_height
	if absf(current_y - target_y) < 5.0:
		return

	_is_snapping = true
	var tween := create_tween()
	tween.tween_property(_scroll_container, "scroll_vertical", target_y, 0.25)		.set_trans(Tween.TRANS_SINE)		.set_ease(Tween.EASE_OUT)
	tween.finished.connect(func(): _is_snapping = false)

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_amount_selection.tscn")

func _on_file_selected(arg1 = null, arg2 = null, _arg3 = null) -> void:
	var path: String = ""
	if typeof(arg1) == TYPE_BOOL:
		if arg1 and arg2 is Array and arg2.size() > 0:
			path = str(arg2[0])
	elif typeof(arg1) == TYPE_STRING:
		path = arg1

	if not path.is_empty() and _import_target_page_index >= 0:
		var image := Image.load_from_file(path)
		if image != null and not image.is_empty():
			var texture := ImageTexture.create_from_image(image)
			update_page_texture(_import_target_page_index, texture)

	_import_target_page_index = -1

func _on_file_dialog_canceled() -> void:
	_import_target_page_index = -1
