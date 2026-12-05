extends VBoxContainer
## Credits modal body.

signal close_requested

@onready var _card: PanelContainer = $CreditsCard
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_card.add_theme_stylebox_override("panel", UiStyles.make_flat(Color.html("#17162A"), Color.html("#302D50"), 2, 14, 14))
	var f_med := CorporateFonts.medium()
	var f_semi := CorporateFonts.semibold()
	var rows := [
		["Row1", Color.WHITE],
		["Row2", Color.html("#FEF08A")],
		["Row3", Color.WHITE],
		["Row4", Color.html("#7DD3FC")],
	]
	for r in rows:
		var k: Label = _card.get_node("Rows/%s/Key" % r[0])
		var v: Label = _card.get_node("Rows/%s/Val" % r[0])
		k.add_theme_font_override("font", f_med)
		k.add_theme_font_size_override("font_size", 13)
		k.add_theme_color_override("font_color", Color.html("#A5AED1"))
		v.add_theme_font_override("font", f_semi)
		v.add_theme_font_size_override("font_size", 13)
		v.add_theme_color_override("font_color", r[1])

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, f_semi, 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())
