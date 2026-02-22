extends Control

# --- CONFIGURATION ---
@export var page_count: int = 3
@export var top_bar_height: int = 150
@export var font_size: int = 100
@export var icon_texture: Texture2D = preload("res://icon.svg")

# --- REFERENCES ---
var _scroll_container: ScrollContainer
var _page_list: VBoxContainer

# This array will hold dictionaries.
# Example: [{ "texture": Node, "input": Node, "button": Node }, ...]
var _page_references: Array[Dictionary] = []

# FileSystem Access
var file_dialog: FileDialog

func _ready():
	# 1. BUILD THE UI SKELETON
	var main_layout = VBoxContainer.new()
	main_layout.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_layout.add_theme_constant_override("separation", 0)
	add_child(main_layout)

	# A. Header
	var header = ColorRect.new()
	header.color = Color(1, 1, 1, 0)
	header.custom_minimum_size.y = top_bar_height
	var header_hbox = HBoxContainer.new()
	header_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER

	var btn_back = Button.new()
	if ResourceLoader.exists("res://Assets/back-arrow-128.png"):
		btn_back.icon = load("res://Assets/back-arrow-128.png")
	else:
		btn_back.text = "Back" # Fallback
	btn_back.flat = true
	btn_back.pressed.connect(_back_pressed)

	var btn_exit = Button.new()
	if ResourceLoader.exists("res://Assets/x-mark-128.png"):
		btn_exit.icon = load("res://Assets/x-mark-128.png")
	else:
		btn_exit.text = "Exit" # Fallback
	btn_exit.flat = true
	btn_exit.pressed.connect(_exit_pressed)

	header_hbox.add_child(btn_back)
	header_hbox.add_child(btn_exit)
	header.add_child(header_hbox)
	main_layout.add_child(header)

	# B. Scroll Area
	_scroll_container = ScrollContainer.new()
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll_container.scroll_ended.connect(_on_scroll_ended)
	main_layout.add_child(_scroll_container)

	# C. Page List
	_page_list = VBoxContainer.new()
	_page_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_list.add_theme_constant_override("separation", 0)
	_scroll_container.add_child(_page_list)

	# 2. GENERATE PAGES
	call_deferred("_generate_pages")

	# 3. HANDLE RESIZING
	get_tree().root.size_changed.connect(_on_screen_resized)
	
	# Initialize FileDialog
	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.add_filter("*.png; PNG Image")
	file_dialog.add_filter("*.jpg; JPG Image")
	file_dialog.add_filter("*.jpeg; JPEG Image")
	file_dialog.add_filter("*.webp; WebP Image")
	file_dialog.add_filter("*.svg; SVG Image")
	file_dialog.min_size = Vector2(3840, 2160)
	file_dialog.display_mode = FileDialog.DISPLAY_THUMBNAILS
	file_dialog.add_theme_font_size_override("font_size", 5112)
	file_dialog.add_theme_constant_override("icon_max_width", 256)
	file_dialog.add_theme_constant_override("v_separation", 80)
	file_dialog.add_theme_constant_override("h_separation", 80)
	file_dialog.dir_selected.connect(_on_file_selected)
	file_dialog.file_selected.connect(_on_file_selected)
	file_dialog.canceled.connect(_on_file_dialog_canceled)
	
	add_child(file_dialog)
	
func _generate_pages():
	# Clear existing nodes
	for child in _page_list.get_children():
		child.queue_free()

	# Clear existing references
	_page_references.clear()

	# Create the new top page (index 0)
	var front_page = _create_front_page()
	_page_list.add_child(front_page)

	# Then generate the rest of the pages (starting from index 1)
	for i in range(page_count):
		var page = _create_single_page(i + 1)
		_page_list.add_child(page)

	# Force an update immediately
	await get_tree().process_frame
	_on_screen_resized()

func _create_front_page() -> Control:
	var page_root = PanelContainer.new()
	var style = StyleBoxEmpty.new()
	page_root.add_theme_stylebox_override("panel", style)
	page_root.clip_contents = true

	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	page_root.add_child(layout)

	# --- 1. THE IMAGE ---
	var texture_rect = TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2(0, 0)
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(texture_rect)

	# --- 2. THE FOOTER ---
	var footer = VBoxContainer.new()
	footer.size_flags_vertical = Control.SIZE_SHRINK_END

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	var btn = Button.new()
	btn.text = "Import Front Card ..."
	btn.add_theme_font_size_override("font_size", font_size)
	btn.pressed.connect(_on_import_front_button_pressed) # No index needed here

	footer.add_child(btn)
	margin.add_child(footer)
	layout.add_child(margin)

	# Save reference for future access
	var page_data = {
		"root": page_root,
		"texture_rect": texture_rect,
		"button": btn
	}
	_page_references.append(page_data)

	return page_root

func _create_single_page(index: int) -> Control:
	var page_root = PanelContainer.new()
	var style = StyleBoxEmpty.new()
	page_root.add_theme_stylebox_override("panel", style)
	page_root.clip_contents = true

	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	page_root.add_child(layout)

	# --- 1. THE IMAGE ---
	var texture_rect = TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.custom_minimum_size = Vector2(0, 0)
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(texture_rect)

	# --- 2. THE FOOTER ---
	var footer = VBoxContainer.new()
	footer.size_flags_vertical = Control.SIZE_SHRINK_END

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)

	var line_edit = LineEdit.new()
	line_edit.placeholder_text = "Input Card #" + str(index) + " Text ..."
	line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_edit.add_theme_font_size_override("font_size", font_size)
	line_edit.text_changed.connect(_on_text_changed.bind(index))

	footer.add_child(line_edit)

	var btn = Button.new()
	btn.text = "Import Card #" + str(index + 1) + " ..."
	btn.add_theme_font_size_override("font_size", font_size)
	btn.pressed.connect(_on_import_button_pressed.bind(index))

	footer.add_child(btn)
	margin.add_child(footer)
	layout.add_child(margin)

	# --- 3. SAVE REFERENCES ---
	var page_data = {
		"root": page_root,
		"texture_rect": texture_rect,
		"line_edit": line_edit,
		"button": btn
	}
	_page_references.append(page_data)

	return page_root

var _import_target_page_index: int = -1

# --- NEW FEATURE: INTERACTION HANDLERS ---
func _on_import_button_pressed(index: int):
	_import_target_page_index = index
	_open_platform_file_picker()

func _on_import_front_button_pressed():
	_import_target_page_index = 0
	_open_platform_file_picker()

func _open_platform_file_picker():
	# 1. Check if we are on a platform that supports Native Dialogs
	if Engine.has_singleton("NativeDialogs"):
		var dialog = NativeFileDialog.new()
		dialog.title = "Select Card Image"
		dialog.mode = NativeFileDialog.FILE_MODE_OPEN_FILE
		dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp ; Images")
		
		# Connect the signal for when the user selects an image
		dialog.file_selected.connect(_on_native_file_selected)
		dialog.show()
	else:
		# 2. Desktop/Fallback (for your 4K Editor testing)
		DisplayServer.file_dialog_show(
			"Select Image", "", "", false,
			DisplayServer.FILE_DIALOG_MODE_OPEN_FILE,
			["*.png", "*.jpg", "*.jpeg", "*.webp"],
			_on_file_selected
		)

func _on_native_file_selected(path: String):
	if path == "": return
	
	# Load the image from the path provided by the OS
	var image = Image.load_from_file(path)
	if image:
		var texture = ImageTexture.create_from_image(image)
		update_page_texture(_import_target_page_index, texture)

func _on_text_changed(new_text: String, index: int):
	print("Page ", index, " input: ", new_text)

# --- NEW FEATURE: EXTERNAL ACCESS / UPDATING ---
func update_page_texture(index: int, new_texture: Texture2D):
	var tex_rect = get_page_element(index, "texture_rect") as TextureRect
	if tex_rect:
		tex_rect.texture = new_texture

func get_page_input_text(index: int) -> String:
	var input = get_page_element(index, "line_edit") as LineEdit
	if input:
		return input.text
	return ""

# Helper to retrieve an element safely
func get_page_element(index: int, element_key: String) -> Node:
	if index >= 0 and index < _page_references.size():
		return _page_references[index].get(element_key)
	return null

# --- EXISTING LOGIC ---
func _on_screen_resized():
	await get_tree().process_frame
	if not _scroll_container: return
	var visible_height = _scroll_container.size.y
	if visible_height < 50: return
	for page in _page_list.get_children():
		page.custom_minimum_size.y = visible_height
		page.custom_minimum_size.x = _scroll_container.size.x
		page.size.y = visible_height

func _on_scroll_ended():
	var page_height = _scroll_container.size.y
	if page_height == 0: return
	var current_y = _scroll_container.scroll_vertical
	var page_index = round(current_y / page_height)
	var target_y = page_index * page_height
	if abs(current_y - target_y) < 5: return
	var tween = create_tween()
	tween.tween_property(_scroll_container, "scroll_vertical", target_y, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _exit_pressed():
	get_tree().quit()

func _back_pressed():
	get_tree().change_scene_to_file("res://Scenes/crafting_pair_amount_selection.tscn")

# The underscore prefix tells Godot: "I know I'm not using this, don't warn me."
func _on_file_selected(arg1 = null, arg2 = null, _arg3 = null):
	var path: String = ""
	
	# CASE 1: Called by DisplayServer (PC)
	# arg1: status, arg2: paths, _arg3: filter_index
	if typeof(arg1) == TYPE_BOOL:
		if arg1 and arg2.size() > 0:
			path = arg2[0]
			
	# CASE 2: Called by FileDialog Node (Mobile)
	elif typeof(arg1) == TYPE_STRING:
		path = arg1

	if path == "" or _import_target_page_index == -1:
		_import_target_page_index = -1
		return

	var image = Image.load_from_file(path)
	if image:
		var texture = ImageTexture.create_from_image(image)
		update_page_texture(_import_target_page_index, texture)
	
	_import_target_page_index = -1

func _on_file_dialog_canceled():
	_import_target_page_index = -1
