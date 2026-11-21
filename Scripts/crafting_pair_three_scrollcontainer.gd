extends ScrollContainer

@export var page_count: int = 3
@export var icon_texture: Texture2D = preload("res://icon.svg")

var _is_snapping: bool = false

func _ready() -> void:
	var list := VBoxContainer.new()
	list.name = "PageList"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	add_child(list)

	for i in range(page_count):
		list.add_child(_create_page(i))

	await get_tree().process_frame
	_recalculate_pages()

	get_viewport().size_changed.connect(_recalculate_pages)
	if not scroll_ended.is_connected(_snap_to_page):
		scroll_ended.connect(_snap_to_page)

func _create_page(index: int) -> Control:
	var page := VBoxContainer.new()
	page.name = "Page_%s" % index
	page.add_theme_constant_override("separation", 20)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = 0

	var img := TextureRect.new()
	img.name = "HeroImage"
	img.texture = icon_texture
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	img.size_flags_vertical = 0
	img.custom_minimum_size = Vector2.ZERO
	page.add_child(img)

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

func _recalculate_pages() -> void:
	var list := get_node_or_null("PageList") as VBoxContainer
	if list == null:
		return

	var viewport_size := size
	for page in list.get_children():
		if not (page is Control):
			continue
		var img := page.get_node_or_null("HeroImage") as Control
		var footer := page.get_node_or_null("Footer") as Control

		page.custom_minimum_size = viewport_size

		var footer_h: float = 0.0
		if footer != null:
			footer.reset_size()
			footer_h = footer.get_combined_minimum_size().y

		if img != null:
			var img_h: float = maxf(viewport_size.y - footer_h - 40.0, 0.0)
			img.custom_minimum_size.y = img_h

func _snap_to_page() -> void:
	if _is_snapping:
		return
	var h: float = size.y
	if h <= 0.0:
		return

	var page_index: int = int(round(float(scroll_vertical) / h))
	var target: float = float(page_index) * h
	if absf(float(scroll_vertical) - target) < 5.0:
		return

	_is_snapping = true
	var tween := create_tween()
	tween.tween_property(self, "scroll_vertical", target, 0.25)		.set_trans(Tween.TRANS_SINE)		.set_ease(Tween.EASE_OUT)
	tween.finished.connect(func(): _is_snapping = false)
