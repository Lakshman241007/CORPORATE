extends Control
## Floating Early Access information card matching EarlyAccessPanel.tsx.

signal activated

const SKYLINE_LIGHTS: Array = [
	[16, 24, 0, "#FDE047"],
	[26, 19, 2, "#FDBA74"],
	[34, 21, 1, "#FEF08A"],
	[37, 16, 3, "#FDE047"],
	[50, 23, 2, "#FDBA74"],
	[63, 25, 0, "#FEF08A"],
	[80, 18, 1, "#FDE047"],
	[83, 13, 3, "#FEF08A"],
	[83, 22, 0, "#FDBA74"],
	[94, 21, 2, "#FDE047"],
	[102, 15, 1, "#FEF08A"],
	[105, 20, 0, "#FDE047"],
	[113, 22, 3, "#FDBA74"],
]

var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		if reduced_motion:
			_tick = 0
		_refresh_visuals()

var _hovered: bool = false
var _pressed: bool = false
var _tick: int = 0
var _tick_accum: float = 0.0
var _pos_tween: Tween = null

@onready var _offset_root: Control = $OffsetRoot
@onready var _frame: MarginContainer = $OffsetRoot/PixelBox
@onready var _top_specular: ColorRect = $OffsetRoot/PixelBox/BodyBox/TopSpecular
@onready var _content_pad: MarginContainer = $OffsetRoot/PixelBox/BodyBox/ContentPad
@onready var _icon_slot: ColorRect = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/LeftGroup/IconSlot
@onready var _icon_border: ReferenceRect = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/LeftGroup/IconSlot/SlotBorder
@onready var _crown: TextureRect = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/LeftGroup/IconSlot/Center/CrownSprite
@onready var _title_label: Label = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/LeftGroup/TitleLabel
@onready var _info_bg: ColorRect = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/InfoBadge
@onready var _info_border: ReferenceRect = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/InfoBadge/InfoBorder
@onready var _info_label: Label = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/HeaderRow/InfoBadge/InfoLabel
@onready var _copy_label: Label = $OffsetRoot/PixelBox/BodyBox/ContentPad/ContentVBox/CopyLabel
@onready var _skyline_canvas: Control = $OffsetRoot/PixelBox/BodyBox/SkylineBox
@onready var _hit_btn: Button = $OffsetRoot/HitButton


func _ready() -> void:
	custom_minimum_size = Vector2(256, 214)
	_frame.step = 3

	_crown.sprite_name = "crown"
	_crown.display_size = 20
	_crown.fps = 2.5

	_title_label.add_theme_font_override("font", CorporateFonts.extrabold())
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.add_theme_color_override("font_color", Color.html("#FDE047"))
	_title_label.add_theme_color_override("font_shadow_color", Color.html("#110B1C"))
	_title_label.add_theme_constant_override("shadow_offset_x", 0)
	_title_label.add_theme_constant_override("shadow_offset_y", 2)

	_info_label.add_theme_font_override("font", CorporateFonts.bold())
	_info_label.add_theme_font_size_override("font_size", 10)

	_copy_label.add_theme_font_override("font", CorporateFonts.medium())
	_copy_label.add_theme_font_size_override("font_size", 13)
	_copy_label.add_theme_color_override("font_color", Color.html("#EFEFF9"))
	_copy_label.add_theme_color_override("font_shadow_color", Color(10.0 / 255.0, 8.0 / 255.0, 20.0 / 255.0, 0.85))
	_copy_label.add_theme_constant_override("shadow_offset_x", 0)
	_copy_label.add_theme_constant_override("shadow_offset_y", 1)

	var empty_sb := StyleBoxEmpty.new()
	for s_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		_hit_btn.add_theme_stylebox_override(s_name, empty_sb)
	_hit_btn.focus_mode = Control.FOCUS_NONE

	_hit_btn.mouse_entered.connect(_on_mouse_entered)
	_hit_btn.mouse_exited.connect(_on_mouse_exited)
	_hit_btn.button_down.connect(_on_button_down)
	_hit_btn.button_up.connect(_on_button_up)
	_hit_btn.pressed.connect(_on_pressed)
	_skyline_canvas.draw.connect(_on_draw_skyline)

	_refresh_visuals()


func _process(delta: float) -> void:
	if reduced_motion:
		return
	_tick_accum += delta
	if _tick_accum >= 0.52:
		_tick_accum = fmod(_tick_accum, 0.52)
		_tick = (_tick + 1) % 8
		_skyline_canvas.queue_redraw()


func _on_mouse_entered() -> void:
	_hovered = true
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_hover(false)
	_refresh_visuals()


func _on_mouse_exited() -> void:
	_hovered = false
	_pressed = false
	_refresh_visuals()


func _on_button_down() -> void:
	_pressed = true
	_refresh_visuals()


func _on_button_up() -> void:
	_pressed = false
	_refresh_visuals()


func _on_pressed() -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_click()
	activated.emit()


func _refresh_visuals() -> void:
	if not is_node_ready():
		return

	var rim_t := Color.html("#FFFDE7") if _hovered else Color.html("#FEF08A")
	var rim_m := Color.html("#FACC15") if _hovered else Color.html("#E5A045")
	var rim_b := Color.html("#D97706") if _hovered else Color.html("#9E5B1B")
	var glow := Color(250.0 / 255.0, 204.0 / 255.0, 21.0 / 255.0, 0.32) if _hovered else Color(0, 0, 0, 0)

	_frame.set_palette(
		rim_t, rim_m, rim_b,
		Color.html("#19162C"), Color.html("#1F1934"), Color.html("#2D1C38"),
		Color.html("#080710"), glow, 2 if _pressed else 5
	)

	_top_specular.color = Color(254.0 / 255.0, 240.0 / 255.0, 138.0 / 255.0, 0.45) if _hovered else Color(1.0, 228.0 / 255.0, 181.0 / 255.0, 0.22)
	_icon_slot.color = Color.html("#2C213B") if _hovered else Color.html("#131022")
	_icon_border.border_color = Color(250.0 / 255.0, 204.0 / 255.0, 21.0 / 255.0, 0.7) if _hovered else Color.html("#3F345C")

	_info_bg.color = Color.html("#FACC15") if _hovered else Color.html("#131022")
	_info_border.border_color = Color.html("#FEF08A") if _hovered else Color.html("#3E345B")
	_info_label.add_theme_color_override("font_color", Color.html("#1C1106") if _hovered else Color.html("#C8C2E4"))

	_crown.fps = 7.0 if _hovered else 2.5
	_crown.animate = not reduced_motion

	var target_pos := Vector2.ZERO
	if _pressed:
		target_pos = Vector2(0, 1)
	elif _hovered and not reduced_motion:
		target_pos = Vector2(0, -2)

	if _pos_tween != null and _pos_tween.is_valid():
		_pos_tween.kill()
	if reduced_motion:
		_offset_root.position = target_pos
	else:
		_pos_tween = create_tween()
		_pos_tween.tween_property(_offset_root, "position", target_pos, 0.10)

	_skyline_canvas.queue_redraw()


func _on_draw_skyline() -> void:
	var w := _skyline_canvas.size.x
	var h := _skyline_canvas.size.y
	if w <= 1.0 or h <= 1.0:
		return

	# Top divider line
	_skyline_canvas.draw_rect(Rect2(0, 0, w, 1), Color(59.0 / 255.0, 40.0 / 255.0, 72.0 / 255.0, 0.45), true)

	# Sunset horizon glow behind skyline
	var glow_h := 46.0
	var glow_top := h - glow_h
	_skyline_canvas.draw_polygon(
		PackedVector2Array([Vector2(0, glow_top), Vector2(w, glow_top), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([
			Color(194.0 / 255.0, 93.0 / 255.0, 123.0 / 255.0, 0.0),
			Color(194.0 / 255.0, 93.0 / 255.0, 123.0 / 255.0, 0.0),
			Color(245.0 / 255.0, 158.0 / 255.0, 108.0 / 255.0, 0.65),
			Color(245.0 / 255.0, 158.0 / 255.0, 108.0 / 255.0, 0.65),
		])
	)

	var sx := w / 128.0
	var sy := h / 32.0

	# Far purple twilight buildings
	var c_far := Color.html("#3B2349")
	for b in [[6, 18, 10, 14], [44, 15, 9, 17], [68, 16, 11, 16], [108, 14, 12, 18]]:
		_skyline_canvas.draw_rect(Rect2(b[0] * sx, b[1] * sy, b[2] * sx, b[3] * sy), c_far, true)

	# Foreground dark silhouette skyline
	var c_sil := Color.html("#120D1E")
	var sils: Array = [
		[0, 27, 128, 5], [2, 24, 8, 8], [14, 21, 9, 11], [24, 17, 7, 15],
		[35, 9, 1, 4], [34, 13, 3, 3], [32, 16, 9, 16],
		[47, 20, 10, 12], [60, 22, 10, 10],
		[78, 11, 9, 21], [81, 8, 3, 3], [82, 5, 1, 3],
		[92, 18, 7, 14], [100, 12, 8, 20], [103, 9, 2, 3],
		[110, 19, 10, 13], [121, 23, 7, 9],
	]
	for s in sils:
		_skyline_canvas.draw_rect(Rect2(s[0] * sx, s[1] * sy, s[2] * sx, s[3] * sy), c_sil, true)

	# Pulsing aviation beacon on tall tower spire
	var beacon_col := Color.html("#FB7185") if (_tick % 2 == 0) else Color.html("#881337")
	_skyline_canvas.draw_rect(Rect2(82 * sx, 4 * sy, 1 * sx, 1 * sy), beacon_col, true)

	# Warm sunset horizon rim pixels
	var rim_orange := Color.html("#FDBA74")
	var rim_gold := Color.html("#FDE047")
	_skyline_canvas.draw_rect(Rect2(14 * sx, 20 * sy, 9 * sx, 1 * sy), Color(rim_orange.r, rim_orange.g, rim_orange.b, 0.60), true)
	_skyline_canvas.draw_rect(Rect2(32 * sx, 15 * sy, 9 * sx, 1 * sy), Color(rim_orange.r, rim_orange.g, rim_orange.b, 0.70), true)
	_skyline_canvas.draw_rect(Rect2(78 * sx, 10 * sy, 9 * sx, 1 * sy), Color(rim_gold.r, rim_gold.g, rim_gold.b, 0.65), true)
	_skyline_canvas.draw_rect(Rect2(100 * sx, 11 * sy, 8 * sx, 1 * sy), Color(rim_orange.r, rim_orange.g, rim_orange.b, 0.65), true)

	# Twinkling golden pixel windows
	for light in SKYLINE_LIGHTS:
		var bright := ((_tick + int(light[2])) % 4) != 0
		var col := Color.html(light[3])
		col.a = 0.95 if bright else 0.28
		_skyline_canvas.draw_rect(Rect2(float(light[0]) * sx, float(light[1]) * sy, 2.0 * sx, 2.0 * sy), col, true)
