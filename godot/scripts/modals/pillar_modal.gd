extends VBoxContainer
## Shared modal body for the 5 Bottom Dock pillars (build, hire, develop, grow, compete).

signal close_requested

const PILLAR_COPY: Dictionary = {
	"build": "Design and expand your corporate tower floor by floor—from open studio desks to executive penthouse suites.",
	"hire": "Recruit world-class engineers, product leads, finance directors, and operations executives with distinct traits.",
	"develop": "Ship market-defining products through R&D sprints, quality passes, and timed global launches.",
	"grow": "Scale recurring revenue, secure Series funding, expand into international hubs, and ring the IPO bell.",
	"compete": "Outmaneuver rival CEOs in dynamic market cycles, talent bidding wars, and global valuation rankings.",
}

var _pillar_id: String = "build"

@onready var _copy: Label = $CopyLabel
@onready var _back_btn: Button = $ActionsRow/ReturnButton


func _ready() -> void:
	_copy.add_theme_font_override("font", CorporateFonts.medium())
	_copy.add_theme_font_size_override("font_size", 14)
	_copy.add_theme_color_override("font_color", Color.html("#E0E4F5"))
	_copy.text = PILLAR_COPY.get(_pillar_id, "")

	UiStyles.style_button(
		_back_btn,
		Color.html("#282544"), Color.html("#36325C"), Color.html("#1D1B30"),
		Color.html("#CBD5E1"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.semibold(), 13
	)
	_back_btn.pressed.connect(func() -> void: close_requested.emit())


func set_pillar(pillar_id: String) -> void:
	_pillar_id = pillar_id
	if is_node_ready():
		_copy.text = PILLAR_COPY.get(_pillar_id, "")
