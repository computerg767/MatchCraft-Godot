extends ScrollContainer

# How many selection pages you want
var page_count = 3
var icon_texture = preload("res://icon.svg")

# --- NEW SETTING ---
# Set this to the height (in pixels) of your Back/Close buttons + some padding
var top_bar_height = 50 
# -------------------

func _ready():
	# 1. Setup the list container
	var list = VBoxContainer.new()
	list.name = "PageList"
	list.add_theme_constant_override("separation", 0) 
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(list)

	# 2. Generate Pages
	for i in range(page_count):
		var page = create_page(i)
		list.add_child(page)
		
	# 3. Setup sizing and signals
	await get_tree().process_frame
	await get_tree().process_frame
	update_page_sizes()
	
	get_tree().root.size_changed.connect(update_page_sizes)
	scroll_ended.connect(_on_scroll_ended)

func create_page(index) -> VBoxContainer:
	var page = VBoxContainer.new()
	
	# --- NEW SPACER ---
	# This creates an empty space at the top of the page 
	# exactly the height of your top buttons.
	var top_spacer = Control.new()
	top_spacer.custom_minimum_size.y = top_bar_height
	# Make sure the spacer doesn't block mouse clicks if it overlaps something
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE 
	page.add_child(top_spacer)
	# ------------------
	
	# PREVIEW (Top - Expands)
	var texture_rect = TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL 
	page.add_child(texture_rect)
	
	# INSERT TEXT BOX (Middle)
	var line_edit = LineEdit.new()
	line_edit.placeholder_text = "Enter text for item..."
	line_edit.add_theme_font_size_override("font_size", 200)
	line_edit.custom_minimum_size.y = 200
	
	var text_margin = MarginContainer.new()
	text_margin.add_theme_constant_override("margin_left", 20)
	text_margin.add_theme_constant_override("margin_right", 20)
	text_margin.add_theme_constant_override("margin_bottom", 20)
	text_margin.add_child(line_edit)
	page.add_child(text_margin)
	
	# BUTTON (Bottom)
	var btn = Button.new()
	btn.text = "Import..."
	btn.add_theme_font_size_override("font_size", 200)
	btn.custom_minimum_size.y = 200
	page.add_child(btn)
	
	# Bottom Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size.y = 40
	page.add_child(spacer)
	
	return page

func update_page_sizes():
	var list_node = get_node_or_null("PageList")
	if not list_node: return
	
	var screen_size = get_viewport_rect().size
	
	# Force every page to match the current screen height exactly
	for page in list_node.get_children():
		page.custom_minimum_size = screen_size

func _on_scroll_ended():
	snap_to_closest_page()

func snap_to_closest_page():
	var screen_height = get_viewport_rect().size.y
	var current_y = scroll_vertical
	
	# Find which page is closest
	var page_index = round(current_y / screen_height)
	var target_y = page_index * screen_height
	
	if abs(current_y - target_y) < 5:
		return

	var tween = create_tween()
	tween.tween_property(self, "scroll_vertical", target_y, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
