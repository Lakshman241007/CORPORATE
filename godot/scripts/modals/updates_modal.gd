extends VBoxContainer
## Updates / Patch Notes modal body.

signal close_requested

@onready var _sub: Label = $Subheading
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_sub.add_theme_font_override("font", CorporateFonts.semibold())
	_sub.add_theme_font_size_override("font_size", 13)
	_sub.add_theme_color_override("font_color", Color.html("#FACC15"))

	var f_med := CorporateFonts.medium()
	var f_bold := CorporateFonts.bold()
	for idx in [1, 2, 3]:
		var bullet: Label = get_node("List/Item%d/Bullet" % idx)
		var txt: Label = get_node("List/Item%d/Text" % idx)
		bullet.add_theme_font_override("font", f_bold)
		bullet.add_theme_font_size_override("font_size", 14)
		bullet.add_theme_color_override("font_color", Color.html("#FACC15"))
		txt.add_theme_font_override("font", f_med)
		txt.add_theme_font_size_override("font_size", 13)
		txt.add_theme_color_override("font_color", Color.html("#DCE0F2"))

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())
