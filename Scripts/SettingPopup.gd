# SettingPopup.gd
extends Window

# ====================
# Constants
# ====================
const SETTINGS_FILE_PATH = "user://settings.save"

# ====================
# Node References
# ====================
@onready var speak_checkbox: CheckBox = $MainContainer/TTS_HBox/SpeakCheckBox

# ====================
# Lifecycle Methods
# ====================
func _ready() -> void:
	_setup_checkbox()
	_connect_signals()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if visible:
			_refresh_checkbox_state()

# ====================
# Private Methods
# ====================
func _setup_checkbox() -> void:
	speak_checkbox.button_pressed = GameSettings.tts_enabled

func _connect_signals() -> void:
	speak_checkbox.toggled.connect(_on_speak_checkbox_toggled)

func _refresh_checkbox_state() -> void:
	speak_checkbox.button_pressed = GameSettings.tts_enabled

func _save_settings() -> void:
	# Optional: Save to file if needed
	# Example implementation:
	# var save_file = FileAccess.open(SETTINGS_FILE_PATH, FileAccess.WRITE)
	# save_file.store_line(str(GameSettings.tts_enabled))
	# save_file.close()
	pass

# ====================
# Signal Handlers
# ====================
func _on_speak_checkbox_toggled(is_pressed: bool) -> void:
	GameSettings.tts_enabled = is_pressed
	_save_settings()
