extends VBoxContainer
## Early Access Roadmap modal body.

signal close_requested

@onready var _p1: Label = $Paragraph1
@onready var _p2: Label = $Paragraph2
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_p1.add_theme_font_override("font", CorporateFonts.medium())
	_p1.add_theme_font_size_override("font_size", 14)
	_p1.add_theme_color_override("font_color", Color.html("#E0E4F5"))

	_p2.add_theme_font_override("font", CorporateFonts.medium())
	_p2.add_theme_font_size_override("font_size", 13)
	_p2.add_theme_color_override("font_color", Color.html("#B4BCD9"))

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())
