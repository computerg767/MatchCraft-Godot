extends ScrollContainer

var page_count := 3
var icon_texture := preload("res://icon.svg")

func _ready():
	# Container that holds all pages vertically
	var list := VBoxContainer.new()
	list.name = "PageList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	add_child(list)

	# Create pages
	for i in range(page_count):
		list.add_child(create_page(i))

	# Recalculate after layout settles
	await get_tree().process_frame
	_recalculate_pages()

	# React to window resizing and scrolling
	get_viewport().size_changed.connect(_recalculate_pages)
	scroll_ended.connect(_snap_to_page)


# -------------------------------------------------------
#  PAGE CREATION
# -------------------------------------------------------
func create_page(index: int) -> Control:
	var page := VBoxContainer.new()
	page.name = "Page_%s" % index
	page.add_theme_constant_override("separation", 20)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = 0  # Important: page height controlled manually

	# --- IMAGE ---
	var img := TextureRect.new()
	img.name = "HeroImage"
	img.texture = icon_texture
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.size_flags_vertical = 0  # No auto-expand
	img.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	img.custom_minimum_size = Vector2.ZERO
	page.add_child(img)

	# --- FOOTER ---
	var footer := VBoxContainer.new()
	footer.name = "Footer"
	footer.size_flags_vertical = 0
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 20)

	var input := LineEdit.new()
	input.placeholder_text = "Enter text..."
	input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.add_theme_font_size_override("font_size", 100)

	var btn := Button.new()
	btn.text = "Import %s" % index
	btn.add_theme_font_size_override("font_size", 100)

	footer.add_child(input)
	footer.add_child(btn)
	page.add_child(footer)

	return page


# -------------------------------------------------------
#  PAGE LAYOUT SIZING
# -------------------------------------------------------
func _recalculate_pages():
	var list := get_node("PageList")
	var viewport_size := size

	for page in list.get_children():
		var img := page.get_node("HeroImage")
		var footer := page.get_node("Footer")

		# 1. Make each page exactly the size of the screen
		page.custom_minimum_size = viewport_size

		# 2. Get footer height
		footer.reset_size()
		var footer_h = footer.get_combined_minimum_size().y

		# 3. Image height = remaining screen space
		var img_h = max(viewport_size.y - footer_h - 40, 0)
		img.custom_minimum_size.y = img_h


# -------------------------------------------------------
#  PAGING / SNAPPING
# -------------------------------------------------------
func _snap_to_page():
	var h := size.y
	if h <= 0:
		return

	var page_index = round(scroll_vertical / h)
	var target = page_index * h

	var tween := create_tween()
	tween.tween_property(self, "scroll_vertical", target, 0.25)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
