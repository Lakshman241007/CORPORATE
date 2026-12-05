extends MarginContainer
## Stepped-corner pixel-art frame with crisp integer-aligned notched corners,
## vertical 3-stop gradient rim/body, pixel drop shadow, and optional hover glow.

@export var step: int = 3:
	set(v):
		step = maxi(1, v)
		_sync_margins()
		queue_redraw()

@export var drop_shadow_offset: int = 4:
	set(v):
		drop_shadow_offset = maxi(0, v)
		queue_redraw()

@export var ink_color: Color = Color.html("#0B0A14"):
	set(v):
		ink_color = v
		queue_redraw()

@export var rim_top: Color = Color.html("#D8E0F2"):
	set(v):
		rim_top = v
		queue_redraw()

@export var rim_mid: Color = Color.html("#96A0BE"):
	set(v):
		rim_mid = v
		queue_redraw()

@export var rim_bot: Color = Color.html("#5E6784"):
	set(v):
		rim_bot = v
		queue_redraw()

@export var body_top: Color = Color.html("#1C1E33"):
	set(v):
		body_top = v
		queue_redraw()

@export var body_mid: Color = Color.html("#151728"):
	set(v):
		body_mid = v
		queue_redraw()

@export var body_bot: Color = Color.html("#0F111F"):
	set(v):
		body_bot = v
		queue_redraw()

@export var glow_color: Color = Color(0, 0, 0, 0):
	set(v):
		glow_color = v
		queue_redraw()


func _ready() -> void:
	_sync_margins()
	resized.connect(queue_redraw)


func _sync_margins() -> void:
	var pad := step * 2
	add_theme_constant_override("margin_left", pad)
	add_theme_constant_override("margin_right", pad)
	add_theme_constant_override("margin_top", pad)
	add_theme_constant_override("margin_bottom", pad)


func set_palette(
	p_rim_top: Color, p_rim_mid: Color, p_rim_bot: Color,
	p_body_top: Color, p_body_mid: Color, p_body_bot: Color,
	p_ink: Color = Color.html("#0B0A14"),
	p_glow: Color = Color(0, 0, 0, 0),
	p_shadow_offset: int = -1
) -> void:
	rim_top = p_rim_top
	rim_mid = p_rim_mid
	rim_bot = p_rim_bot
	body_top = p_body_top
	body_mid = p_body_mid
	body_bot = p_body_bot
	ink_color = p_ink
	glow_color = p_glow
	if p_shadow_offset >= 0:
		drop_shadow_offset = p_shadow_offset
	queue_redraw()


func _draw_v_gradient_rect(rect: Rect2, c_top: Color, c_mid: Color, c_bot: Color) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var mid_y := rect.position.y + rect.size.y * 0.5
	var top_rect := Rect2(rect.position, Vector2(rect.size.x, rect.size.y * 0.5))
	var bot_rect := Rect2(Vector2(rect.position.x, mid_y), Vector2(rect.size.x, rect.size.y * 0.5))
	draw_polygon(
		PackedVector2Array([top_rect.position, top_rect.position + Vector2(top_rect.size.x, 0), top_rect.position + top_rect.size, top_rect.position + Vector2(0, top_rect.size.y)]),
		PackedColorArray([c_top, c_top, c_mid, c_mid])
	)
	draw_polygon(
		PackedVector2Array([bot_rect.position, bot_rect.position + Vector2(bot_rect.size.x, 0), bot_rect.position + bot_rect.size, bot_rect.position + Vector2(0, bot_rect.size.y)]),
		PackedColorArray([c_mid, c_mid, c_bot, c_bot])
	)


func _draw() -> void:
	var w := roundf(size.x)
	var h := roundf(size.y)
	if w <= float(step * 4) or h <= float(step * 4):
		return

	var s := float(step)
	var s2 := float(step * 2)

	# 0. Optional Soft Outer Glow Halo
	if glow_color.a > 0.005:
		for ring in [6.0, 4.0, 2.0]:
			var gc := Color(glow_color.r, glow_color.g, glow_color.b, glow_color.a * (0.28 if ring == 6.0 else (0.45 if ring == 4.0 else 0.7)))
			draw_rect(Rect2(-ring, -ring, w + ring * 2.0, h + ring * 2.0), gc, true)

	# 1. Crisp Stepped Pixel Drop Shadow
	if drop_shadow_offset > 0:
		var off := Vector2(0, float(drop_shadow_offset))
		var sh := Color(5.0 / 255.0, 4.0 / 255.0, 12.0 / 255.0, 0.85)
		draw_rect(Rect2(Vector2(s2, 0) + off, Vector2(w - s2 * 2.0, h)), sh, true)
		draw_rect(Rect2(Vector2(s, s) + off, Vector2(w - s * 2.0, h - s * 2.0)), sh, true)
		draw_rect(Rect2(Vector2(0, s2) + off, Vector2(w, h - s2 * 2.0)), sh, true)

	# 2. Layer 1: Outer Dark Pixel Ink Outline
	draw_rect(Rect2(s2, 0, w - s2 * 2.0, h), ink_color, true)
	draw_rect(Rect2(s, s, w - s * 2.0, h - s * 2.0), ink_color, true)
	draw_rect(Rect2(0, s2, w, h - s2 * 2.0), ink_color, true)

	# 3. Layer 2: Stepped Metallic / Golden Pixel Rim (vertical gradient)
	_draw_v_gradient_rect(Rect2(s2, s, w - s2 * 2.0, h - s * 2.0), rim_top, rim_mid, rim_bot)
	_draw_v_gradient_rect(Rect2(s, s2, w - s * 2.0, h - s2 * 2.0), rim_top, rim_mid, rim_bot)

	# 4. Layer 3: Inner Pixel Body Fill
	var inner_rect := Rect2(s2, s2, w - s2 * 2.0, h - s2 * 2.0)
	_draw_v_gradient_rect(inner_rect, body_top, body_mid, body_bot)

	# 5. Four Tiny Inner Stepped Corner Pixels (completes notched inner rim)
	draw_rect(Rect2(s2, s2, s, s), rim_top, true)
	draw_rect(Rect2(w - s2 - s, s2, s, s), rim_top, true)
	draw_rect(Rect2(s2, h - s2 - s, s, s), rim_bot, true)
	draw_rect(Rect2(w - s2 - s, h - s2 - s, s, s), rim_bot, true)
