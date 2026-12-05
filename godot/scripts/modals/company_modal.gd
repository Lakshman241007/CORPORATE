extends VBoxContainer
## My Company modal body: executive HQ overview stat cards.

signal close_requested

@onready var _intro: Label = $IntroLabel
@onready var _note: Label = $NoteLabel
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_intro.add_theme_font_override("font", CorporateFonts.medium())
	_intro.add_theme_font_size_override("font_size", 14)
	_intro.add_theme_color_override("font_color", Color.html("#D4D8EE"))

	var card_sb := UiStyles.make_flat(Color.html("#17162A"), Color.html("#343154"), 2, 10, 12)
	var specs := [
		["ValuationCard", Color.html("#FEF08A")],
		["EmployeesCard", Color.WHITE],
		["FloorCard", Color.html("#7DD3FC")],
	]
	for item in specs:
		var card: PanelContainer = get_node("StatsGrid/%s" % item[0])
		card.add_theme_stylebox_override("panel", card_sb)
		var lbl_k: Label = card.get_node("VBox/Key")
		var lbl_v: Label = card.get_node("VBox/Val")
		lbl_k.add_theme_font_override("font", CorporateFonts.medium())
		lbl_k.add_theme_font_size_override("font_size", 12)
		lbl_k.add_theme_color_override("font_color", Color.html("#9AA3C2"))
		lbl_v.add_theme_font_override("font", CorporateFonts.bold())
		lbl_v.add_theme_font_size_override("font_size", 17)
		lbl_v.add_theme_color_override("font_color", item[1])

	_note.add_theme_font_override("font", CorporateFonts.medium())
	_note.add_theme_font_size_override("font_size", 12)
	_note.add_theme_color_override("font_color", Color.html("#94A3B8"))

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())
