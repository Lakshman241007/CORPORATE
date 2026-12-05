extends VBoxContainer
## Leaderboards modal body: displays offline NPC rival standings preview with explicit backend notice.

signal close_requested

const PREVIEW_ROWS: Array = [
	{"rank": "1", "ceo": "V. Sterling (NPC)", "company": "Apex Dynamics", "valuation": "$4.82B", "staff": "640", "highlight": false},
	{"rank": "2", "ceo": "M. Sato (NPC)", "company": "Kuroda Systems", "valuation": "$3.95B", "staff": "512", "highlight": false},
	{"rank": "3", "ceo": "E. Vance (NPC)", "company": "Meridian Corp", "valuation": "$2.71B", "staff": "418", "highlight": false},
	{"rank": "4", "ceo": "L. Chen (NPC)", "company": "Northstar Labs", "valuation": "$1.89B", "staff": "295", "highlight": false},
	{"rank": "5", "ceo": "You (CEO)", "company": "Founders HQ", "valuation": "$420M", "staff": "64", "highlight": true},
]

@onready var _notice_box: PanelContainer = $NoticeBox
@onready var _notice_lbl: Label = $NoticeBox/NoticeLabel
@onready var _rows_box: VBoxContainer = $TableBox
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_notice_box.add_theme_stylebox_override("panel", UiStyles.make_flat(Color.html("#17162A"), Color.html("#343154"), 2, 12, 8))
	_notice_lbl.add_theme_font_override("font", CorporateFonts.medium())
	_notice_lbl.add_theme_font_size_override("font_size", 12)
	_notice_lbl.add_theme_color_override("font_color", Color.html("#A2ABD0"))

	_build_table()

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())


func _build_table() -> void:
	var f_semi := CorporateFonts.semibold()
	var f_bold := CorporateFonts.bold()
	var f_med := CorporateFonts.medium()

	# Header
	var hdr := _make_row(["#", "CEO", "Company", "Valuation", "Staff"], f_semi, 12, Color.html("#A2ABD0"), false)
	_rows_box.add_child(hdr)

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 2)
	div.color = Color.html("#333052")
	_rows_box.add_child(div)

	for idx in range(PREVIEW_ROWS.size()):
		var r: Dictionary = PREVIEW_ROWS[idx]
		var hl: bool = r["highlight"]
		var row_panel := PanelContainer.new()
		var bg := Color(42.0 / 255.0, 36.0 / 255.0, 68.0 / 255.0, 0.80) if hl else Color(0, 0, 0, 0)
		row_panel.add_theme_stylebox_override("panel", UiStyles.make_flat(bg, Color(0, 0, 0, 0), 0, 6, 7))
		var col := Color.html("#FEF08A") if hl else Color.html("#E4E7F5")
		row_panel.add_child(_make_row([r["rank"], r["ceo"], r["company"], r["valuation"], r["staff"]], f_bold if hl else f_med, 13, col, hl))
		_rows_box.add_child(row_panel)

		if idx < PREVIEW_ROWS.size() - 1:
			var sep := ColorRect.new()
			sep.custom_minimum_size = Vector2(0, 1)
			sep.color = Color.html("#25233E")
			_rows_box.add_child(sep)


func _make_row(cells: Array, font: Font, fsize: int, primary_col: Color, hl: bool) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	var widths := [26, 130, 128, 80, 48]
	var aligns := [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_RIGHT, HORIZONTAL_ALIGNMENT_RIGHT]
	for i in range(cells.size()):
		var lbl := Label.new()
		lbl.text = cells[i]
		lbl.custom_minimum_size = Vector2(widths[i], 0)
		if i == 1 or i == 2:
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.horizontal_alignment = aligns[i]
		lbl.add_theme_font_override("font", CorporateFonts.bold() if (i == 0 or i == 3) else font)
		lbl.add_theme_font_size_override("font_size", fsize)
		var c := primary_col
		if not hl and (i == 2 or i == 4) and primary_col != Color.html("#A2ABD0"):
			c = Color.html("#C5CBE6")
		lbl.add_theme_color_override("font_color", c)
		hb.add_child(lbl)
	return hb
