extends VBoxContainer
## Settings modal body: Music & Pixel SFX, Office Depth Parallax, Reduced Motion toggles.

signal setting_toggled(key: String, value: bool)
signal close_requested

const SETTINGS_ROWS: Array = [
	{
		"key": "sfx_enabled",
		"label": "Music & Pixel Sound Effects",
		"desc": "Ambient sunset lounge loop, hover ticks, and confirm chimes",
	},
	{
		"key": "parallax_enabled",
		"label": "Office Depth Parallax",
		"desc": "Subtle pixel-snapped skyline & desk camera shift",
	},
	{
		"key": "reduced_motion",
		"label": "Reduced Motion",
		"desc": "Pause idle shimmer sweeps and ambient scene motion",
	},
]

var _buttons: Dictionary = {}
var _current: Dictionary = {
	"sfx_enabled": true,
	"parallax_enabled": true,
	"reduced_motion": false,
}

@onready var _rows_box: VBoxContainer = $RowsBox
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_build_rows()
	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())
	refresh_values(_current)


func _build_rows() -> void:
	for child in _rows_box.get_children():
		child.queue_free()
	_buttons.clear()

	var row_sb := UiStyles.make_flat(Color.html("#17162A"), Color.html("#302D50"), 2, 12, 10)
	var f_semi := CorporateFonts.semibold()
	var f_med := CorporateFonts.medium()

	for opt in SETTINGS_ROWS:
		var key: String = opt["key"]
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", row_sb)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 14)
		panel.add_child(hb)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 2)
		hb.add_child(vb)

		var lbl := Label.new()
		lbl.text = opt["label"]
		lbl.add_theme_font_override("font", f_semi)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(lbl)

		var desc := Label.new()
		desc.text = opt["desc"]
		desc.add_theme_font_override("font", f_med)
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", Color.html("#9EA7C9"))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(desc)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(56, 32)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(_on_toggle_pressed.bind(key))
		hb.add_child(btn)

		_rows_box.add_child(panel)
		_buttons[key] = btn


func refresh_values(settings: Dictionary) -> void:
	_current = settings.duplicate()
	if not is_node_ready():
		return
	var f_bold := CorporateFonts.bold()
	for key in _buttons.keys():
		var btn: Button = _buttons[key]
		var on := bool(_current.get(key, false))
		btn.text = "ON" if on else "OFF"
		if on:
			UiStyles.style_button(
				btn,
				Color.html("#F59E0B"), Color.html("#FBBF24"), Color.html("#D97706"),
				Color.html("#FEF08A"), Color.html("#FFFDE7"),
				Color.html("#1E130A"), f_bold, 12
			)
		else:
			UiStyles.style_button(
				btn,
				Color.html("#23213A"), Color.html("#2F2C4D"), Color.html("#19172B"),
				Color.html("#5C5880"), Color.html("#8B85B5"),
				Color.html("#B6BEDA"), f_bold, 12
			)


func _on_toggle_pressed(key: String) -> void:
	var next := not bool(_current.get(key, false))
	_current[key] = next
	refresh_values(_current)
	setting_toggled.emit(key, next)
	if key != "sfx_enabled" or next:
		var audio := get_tree().get_first_node_in_group("audio_manager")
		if audio != null:
			audio.play_click()
