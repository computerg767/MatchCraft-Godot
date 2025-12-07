extends Control

# --- CONFIGURATION ---
@export var page_count: int = 3
@export var top_bar_height: int = 150
@export var font_size: int = 100
@export var icon_texture: Texture2D = preload("res://icon.svg")

# --- REFERENCES ---
var _scroll_container: ScrollContainer
var _page_list: VBoxContainer

func _ready():
	# 1. BUILD THE UI SKELETON (Hierarchy Fix)
	# This ensures the Header is a SIBLING of the ScrollContainer,
	# so it stays sticky and never scrolls.
	
	# Main Vertical Stack (Fills the screen)
	var main_layout = VBoxContainer.new()
	main_layout.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_layout.add_theme_constant_override("separation", 0)
	add_child(main_layout)
	
	# A. The Sticky Header (Back/Exit Buttons)
	var header = ColorRect.new()
	header.color = Color(1, 1, 1, 0) # Dark gray background for visibility
	header.custom_minimum_size.y = top_bar_height
	
	var header_hbox = HBoxContainer.new()
	header_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	
	var btn_back = Button.new()
	btn_back.icon = load("res://Assets/back-arrow-128.png")
	btn_back.flat = true
	btn_back.pressed.connect(_back_pressed)
	
	var btn_exit = Button.new()
	btn_exit.icon = load("res://Assets/x-mark-128.png")
	btn_exit.flat = true
	btn_exit.pressed.connect(_exit_pressed)
	
	header_hbox.add_child(btn_back)
	header_hbox.add_child(btn_exit)
	
	header.add_child(header_hbox)
	main_layout.add_child(header)
	
	# B. The Scroll Area (Fills remaining space)
	_scroll_container = ScrollContainer.new()
	# EXPAND + FILL is crucial here. It tells Godot: 
	# "Take whatever height is left after the 150px header."
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	# Hide scroll bars for a cleaner app look (optional)
	_scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	
	# Connect scroll signal for snapping
	_scroll_container.scroll_ended.connect(_on_scroll_ended)
	
	main_layout.add_child(_scroll_container)
	
	# C. The Page List (Internal VBox)
	_page_list = VBoxContainer.new()
	_page_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_page_list.add_theme_constant_override("separation", 0)
	_scroll_container.add_child(_page_list)
	
	# 2. GENERATE PAGES
	call_deferred("_generate_pages")
	
	# 3. HANDLE RESIZING
	get_tree().root.size_changed.connect(_on_screen_resized)

func _generate_pages():
	# Clear existing
	for child in _page_list.get_children():
		child.queue_free()
		
	for i in range(page_count):
		var page = _create_single_page(i)
		_page_list.add_child(page)
		
	# Force an update immediately
	await get_tree().process_frame
	_on_screen_resized()

func _create_single_page(index: int) -> Control:
	# Root of the Page: PanelContainer
	# PanelContainer enforces rigid sizing on its children better than Control.
	var page_root = PanelContainer.new()
	var style = StyleBoxEmpty.new()
	page_root.add_theme_stylebox_override("panel", style)
	page_root.clip_contents = true # Critical: cuts off overflow if font is too huge
	
	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	page_root.add_child(layout)
	
	# --- 1. THE IMAGE ---
	var texture_rect = TextureRect.new()
	texture_rect.texture = icon_texture
	
	# [THE FIX] -----------------------------------------------
	# 1. Expand Mode IGNORE SIZE: Decouples rendering from image pixel dimensions.
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# 2. Keep Aspect: Looks nice.
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# 3. Min Size 0: Allows the footer to crush the image if needed.
	texture_rect.custom_minimum_size = Vector2(0, 0)
	# 4. Vertical Flags: EXPAND_FILL (Take all remaining empty space)
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texture_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# ---------------------------------------------------------
	layout.add_child(texture_rect)
	
	# --- 2. THE FOOTER ---
	var footer = VBoxContainer.new()
	# Vertical Flags: SHRINK_END (Calculate size first, then sit at bottom)
	# Do NOT use EXPAND here.
	footer.size_flags_vertical = Control.SIZE_SHRINK_END
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	
	var line_edit = LineEdit.new()
	line_edit.placeholder_text = "Input..."
	line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	line_edit.add_theme_font_size_override("font_size", font_size)
	footer.add_child(line_edit)
	
	var btn = Button.new()
	btn.text = "Import " + str(index)
	btn.add_theme_font_size_override("font_size", font_size)
	footer.add_child(btn)
	
	margin.add_child(footer)
	layout.add_child(margin)
	
	return page_root

func _on_screen_resized():
	# Wait a frame to let the Header layout settle
	await get_tree().process_frame
	if not _scroll_container: return
	
	# The ScrollContainer size is AUTOMATICALLY the Screen Height minus Header Height.
	var visible_height = _scroll_container.size.y
	
	# Don't update if minimized
	if visible_height < 50: return
	
	# Force every page to be exactly the visible height
	for page in _page_list.get_children():
		page.custom_minimum_size.y = visible_height
		page.custom_minimum_size.x = _scroll_container.size.x
		page.size.y = visible_height # Force set

func _on_scroll_ended():
	# Snap Logic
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
