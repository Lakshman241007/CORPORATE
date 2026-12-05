extends Control
## Handcrafted pixel-art CORPORATE logo lockup:
## - Twinkling 3-tower skyscraper + rising golden bar graph & curved arrow emblem
## - 3D-extruded slanted ice-white CORPORATE wordmark with diagonal glint sweep
## - Beveled dark-navy "COMPANY MANAGEMENT SIMULATOR" subtitle plaque
## - Flanked "v1.0  EARLY ACCESS" golden-bordered PixelBox badge
## - Quantized 2-step vertical floating animation (respects reduced_motion)

const EMBLEM_W: int = 122
const EMBLEM_H: int = 46

var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		if reduced_motion:
			_tick = 0
			_float_offset_y = 0.0
			_glint_progress = -1.0
			_rebuild_emblem()
			_update_float_position()
			queue_redraw()

var compact: bool = false:
	set(v):
		compact = v
		var s := 0.85 if compact else 1.0
		pivot_offset = Vector2.ZERO
		scale = Vector2(s, s)
		update_minimum_size()


func _get_minimum_size() -> Vector2:
	var s := 0.85 if compact else 1.0
	return Vector2(454.0 * s, 198.0 * s)

var _tick: int = 0
var _tick_accum: float = 0.0
var _float_accum: float = 0.0
var _float_offset_y: float = 0.0
var _glint_accum: float = 0.0
var _glint_progress: float = -1.0
var _emblem_tex: ImageTexture = null
var _wordmark_font: Font = null
var _sub_font: Font = null

@onready var _root_box: VBoxContainer = $FloatRoot
@onready var _emblem_rect: TextureRect = $FloatRoot/EmblemWrap/EmblemRect
@onready var _wordmark_canvas: Control = $FloatRoot/WordmarkCanvas
@onready var _version_badge: MarginContainer = $FloatRoot/VersionRow/VersionBadge
@onready var _version_label: Label = $FloatRoot/VersionRow/VersionBadge/BadgeContent/VersionLabel


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wordmark_font = CorporateFonts.black()
	_sub_font = CorporateFonts.extrabold()

	_version_badge.step = 2
	_version_badge.set_palette(
		Color.html("#FEF08A"), Color.html("#F5B942"), Color.html("#B4691E"),
		Color.html("#5E351E"), Color.html("#472516"), Color.html("#331910"),
		Color.html("#090A14"), Color(0, 0, 0, 0), 3
	)
	_version_label.add_theme_font_override("font", CorporateFonts.extrabold())
	_version_label.add_theme_font_size_override("font_size", 11)
	_version_label.add_theme_color_override("font_color", Color.html("#FEF08A"))

	_wordmark_canvas.draw.connect(_on_draw_wordmark)
	_rebuild_emblem()
	custom_minimum_size = Vector2(454, 198)


func _process(delta: float) -> void:
	if reduced_motion:
		return

	# Emblem twinkle tick (every 0.38s)
	_tick_accum += delta
	if _tick_accum >= 0.38:
		_tick_accum = fmod(_tick_accum, 0.38)
		_tick = (_tick + 1) % 16
		_rebuild_emblem()

	# Quantized 2-step logo float (3.2s period -> 0px / -2px)
	_float_accum = fmod(_float_accum + delta, 3.2)
	var next_float := -2.0 if _float_accum >= 1.6 else 0.0
	if next_float != _float_offset_y:
		_float_offset_y = next_float
		_update_float_position()

	# Diagonal pixel glint sweep (4.6s cycle, sweeps during final 28%)
	_glint_accum = fmod(_glint_accum + delta, 4.6)
	var frac := _glint_accum / 4.6
	if frac >= 0.72:
		var raw_p := (frac - 0.72) / 0.28
		# 14 quantized steps
		_glint_progress = floor(raw_p * 14.0) / 14.0
	else:
		_glint_progress = -1.0
	_wordmark_canvas.queue_redraw()


func _update_float_position() -> void:
	if _root_box != null:
		_root_box.position.y = _float_offset_y


func _rebuild_emblem() -> void:
	var img := Image.create(EMBLEM_W, EMBLEM_H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var w1 := Color.html("#FEF08A") if (_tick % 4 == 0) else Color.html("#E2EEFF")
	var w2 := Color.html("#7DD3FC") if (_tick % 5 == 2) else Color.html("#E2EEFF")
	var w3 := Color.html("#FEF08A") if (_tick % 6 == 3) else Color.html("#C8DDF8")
	var arrow_glow := Color.html("#FEF9C3") if (_tick % 8 < 2) else Color.html("#FACC15")

	# Center tower neon magenta halo + dark navy silhouette
	var c_pink := Color.html("#F080C8")
	var c_pink2 := Color.html("#EC7AC4")
	var c_navy_halo := Color.html("#0D173A")
	var c_navy_halo2 := Color.html("#0E1940")

	# Stepped polygons via scanlines for 100% crisp pixel edges
	# Center tower halo (M44 12 ... down to y=42)
	PixelPrimitives.px(img, 44, 12, 23, 30, c_pink)
	PixelPrimitives.px(img, 46, 10, 21, 2, c_pink)
	PixelPrimitives.px(img, 48, 8, 17, 2, c_pink)
	PixelPrimitives.px(img, 51, 6, 12, 2, c_pink)
	PixelPrimitives.px(img, 54, 4, 7, 2, c_pink)
	PixelPrimitives.px(img, 57, 2, 4, 2, c_pink)
	PixelPrimitives.px(img, 45, 13, 21, 29, c_navy_halo)
	PixelPrimitives.px(img, 47, 11, 19, 2, c_navy_halo)
	PixelPrimitives.px(img, 49, 9, 15, 2, c_navy_halo)
	PixelPrimitives.px(img, 52, 7, 10, 2, c_navy_halo)
	PixelPrimitives.px(img, 55, 5, 5, 2, c_navy_halo)
	PixelPrimitives.px(img, 57, 4, 3, 1, c_navy_halo)

	# Left tower halo
	PixelPrimitives.px(img, 23, 30, 22, 12, c_pink2)
	PixelPrimitives.px(img, 26, 28, 19, 2, c_pink2)
	PixelPrimitives.px(img, 29, 26, 16, 2, c_pink2)
	PixelPrimitives.px(img, 32, 24, 13, 2, c_pink2)
	PixelPrimitives.px(img, 35, 22, 10, 2, c_pink2)
	PixelPrimitives.px(img, 39, 20, 6, 2, c_pink2)
	PixelPrimitives.px(img, 25, 31, 20, 11, c_navy_halo2)
	PixelPrimitives.px(img, 28, 29, 17, 2, c_navy_halo2)
	PixelPrimitives.px(img, 31, 27, 14, 2, c_navy_halo2)
	PixelPrimitives.px(img, 34, 25, 11, 2, c_navy_halo2)
	PixelPrimitives.px(img, 37, 23, 8, 2, c_navy_halo2)
	PixelPrimitives.px(img, 41, 22, 4, 1, c_navy_halo2)

	# Right tower halo
	PixelPrimitives.px(img, 66, 17, 5, 25, c_pink2)
	PixelPrimitives.px(img, 71, 19, 3, 23, c_pink2)
	PixelPrimitives.px(img, 74, 21, 3, 21, c_pink2)
	PixelPrimitives.px(img, 77, 23, 3, 19, c_pink2)
	PixelPrimitives.px(img, 67, 19, 4, 23, c_navy_halo2)
	PixelPrimitives.px(img, 71, 21, 3, 21, c_navy_halo2)
	PixelPrimitives.px(img, 74, 23, 3, 19, c_navy_halo2)
	PixelPrimitives.px(img, 77, 25, 2, 17, c_navy_halo2)

	# Left tower facet & windows
	PixelPrimitives.px(img, 27, 31, 16, 11, Color.html("#132559"))
	PixelPrimitives.px(img, 33, 25, 10, 17, Color.html("#132559"))
	var c_ice := Color.html("#E2EEFF")
	PixelPrimitives.px(img, 29, 34, 2, 2, w2)
	PixelPrimitives.px(img, 33, 34, 2, 2, c_ice)
	PixelPrimitives.px(img, 37, 34, 2, 2, c_ice)
	PixelPrimitives.px(img, 29, 38, 2, 2, c_ice)
	PixelPrimitives.px(img, 33, 38, 2, 2, w1)
	PixelPrimitives.px(img, 37, 38, 2, 2, c_ice)
	PixelPrimitives.px(img, 35, 30, 2, 2, c_ice)
	PixelPrimitives.px(img, 39, 28, 2, 2, c_ice)

	# Center skyscraper two-tone architectural facets
	var c_ct_l := Color.html("#162A64")
	var c_ct_r := Color.html("#0B1538")
	for y in range(6, 42):
		var left_x := 60 - int(floor(float(y - 6) * 14.0 / 8.0)) if y < 14 else 46
		var right_x := 60 + int(ceil(float(y - 6) * 6.0 / 5.0)) if y < 11 else 66
		PixelPrimitives.px(img, left_x, y, 60 - left_x, 1, c_ct_l)
		PixelPrimitives.px(img, 60, y, right_x - 60, 1, c_ct_r)
	PixelPrimitives.px(img, 57, 6, 3, 1, Color.html("#A5B4FC"))
	PixelPrimitives.px(img, 54, 8, 3, 1, Color.html("#818CF8"))
	PixelPrimitives.px(img, 51, 10, 3, 1, Color.html("#818CF8"))
	PixelPrimitives.px(img, 48, 12, 3, 1, Color.html("#818CF8"))

	# Center tower glowing pixel window grid
	var win_grid: Array = [
		[48, 16, w1], [52, 14, Color.WHITE], [56, 12, Color.WHITE],
		[48, 20, Color.WHITE], [52, 18, w2], [56, 16, Color.WHITE],
		[48, 24, Color.WHITE], [52, 22, Color.WHITE], [56, 20, w3],
		[48, 28, w3], [52, 26, Color.WHITE], [56, 24, Color.WHITE],
		[48, 32, Color.WHITE], [52, 30, Color.WHITE], [56, 28, w1],
		[48, 36, Color.WHITE], [52, 34, w2], [56, 32, Color.WHITE],
		[48, 40, Color.html("#C8DDF8")], [52, 38, Color.WHITE], [56, 36, Color.WHITE],
	]
	for wg in win_grid:
		PixelPrimitives.px(img, wg[0], wg[1], 3, 2, wg[2])

	# Right tower windows
	var c_rt_win := Color.html("#93C5FD")
	PixelPrimitives.px(img, 69, 23, 2, 2, c_rt_win)
	PixelPrimitives.px(img, 73, 25, 2, 2, w1)
	PixelPrimitives.px(img, 69, 27, 2, 2, c_rt_win)
	PixelPrimitives.px(img, 73, 29, 2, 2, c_rt_win)
	PixelPrimitives.px(img, 69, 31, 2, 2, w2)
	PixelPrimitives.px(img, 73, 33, 2, 2, c_rt_win)
	PixelPrimitives.px(img, 69, 35, 2, 2, c_rt_win)

	# Rising Golden Bar Chart + Arrow Backing
	var c_bg_dark := Color.html("#0B122E")
	PixelPrimitives.px(img, 78, 28, 27, 13, c_bg_dark)
	PixelPrimitives.px(img, 83, 26, 22, 2, c_bg_dark)
	PixelPrimitives.px(img, 88, 24, 17, 2, c_bg_dark)
	PixelPrimitives.px(img, 92, 22, 13, 2, c_bg_dark)
	PixelPrimitives.px(img, 96, 20, 9, 2, c_bg_dark)
	PixelPrimitives.px(img, 97, 15, 9, 5, c_bg_dark)

	# 5 Rising Bars
	var bars: Array = [
		[80, 37, 4, "#F59E0B", "#FEF08A"],
		[85, 35, 6, "#F59E0B", "#FEF08A"],
		[90, 32, 9, "#FBBF24", "#FEF08A"],
		[95, 29, 12, "#FBBF24", "#FEF08A"],
		[100, 26, 15, "#FACC15", "#FEF9C3"],
	]
	for b in bars:
		PixelPrimitives.px(img, b[0], b[1], 3, b[2], Color.html(b[3]))
		PixelPrimitives.px(img, b[0], b[1], 3, 1, Color.html(b[4]))

	# Curved ascending golden arrow
	PixelPrimitives.px(img, 79, 33, 4, 2, arrow_glow)
	PixelPrimitives.px(img, 83, 32, 4, 2, arrow_glow)
	PixelPrimitives.px(img, 87, 30, 4, 2, arrow_glow)
	PixelPrimitives.px(img, 91, 28, 4, 2, arrow_glow)
	PixelPrimitives.px(img, 94, 25, 4, 3, arrow_glow)
	PixelPrimitives.px(img, 97, 22, 4, 3, arrow_glow)
	PixelPrimitives.px(img, 96, 17, 8, 2, Color.html("#FEF08A"))
	PixelPrimitives.px(img, 98, 19, 6, 2, arrow_glow)
	PixelPrimitives.px(img, 101, 21, 3, 3, Color.html("#F59E0B"))
	PixelPrimitives.px(img, 102, 24, 2, 1, Color.html("#D97706"))

	if _emblem_tex == null:
		_emblem_tex = ImageTexture.create_from_image(img)
	else:
		_emblem_tex.update(img)
	if _emblem_rect != null:
		_emblem_rect.texture = _emblem_tex


func _on_draw_wordmark() -> void:
	# Exact 490x98 viewBox mapped cleanly to 454x91px widget size
	var sx := _wordmark_canvas.size.x / 490.0
	var sy := _wordmark_canvas.size.y / 98.0

	# 1. Stepped Dark-Navy Subtitle Ribbon
	_wordmark_canvas.draw_rect(Rect2(40 * sx, 61 * sy, 410 * sx, 28 * sy), Color.html("#080E26"), true)
	_wordmark_canvas.draw_rect(Rect2(44 * sx, 63 * sy, 402 * sx, 24 * sy), Color.html("#0C163B"), true)
	_wordmark_canvas.draw_rect(Rect2(46 * sx, 64 * sy, 398 * sx, 1 * sy), Color.html("#2A4078"), true)
	_wordmark_canvas.draw_rect(Rect2(46 * sx, 86 * sy, 398 * sx, 2 * sy), Color.html("#1C2D5E"), true)
	_wordmark_canvas.draw_rect(Rect2(46 * sx, 89 * sy, 398 * sx, 4 * sy), Color.html("#09112E"), true)
	_wordmark_canvas.draw_rect(Rect2(52 * sx, 93 * sy, 386 * sx, 2 * sy), Color.html("#060A1E"), true)

	# Golden pixel studs
	_wordmark_canvas.draw_rect(Rect2(52 * sx, 73 * sy, 3 * sx, 3 * sy), Color.html("#FACC15"), true)
	_wordmark_canvas.draw_rect(Rect2(52 * sx, 73 * sy, 2 * sx, 1 * sy), Color.html("#FEF08A"), true)
	_wordmark_canvas.draw_rect(Rect2(435 * sx, 73 * sy, 3 * sx, 3 * sy), Color.html("#FACC15"), true)
	_wordmark_canvas.draw_rect(Rect2(435 * sx, 73 * sy, 2 * sx, 1 * sy), Color.html("#FEF08A"), true)

	# Subtitle: COMPANY MANAGEMENT SIMULATOR
	if _sub_font != null:
		var sub_text := "COMPANY MANAGEMENT SIMULATOR"
		var sub_size := int(round(14.5 * sx))
		var tracking := 3.3 * sx
		var total_w := 0.0
		for i in range(sub_text.length()):
			var ch := sub_text.substr(i, 1)
			total_w += _sub_font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size).x
			if i < sub_text.length() - 1:
				total_w += tracking
		var cur_x := 245.0 * sx - total_w * 0.5
		var base_y := 80.5 * sy
		for i in range(sub_text.length()):
			var ch := sub_text.substr(i, 1)
			_wordmark_canvas.draw_string(_sub_font, Vector2(cur_x, base_y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size, Color.html("#F8FAFC"))
			cur_x += _sub_font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, sub_size).x + tracking

	# 2. 3D-Extruded Slanted "CORPORATE" Wordmark
	if _wordmark_font != null:
		var title := "CORPORATE"
		var fsize := int(round(61.0 * sx))
		var t_tracking := 2.6 * sx
		var title_w := 0.0
		for i in range(title.length()):
			var ch := title.substr(i, 1)
			title_w += _wordmark_font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
			if i < title.length() - 1:
				title_w += t_tracking

		var start_x := 245.0 * sx - title_w * 0.5
		var shear := -0.1228 # tan(-7 deg)
		var xform_base := Transform2D(Vector2(1.0, 0.0), Vector2(shear, 1.0), Vector2.ZERO)

		# Pass A: Deep Navy Contour Outline
		_wordmark_canvas.draw_set_transform_matrix(Transform2D(xform_base.x, xform_base.y, Vector2(5.0 * sx, 5.0 * sy)))
		_draw_tracked_string(_wordmark_canvas, _wordmark_font, Vector2(start_x, 56.0 * sy), title, fsize, t_tracking, Color.html("#08112E"), int(round(18.0 * sx)), Color.html("#08112E"))

		# Pass B: Mid Steel-Blue 3D Extrude
		_wordmark_canvas.draw_set_transform_matrix(Transform2D(xform_base.x, xform_base.y, Vector2(4.0 * sx, 2.5 * sy)))
		_draw_tracked_string(_wordmark_canvas, _wordmark_font, Vector2(start_x, 55.0 * sy), title, fsize, t_tracking, Color.html("#3B5286"), int(round(8.0 * sx)), Color.html("#0D1A45"))

		# Pass C: Crisp Ice-White Foreground
		_wordmark_canvas.draw_set_transform_matrix(Transform2D(xform_base.x, xform_base.y, Vector2(4.0 * sx, 0.0)))
		_draw_tracked_string(_wordmark_canvas, _wordmark_font, Vector2(start_x, 53.0 * sy), title, fsize, t_tracking, Color.html("#EEF5FF"), int(round(3.5 * sx)), Color.html("#0A1333"))

		_wordmark_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)

	# 3. Quantized diagonal glint sweep across wordmark
	if _glint_progress >= 0.0 and not reduced_motion:
		var gx := lerpf(-60.0, _wordmark_canvas.size.x + 60.0, _glint_progress)
		var slant := 24.0
		var gw := 48.0
		var pts := PackedVector2Array([
			Vector2(gx, 0),
			Vector2(gx + gw, 0),
			Vector2(gx + gw - slant, _wordmark_canvas.size.y * 0.68),
			Vector2(gx - slant, _wordmark_canvas.size.y * 0.68),
		])
		var glint_alpha := sin(_glint_progress * PI) * 0.30
		_wordmark_canvas.draw_colored_polygon(pts, Color(1.0, 1.0, 1.0, glint_alpha))


func _draw_tracked_string(
	canvas: CanvasItem,
	font: Font,
	pos: Vector2,
	text: String,
	font_size: int,
	tracking: float,
	fill_col: Color,
	outline_px: int,
	outline_col: Color
) -> void:
	var cx := pos.x
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		if outline_px > 0:
			canvas.draw_string_outline(font, Vector2(cx, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, outline_px, outline_col)
		canvas.draw_string(font, Vector2(cx, pos.y), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fill_col)
		cx += font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + tracking
