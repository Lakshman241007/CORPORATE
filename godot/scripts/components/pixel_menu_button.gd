extends Control
## Handcrafted pixel-art main menu button matching PixelMenuButton.tsx.

signal activated(button_id: String)
signal hover_changed(is_hovered: bool)

@export var button_id: String = "play"
@export var label_text: String = "Play"
@export var sprite_name: String = "play"
@export var is_primary: bool = false

var focused_by_kb: bool = false:
	set(v):
		if focused_by_kb == v:
			return
		focused_by_kb = v
		if focused_by_kb:
			_trigger_shine()
		_refresh_visuals()

var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		if reduced_motion:
			_shine_progress = -1.0
			_spark_accum = 0.0
		_refresh_visuals()

var disabled_state: bool = false:
	set(v):
		disabled_state = v
		_hit_btn.disabled = disabled_state
		modulate.a = 0.5 if disabled_state else 1.0

var _hovered: bool = false
var _pressed: bool = false
var _shine_progress: float = -1.0
var _shine_timer: float = 0.0
var _idle_glint_accum: float = 0.0
var _idle_glint_progress: float = -1.0
var _spark_accum: float = 0.0
var _cursor_accum: float = 0.0
var _cursor_on: bool = true
var _pos_tween: Tween = null

@onready var _frame: MarginContainer = $OffsetRoot/PixelBox
@onready var _offset_root: Control = $OffsetRoot
@onready var _inner_fx: Control = $OffsetRoot/PixelBox/InnerClip
@onready var _slot_bg: ColorRect = $OffsetRoot/PixelBox/InnerClip/Row/IconSlotWrap/IconSlot
@onready var _slot_border: ReferenceRect = $OffsetRoot/PixelBox/InnerClip/Row/IconSlotWrap/IconSlot/SlotBorder
@onready var _sprite: TextureRect = $OffsetRoot/PixelBox/InnerClip/Row/IconSlotWrap/IconSlot/Center/PixelSprite
@onready var _label: Label = $OffsetRoot/PixelBox/InnerClip/Row/Label
@onready var _chevron: Control = $OffsetRoot/PixelBox/InnerClip/Row/ChevronWrap/Chevron
@onready var _sparks_overlay: Control = $OffsetRoot/SparksOverlay
@onready var _hit_btn: Button = $OffsetRoot/HitButton


func _ready() -> void:
	var content_h := 46 if is_primary else 43
	var total_h := content_h + 12 # step=3 -> 6px top + 6px bottom
	custom_minimum_size = Vector2(228, total_h)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	_frame.step = 3
	_inner_fx.custom_minimum_size = Vector2(0, content_h)

	_sprite.sprite_name = sprite_name
	_sprite.display_size = 22 if is_primary else 21
	_sprite.fps = 9.0 if sprite_name == "settings" else 8.0

	_label.text = label_text
	_label.add_theme_font_override("font", CorporateFonts.extrabold() if is_primary else CorporateFonts.semibold())
	_label.add_theme_font_size_override("font_size", 19 if is_primary else 15)

	var empty_sb := StyleBoxEmpty.new()
	for s_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		_hit_btn.add_theme_stylebox_override(s_name, empty_sb)
	_hit_btn.focus_mode = Control.FOCUS_NONE

	_hit_btn.mouse_entered.connect(_on_mouse_entered)
	_hit_btn.mouse_exited.connect(_on_mouse_exited)
	_hit_btn.button_down.connect(_on_button_down)
	_hit_btn.button_up.connect(_on_button_up)
	_hit_btn.pressed.connect(_on_pressed)
	_hit_btn.focus_entered.connect(_on_focus_entered)
	_hit_btn.focus_exited.connect(_on_focus_exited)

	_inner_fx.draw.connect(_on_draw_inner_fx)
	_chevron.draw.connect(_on_draw_chevron)
	_sparks_overlay.draw.connect(_on_draw_sparks)

	_refresh_visuals()


func setup(p_id: String, p_label: String, p_sprite: String, p_primary: bool) -> void:
	button_id = p_id
	label_text = p_label
	sprite_name = p_sprite
	is_primary = p_primary
	if is_node_ready():
		var content_h := 46 if is_primary else 43
		custom_minimum_size = Vector2(228, content_h + 12)
		_inner_fx.custom_minimum_size = Vector2(0, content_h)
		_sprite.sprite_name = sprite_name
		_sprite.display_size = 22 if is_primary else 21
		_sprite.fps = 9.0 if sprite_name == "settings" else 8.0
		_label.text = label_text
		_label.add_theme_font_override("font", CorporateFonts.extrabold() if is_primary else CorporateFonts.semibold())
		_label.add_theme_font_size_override("font_size", 19 if is_primary else 15)
		_refresh_visuals()


func _is_active() -> bool:
	return _hovered or focused_by_kb


func _trigger_shine() -> void:
	if reduced_motion:
		return
	_shine_progress = 0.0
	_shine_timer = 0.0


func _on_mouse_entered() -> void:
	if disabled_state:
		return
	_hovered = true
	_trigger_shine()
	hover_changed.emit(true)
	_play_hover_sfx()
	_refresh_visuals()


func _on_mouse_exited() -> void:
	_hovered = false
	_pressed = false
	hover_changed.emit(false)
	_refresh_visuals()


func _on_focus_entered() -> void:
	_trigger_shine()
	_refresh_visuals()


func _on_focus_exited() -> void:
	_refresh_visuals()


func _on_button_down() -> void:
	if disabled_state:
		return
	_pressed = true
	_refresh_visuals()


func _on_button_up() -> void:
	_pressed = false
	_refresh_visuals()


func _on_pressed() -> void:
	if disabled_state:
		return
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		if is_primary:
			audio.play_start()
		else:
			audio.play_click()
	activated.emit(button_id)


func _play_hover_sfx() -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_hover(is_primary)


func _refresh_visuals() -> void:
	if not is_node_ready():
		return
	var active := _is_active()

	# Palette matching PixelMenuButton.tsx
	var rim_t: Color
	var rim_m: Color
	var rim_b: Color
	var body_t: Color
	var body_m: Color
	var body_b: Color
	var glow := Color(0, 0, 0, 0)

	if is_primary:
		if active:
			rim_t = Color.html("#FFFDE7")
			rim_m = Color.html("#FDE047")
			rim_b = Color.html("#D97706")
		else:
			rim_t = Color.html("#FEF08A")
			rim_m = Color.html("#F5B932")
			rim_b = Color.html("#B45309")

		if _pressed:
			body_t = Color.html("#DF8E12")
			body_m = Color.html("#F5A81B")
			body_b = Color.html("#FACC15")
		elif active:
			body_t = Color.html("#FEF08A")
			body_m = Color.html("#FBBF24")
			body_b = Color.html("#EA8D0E")
		else:
			body_t = Color.html("#FDE047")
			body_m = Color.html("#FBB024")
			body_b = Color.html("#E08410")

		if not _pressed and active:
			glow = Color(250.0 / 255.0, 204.0 / 255.0, 21.0 / 255.0, 0.48)
	else:
		if active:
			rim_t = Color.html("#FEF08A")
			rim_m = Color.html("#DF9E42")
			rim_b = Color.html("#8C5A1E")
		else:
			rim_t = Color.html("#D8E0F2")
			rim_m = Color.html("#96A0BE")
			rim_b = Color.html("#5E6784")

		if _pressed:
			body_t = Color.html("#0C0E1A")
			body_m = Color.html("#131526")
			body_b = Color.html("#1A1D33")
		elif active:
			body_t = Color.html("#252845")
			body_m = Color.html("#1B1E36")
			body_b = Color.html("#131528")
		else:
			body_t = Color.html("#1C1E33")
			body_m = Color.html("#151728")
			body_b = Color.html("#0F111F")

		if not _pressed and active:
			glow = Color(245.0 / 255.0, 185.0 / 255.0, 70.0 / 255.0, 0.28)

	_frame.set_palette(rim_t, rim_m, rim_b, body_t, body_m, body_b, Color.html("#0B0A14"), glow, 1 if _pressed else 4)

	# Icon slot styling
	if is_primary:
		_slot_bg.color = Color(217.0 / 255.0, 119.0 / 255.0, 6.0 / 255.0, 0.30)
		_slot_border.border_color = Color(146.0 / 255.0, 64.0 / 255.0, 14.0 / 255.0, 0.45)
	elif active:
		_slot_bg.color = Color(18.0 / 255.0, 20.0 / 255.0, 38.0 / 255.0, 0.90)
		_slot_border.border_color = Color(245.0 / 255.0, 185.0 / 255.0, 66.0 / 255.0, 0.55)
	else:
		_slot_bg.color = Color(13.0 / 255.0, 15.0 / 255.0, 29.0 / 255.0, 0.80)
		_slot_border.border_color = Color.html("#2B2F4C")

	# Label colors & drop shadow
	if is_primary:
		_label.add_theme_color_override("font_color", Color.html("#1C1007"))
		_label.add_theme_color_override("font_shadow_color", Color(1.0, 250.0 / 255.0, 210.0 / 255.0, 0.7))
		_label.add_theme_constant_override("shadow_offset_x", 0)
		_label.add_theme_constant_override("shadow_offset_y", 1)
	else:
		_label.add_theme_color_override("font_color", Color.html("#FEF3C7") if active else Color.html("#F1F5FF"))
		_label.add_theme_color_override("font_shadow_color", Color(7.0 / 255.0, 8.0 / 255.0, 18.0 / 255.0, 0.92))
		_label.add_theme_constant_override("shadow_offset_x", 0)
		_label.add_theme_constant_override("shadow_offset_y", 2)

	_sprite.animate = active and not reduced_motion

	# Offset shift
	var target_pos := Vector2.ZERO
	if _pressed:
		target_pos = Vector2(2, 2)
	elif active and not reduced_motion:
		target_pos = Vector2(4, 0)

	if _pos_tween != null and _pos_tween.is_valid():
		_pos_tween.kill()
	if reduced_motion:
		_offset_root.position = target_pos
	else:
		_pos_tween = create_tween()
		_pos_tween.tween_property(_offset_root, "position", target_pos, 0.10)

	_inner_fx.queue_redraw()
	_chevron.queue_redraw()
	_sparks_overlay.queue_redraw()


func _process(delta: float) -> void:
	if reduced_motion:
		return

	var active := _is_active()
	var need_inner_redraw := false

	if _shine_progress >= 0.0:
		_shine_timer += delta
		var p := _shine_timer / 0.52
		if p >= 1.0:
			_shine_progress = -1.0
		else:
			_shine_progress = floor(p * 12.0) / 12.0
		need_inner_redraw = true

	if is_primary and not active:
		_idle_glint_accum = fmod(_idle_glint_accum + delta, 4.6)
		var frac := _idle_glint_accum / 4.6
		if frac >= 0.72:
			_idle_glint_progress = floor(((frac - 0.72) / 0.28) * 14.0) / 14.0
		else:
			_idle_glint_progress = -1.0
		need_inner_redraw = true
	elif _idle_glint_progress >= 0.0:
		_idle_glint_progress = -1.0
		need_inner_redraw = true

	if active:
		_spark_accum = fmod(_spark_accum + delta, 0.56)
		_cursor_accum = fmod(_cursor_accum + delta, 0.90)
		var next_cursor := _cursor_accum < 0.45
		if next_cursor != _cursor_on:
			_cursor_on = next_cursor
			_chevron.queue_redraw()
		_sparks_overlay.queue_redraw()

	if need_inner_redraw:
		_inner_fx.queue_redraw()


func _on_draw_inner_fx() -> void:
	var w := _inner_fx.size.x
	var h := _inner_fx.size.y
	if w <= 8.0 or h <= 8.0:
		return
	var active := _is_active()

	# Top 2px pixel bevel highlight
	var top_col := Color(0, 0, 0, 0.15) if _pressed else (Color(1, 253.0 / 255.0, 231.0 / 255.0, 0.90) if is_primary else (Color(254.0 / 255.0, 240.0 / 255.0, 138.0 / 255.0, 0.45) if active else Color(1, 1, 1, 0.18)))
	_inner_fx.draw_rect(Rect2(4, 0, w - 8, 2), top_col, true)

	# Bottom 2px pixel bevel shadow
	var bot_col := Color(143.0 / 255.0, 66.0 / 255.0, 5.0 / 255.0, 0.75) if is_primary else Color(0, 0, 0, 0.60)
	_inner_fx.draw_rect(Rect2(4, h - 2, w - 8, 2), bot_col, true)

	# Left vertical accent bar
	if is_primary:
		_inner_fx.draw_rect(Rect2(0, 6, 2, h - 12), Color(1, 253.0 / 255.0, 231.0 / 255.0, 0.70), true)
	elif active:
		_inner_fx.draw_rect(Rect2(0, 6, 2, h - 12), Color.html("#FACC15"), true)

	# Focus keyboard ring indicator
	if focused_by_kb:
		_inner_fx.draw_rect(Rect2(1, 1, w - 2, h - 2), Color.html("#FEF08A"), false, 1.5)

	# Idle golden glint (Play only)
	if is_primary and not active and _idle_glint_progress >= 0.0 and not reduced_motion:
		_draw_sweep(_inner_fx, w, h, _idle_glint_progress, Color(1.0, 252.0 / 255.0, 224.0 / 255.0, 0.45), 36.0)

	# Hover/focus shine sweep
	if active and _shine_progress >= 0.0 and not reduced_motion:
		var sc := Color(1.0, 1.0, 1.0, 0.55) if is_primary else Color(254.0 / 255.0, 240.0 / 255.0, 138.0 / 255.0, 0.25)
		_draw_sweep(_inner_fx, w, h, _shine_progress, sc, 44.0)


func _draw_sweep(canvas: Control, w: float, h: float, progress: float, col: Color, band_w: float) -> void:
	var x := lerpf(-band_w - 20.0, w + 40.0, progress)
	var slant := 14.0
	var pts := PackedVector2Array([
		Vector2(x, 0),
		Vector2(x + band_w, 0),
		Vector2(x + band_w - slant, h),
		Vector2(x - slant, h),
	])
	var alpha := col.a * sin(progress * PI)
	canvas.draw_colored_polygon(pts, Color(col.r, col.g, col.b, alpha))


func _on_draw_chevron() -> void:
	var active := _is_active()
	var alpha := 1.0 if active else (0.55 if is_primary else 0.0)
	if alpha <= 0.0:
		return
	var dot_col := Color.html("#3D220B") if is_primary else Color.html("#FACC15")
	dot_col.a = alpha
	var bar_col := Color.html("#1E130A") if is_primary else Color.html("#FEF08A")
	var bar_alpha := alpha
	if active and not reduced_motion and not _cursor_on:
		bar_alpha = 0.0
	bar_col.a = bar_alpha
	_chevron.draw_rect(Rect2(0, 4, 3, 3), dot_col, true)
	if bar_alpha > 0.0:
		_chevron.draw_rect(Rect2(5, 2, 3, 7), bar_col, true)


func _on_draw_sparks() -> void:
	if not _is_active() or reduced_motion:
		return
	var w := _sparks_overlay.size.x
	_draw_spark(_sparks_overlay, Vector2(8, -4), Vector2(-4, -4), _spark_accum / 0.56, Color.html("#FFFCE0") if is_primary else Color.html("#FDE047"))
	var p2 := fmod((_spark_accum + 0.18) / 0.56, 1.0)
	_draw_spark(_sparks_overlay, Vector2(w - 11, -4), Vector2(5, -4), p2, Color.html("#FEF08A") if is_primary else Color.html("#BAE6FD"))


func _draw_spark(canvas: Control, origin: Vector2, drift: Vector2, phase: float, col: Color) -> void:
	var step_idx := int(floor(phase * 4.0))
	if step_idx == 0 or step_idx >= 3:
		return
	var mult := 1.0 if step_idx == 1 else 1.4
	var pos := origin + drift * mult
	canvas.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), 3, 3), col, true)
