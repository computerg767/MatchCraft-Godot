# SettingPopup.gd
extends Window

# ====================
# Constants
# ====================
const SETTINGS_FILE_PATH = "user://settings.save"

# ====================
# Node References
# ====================
# Adjust the path to where you put the OptionButton
@onready var speak_checkbox: CheckBox = $MainContainer/Settings_HBox/Allignment_VBox/TTS_HBox/SpeakCheckBox
@onready var shape_option_button: OptionButton = $MainContainer/Settings_HBox/Allignment_VBox/CardShapeOption_HBox/ShapeOptionButton

# ====================
# Lifecycle Methods
# ====================
func _ready() -> void:
	_setup_ui()
	_connect_signals()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if visible:
			_refresh_ui_state()

# ====================
# Private Methods
# ====================
func _setup_ui() -> void:
	# Setup Checkbox
	speak_checkbox.button_pressed = GameSettings.tts_enabled
	
	# Setup Dropdown
	shape_option_button.clear()
	shape_option_button.add_item("Rectangle (Fill)") # Index 0
	shape_option_button.add_item("Square")           # Index 1
	shape_option_button.get_popup().add_theme_font_size_override("font_size", 128)
	
	# Select the current setting
	shape_option_button.selected = GameSettings.card_shape_mode

func _connect_signals() -> void:
	speak_checkbox.toggled.connect(_on_speak_checkbox_toggled)
	# Connect the dropdown signal
	shape_option_button.item_selected.connect(_on_shape_selected)

func _refresh_ui_state() -> void:
	speak_checkbox.button_pressed = GameSettings.tts_enabled
	shape_option_button.selected = GameSettings.card_shape_mode

func _save_settings() -> void:
	# Optional: Save to file
	# var save_file = FileAccess.open(SETTINGS_FILE_PATH, FileAccess.WRITE)
	# var data = {
	# 	"tts": GameSettings.tts_enabled,
	# 	"shape": GameSettings.card_shape_mode
	# }
	# save_file.store_line(JSON.stringify(data))
	# save_file.close()
	pass

# ====================
# Signal Handlers
# ====================
func _on_speak_checkbox_toggled(is_pressed: bool) -> void:
	GameSettings.tts_enabled = is_pressed
	_save_settings()

func _on_shape_selected(index: int) -> void:
	# 1. Update Global Settings
	GameSettings.card_shape_mode = index
	_save_settings()
	
	# 2. Find the Main Game node and tell it to recalculate layout
	# Assuming your main node is at the root or named "Main"
	var main_game = get_tree().root.get_node_or_null("Main") 
	# If your main scene root is named something else (like "Control"), use that name!
	
	
	if main_game and main_game.has_method("apply_shape_settings"):
		main_game.apply_shape_settings(index)
	else:
		# Fallback if we can't find Main: just update cards directly
		# (This won't fix the overflow, but it flips the shape)
		get_tree().call_group("cards", "set_shape_mode", index)
