extends Control
## Five-pillar Bottom Dock integrated into the mahogany desk fascia.

signal pillar_selected(pillar_id: String)

const DOCK_ITEMS: Array = [
	{"id": "build", "label": "Build", "sprite": "company"},
	{"id": "hire", "label": "Hire", "sprite": "hire"},
	{"id": "develop", "label": "Develop", "sprite": "develop"},
	{"id": "grow", "label": "Grow", "sprite": "grow"},
	{"id": "compete", "label": "Compete", "sprite": "trophy"},
]

var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		_refresh_all_slots()

var active_id: String = "":
	set(v):
		active_id = v
		_refresh_all_slots()

var _slots: Dictionary = {}
var _hovered_id: String = ""
var _pressed_id: String = ""
var _shine_map: Dictionary = {}
var _spark_accum: float = 0.0

@onready var _bezel: PanelContainer = $Bezel
@onready var _frame: MarginContainer = $Bezel/PixelBox
@onready var _grid: HBoxContainer = $Bezel/PixelBox/InnerWrap/Columns
@onready var _sprite_scene: PackedScene = preload("res://scenes/components/pixel_sprite.tscn")


func _ready() -> void:
	custom_minimum_size = Vector2(360, 102)
	_frame.step = 3
	_frame.set_palette(
		Color.html("#FEF08A"), Color.html("#DF9B47"), Color.html("#9E5E1F"),
		Color.html("#181628"), Color.html("#131220"), Color.html("#0D0C17"),
		Color.html("#080710"), Color(0, 0, 0, 0), 4
	)

	var bezel_sb := StyleBoxFlat.new()
	bezel_sb.bg_color = Color(28.0 / 255.0, 13.0 / 255.0, 18.0 / 255.0, 0.90)
	bezel_sb.border_color = Color.html("#542622")
	bezel_sb.set_border_width_all(2)
	bezel_sb.content_margin_left = 3
	bezel_sb.content_margin_right = 3
	bezel_sb.content_margin_top = 3
	bezel_sb.content_margin_bottom = 3
	bezel_sb.shadow_color = Color(6.0 / 255.0, 4.0 / 255.0, 12.0 / 255.0, 0.85)
	bezel_sb.shadow_size = 8
	bezel_sb.shadow_offset = Vector2(0, 6)
	_bezel.add_theme_stylebox_override("panel", bezel_sb)

	_build_columns()
	_bezel.draw.connect(_on_draw_bezel_led)
	_refresh_all_slots()


func _build_columns() -> void:
	for child in _grid.get_children():
		child.queue_free()
	_slots.clear()

	var empty_sb := StyleBoxEmpty.new()
	var font_bold := CorporateFonts.bold()

	for idx in range(DOCK_ITEMS.size()):
		var item: Dictionary = DOCK_ITEMS[idx]
		var pid: String = item["id"]

		var slot := Control.new()
		slot.name = "Pillar_%s" % pid
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.custom_minimum_size = Vector2(56, 80)
		slot.clip_contents = true

		var fx := Control.new()
		fx.name = "Fx"
		fx.set_anchors_preset(Control.PRESET_FULL_RECT)
		fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(fx)

		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 8)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(vb)

		var icon_wrap := Control.new()
		icon_wrap.custom_minimum_size = Vector2(30, 30)
		icon_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(icon_wrap)

		var icon_center := CenterContainer.new()
		icon_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_wrap.add_child(icon_center)

		var sp := _sprite_scene.instantiate()
		sp.sprite_name = item["sprite"]
		sp.display_size = 24
		sp.fps = 7.0
		icon_center.add_child(sp)

		var lbl := Label.new()
		lbl.text = item["label"]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", font_bold)
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_shadow_color", Color.html("#090712"))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(lbl)

		var btn := Button.new()
		btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn.flat = true
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.focus_mode = Control.FOCUS_NONE
		for sn in ["normal", "hover", "pressed", "focus", "disabled"]:
			btn.add_theme_stylebox_override(sn, empty_sb)
		slot.add_child(btn)

		var has_sep := idx > 0
		fx.draw.connect(_on_draw_slot_fx.bind(pid, fx, has_sep))
		btn.mouse_entered.connect(_on_slot_hover.bind(pid, true))
		btn.mouse_exited.connect(_on_slot_hover.bind(pid, false))
		btn.button_down.connect(_on_slot_down.bind(pid))
		btn.button_up.connect(_on_slot_up.bind(pid))
		btn.pressed.connect(_on_slot_pressed.bind(pid))

		_grid.add_child(slot)
		_slots[pid] = {
			"slot": slot,
			"fx": fx,
			"icon_center": icon_center,
			"sprite": sp,
			"label": lbl,
			"tween": null,
		}


func _on_draw_bezel_led() -> void:
	var w := _bezel.size.x
	if w <= 32.0:
		return
	var lx := 16.0
	var rw := w - 32.0
	var mid := lx + rw * 0.5
	var c_edge := Color(253.0 / 255.0, 224.0 / 255.0, 71.0 / 255.0, 0.0)
	var c_mid := Color(253.0 / 255.0, 224.0 / 255.0, 71.0 / 255.0, 0.55)
	_bezel.draw_polygon(
		PackedVector2Array([Vector2(lx, -1), Vector2(mid, -1), Vector2(mid, 1), Vector2(lx, 1)]),
		PackedColorArray([c_edge, c_mid, c_mid, c_edge])
	)
	_bezel.draw_polygon(
		PackedVector2Array([Vector2(mid, -1), Vector2(lx + rw, -1), Vector2(lx + rw, 1), Vector2(mid, 1)]),
		PackedColorArray([c_mid, c_edge, c_edge, c_mid])
	)


func _on_slot_hover(pid: String, entered: bool) -> void:
	if entered:
		_hovered_id = pid
		if not reduced_motion:
			_shine_map[pid] = 0.0
		var audio := get_tree().get_first_node_in_group("audio_manager")
		if audio != null:
			audio.play_dock_hover()
	else:
		if _hovered_id == pid:
			_hovered_id = ""
		if _pressed_id == pid:
			_pressed_id = ""
	_refresh_slot(pid)


func _on_slot_down(pid: String) -> void:
	_pressed_id = pid
	_refresh_slot(pid)


func _on_slot_up(pid: String) -> void:
	if _pressed_id == pid:
		_pressed_id = ""
	_refresh_slot(pid)


func _on_slot_pressed(pid: String) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_click()
	pillar_selected.emit(pid)


func _refresh_all_slots() -> void:
	for pid in _slots.keys():
		_refresh_slot(pid)


func _refresh_slot(pid: String) -> void:
	if not _slots.has(pid):
		return
	var entry: Dictionary = _slots[pid]
	var is_hov := (_hovered_id == pid) or (active_id == pid)
	var is_prs := (_pressed_id == pid)

	var lbl: Label = entry["label"]
	lbl.add_theme_color_override("font_color", Color.html("#FEF08A") if is_hov else Color.html("#EEF2FF"))

	var sp: TextureRect = entry["sprite"]
	sp.animate = is_hov and not reduced_motion

	var ic: Control = entry["icon_center"]
	var target_y := 2.0 if is_prs else (-2.0 if (is_hov and not reduced_motion) else 0.0)
	var old_tw: Tween = entry["tween"]
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	if reduced_motion:
		ic.position.y = target_y
	else:
		var tw := create_tween()
		tw.tween_property(ic, "position:y", target_y, 0.10)
		entry["tween"] = tw

	var fx: Control = entry["fx"]
	fx.queue_redraw()


func _process(delta: float) -> void:
	if reduced_motion:
		return
	var active_any := false
	for pid in _shine_map.keys():
		var t_val: float = _shine_map[pid]
		if t_val >= 0.0:
			t_val += delta
			if t_val >= 0.52:
				_shine_map[pid] = -1.0
			else:
				_shine_map[pid] = t_val
				active_any = true
	if _hovered_id != "" or active_id != "" or active_any:
		_spark_accum = fmod(_spark_accum + delta, 0.56)
		for pid in _slots.keys():
			if _hovered_id == pid or active_id == pid or _shine_map.get(pid, -1.0) >= 0.0:
				_slots[pid]["fx"].queue_redraw()


func _on_draw_slot_fx(pid: String, fx: Control, has_sep: bool) -> void:
	var w := fx.size.x
	var h := fx.size.y
	if w <= 4.0 or h <= 4.0:
		return
	var is_hov := (_hovered_id == pid) or (active_id == pid)

	if is_hov:
		var c_t := Color(250.0 / 255.0, 204.0 / 255.0, 21.0 / 255.0, 0.14)
		var c_m := Color(38.0 / 255.0, 34.0 / 255.0, 63.0 / 255.0, 0.95)
		var c_b := Color.html("#17152B")
		fx.draw_polygon(
			PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h * 0.5), Vector2(0, h * 0.5)]),
			PackedColorArray([c_t, c_t, c_m, c_m])
		)
		fx.draw_polygon(
			PackedVector2Array([Vector2(0, h * 0.5), Vector2(w, h * 0.5), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([c_m, c_m, c_b, c_b])
		)

		# Top golden selection bar & bottom accent bar
		fx.draw_rect(Rect2(12, 0, maxf(4.0, w - 24), 3), Color.html("#FACC15"), true)
		fx.draw_rect(Rect2(16, h - 2, maxf(4.0, w - 32), 2), Color.html("#FEF08A"), true)

		# Shine sweep
		var st: float = _shine_map.get(pid, -1.0)
		if st >= 0.0 and not reduced_motion:
			var p: float = floorf((st / 0.52) * 12.0) / 12.0
			var gx := lerpf(-40.0, w + 40.0, p)
			var pts := PackedVector2Array([
				Vector2(gx, 0), Vector2(gx + 36, 0),
				Vector2(gx + 22, h), Vector2(gx - 14, h),
			])
			fx.draw_colored_polygon(pts, Color(254.0 / 255.0, 240.0 / 255.0, 138.0 / 255.0, 0.22 * sin(p * PI)))

		# Corner pixel spark
		if not reduced_motion:
			var step_idx := int(floor((_spark_accum / 0.56) * 4.0))
			if step_idx == 1 or step_idx == 2:
				var mult := 1.0 if step_idx == 1 else 1.4
				var sp := Vector2(w - 12, 8) + Vector2(4.0, -4.0) * mult
				fx.draw_rect(Rect2(roundf(sp.x), roundf(sp.y), 3, 3), Color.html("#FEF08A"), true)

	# Etched two-tone vertical separator
	if has_sep:
		fx.draw_rect(Rect2(0, 8, 1, h - 16), Color.html("#090812"), true)
		fx.draw_rect(Rect2(1, 8, 1, h - 16), Color.html("#353152"), true)
