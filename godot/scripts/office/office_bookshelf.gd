class_name OfficeBookshelf
extends RefCounted
## Mahogany executive bookcase on the left wall: vertical books, awards,
## crystal obelisk, miniature globe, shelf spotlights, and swaying trailing ivy.

const CROWN_CLUSTERS: Array = [
	[32, 24, 8, false],
	[46, 18, 9, true],
	[62, 22, 8, false],
	[76, 17, 8, true],
	[92, 23, 7, false],
	[108, 25, 7, true],
	[120, 30, 5, false],
]

const VINE_LEFT: Array = [
	[24, 36, 5, true],
	[28, 46, 4, false],
	[23, 56, 5, true],
	[27, 68, 4, false],
	[24, 80, 4, true],
	[26, 92, 3, false],
	[122, 40, 4, true],
	[124, 50, 3, false],
]


static func _draw_vertical_books(img: Image, start_x: int, shelf_y: int, specs: Array) -> void:
	var x := start_x
	for bk in specs:
		var bw: int = bk["w"]
		var bh: int = bk["h"]
		var y := shelf_y - bh
		PixelPrimitives.px(img, x, y, bw, bh, Color.html("#140A14"))
		PixelPrimitives.px(img, x + 1, y + 1, bw - 2, bh - 1, Color.html(bk["body"]))
		PixelPrimitives.px(img, x + 1, y + 1, 1, bh - 1, Color.html(bk["hi"]))
		if bk.has("band"):
			var band_col := Color.html(bk["band"])
			PixelPrimitives.px(img, x + 1, y + 4, bw - 2, 1, band_col)
			PixelPrimitives.px(img, x + 1, y + 6, bw - 2, 1, band_col)
			PixelPrimitives.px(img, x + 1, shelf_y - 5, bw - 2, 1, band_col)
		x += bw


static func bake_bookshelf(img: Image) -> void:
	# 1. Left Wood-Paneled Executive Wall Backing (x: 0..176)
	PixelPrimitives.px(img, 0, 16, 176, 344, Color.html("#241522"))
	for wx in range(4, 174, 8):
		PixelPrimitives.px(img, wx, 16, 2, 265, Color.html("#1B0F1A"))
		PixelPrimitives.px(img, wx + 2, 16, 1, 265, Color.html("#341E2B"))
	PixelPrimitives.px(img, 172, 16, 5, 250, Color.html("#120C1C"))
	PixelPrimitives.px(img, 174, 16, 1, 250, Color.html("#4F3448"))

	# 2. Built-in Mahogany Bookcase Outer Cabinet
	var cab_x := 12
	var cab_w := 160
	var inner_x := 24
	var inner_w := 136

	PixelPrimitives.px(img, cab_x - 2, 26, cab_w + 4, 260, Color.html("#100810"))
	PixelPrimitives.px(img, inner_x, 38, inner_w, 240, Color.html("#1F111A"))

	# Crown cornice molding
	PixelPrimitives.px(img, cab_x - 2, 28, cab_w + 4, 4, Color.html("#6E3629"))
	PixelPrimitives.px(img, cab_x - 2, 28, cab_w + 4, 1, Color.html("#C4774B"))
	PixelPrimitives.px(img, cab_x, 32, cab_w, 5, Color.html("#4A211F"))
	PixelPrimitives.px(img, cab_x, 36, cab_w, 2, Color.html("#130911"))

	# Fluted vertical mahogany side pilasters
	PixelPrimitives.px(img, cab_x, 37, 12, 246, Color.html("#4D2322"))
	PixelPrimitives.px(img, cab_x + 2, 37, 3, 246, Color.html("#753B2C"))
	PixelPrimitives.px(img, cab_x + 9, 37, 3, 246, Color.html("#261116"))

	PixelPrimitives.px(img, cab_x + cab_w - 12, 37, 12, 246, Color.html("#4D2322"))
	PixelPrimitives.px(img, cab_x + cab_w - 10, 37, 3, 246, Color.html("#753B2C"))
	PixelPrimitives.px(img, cab_x + cab_w - 3, 37, 3, 246, Color.html("#261116"))

	# Vertical bay dividers on upper two display rows
	var divider_x1 := 70
	var divider_x2 := 124
	for row_top in [38, 92]:
		PixelPrimitives.px(img, divider_x1, row_top, 3, 48, Color.html("#3B1B1D"))
		PixelPrimitives.px(img, divider_x1, row_top, 1, 48, Color.html("#6B362A"))
		PixelPrimitives.px(img, divider_x2, row_top, 3, 48, Color.html("#3B1B1D"))
		PixelPrimitives.px(img, divider_x2, row_top, 1, 48, Color.html("#6B362A"))

	# Horizontal shelves
	for sy in [86, 134, 182, 230]:
		PixelPrimitives.px(img, inner_x, sy, inner_w, 1, Color.html("#C47B4E"))
		PixelPrimitives.px(img, inner_x, sy + 1, inner_w, 3, Color.html("#6B3428"))
		PixelPrimitives.px(img, inner_x, sy + 4, inner_w, 2, Color.html("#2B1217"))
		PixelPrimitives.px(img, inner_x, sy + 6, inner_w, 3, Color(10.0 / 255.0, 5.0 / 255.0, 14.0 / 255.0, 0.55))

	# SHELF 1 (y = 86)
	_draw_vertical_books(img, 27, 86, [
		{"w": 7, "h": 30, "body": "#2B4275", "hi": "#4A68A8", "band": "#F5C451"},
		{"w": 6, "h": 27, "body": "#8C2F35", "hi": "#BA4A4E", "band": "#F5C451"},
		{"w": 7, "h": 31, "body": "#233661", "hi": "#3E5B99", "band": "#E5B454"},
		{"w": 6, "h": 25, "body": "#9C5E2D", "hi": "#C78246", "band": "#FCE18A"},
		{"w": 7, "h": 29, "body": "#2D524A", "hi": "#4A7D70", "band": "#F5C451"},
		{"w": 6, "h": 26, "body": "#3B2C5E", "hi": "#5F4A8F", "band": "#E5B454"},
	])

	# Centered Golden Star Trophy (x = 98, y = 86)
	var tx := 98
	var ty := 86
	PixelPrimitives.px(img, tx - 10, ty - 4, 20, 4, Color.html("#130B14"))
	PixelPrimitives.px(img, tx - 9, ty - 3, 18, 2, Color.html("#5C2C1A"))
	PixelPrimitives.px(img, tx - 7, ty - 5, 14, 2, Color.html("#D97706"))
	PixelPrimitives.px(img, tx - 6, ty - 5, 12, 1, Color.html("#FEF08A"))
	PixelPrimitives.px(img, tx - 3, ty - 11, 6, 6, Color.html("#B45309"))
	PixelPrimitives.px(img, tx - 2, ty - 11, 3, 6, Color.html("#FACC15"))
	PixelPrimitives.px(img, tx - 5, ty - 12, 10, 2, Color.html("#F59E0B"))
	PixelPrimitives.px(img, tx - 8, ty - 26, 16, 14, Color.html("#140C14"))
	PixelPrimitives.px(img, tx - 7, ty - 25, 14, 12, Color.html("#F59E0B"))
	PixelPrimitives.px(img, tx - 6, ty - 25, 6, 11, Color.html("#FDE047"))
	PixelPrimitives.px(img, tx - 5, ty - 24, 2, 8, Color.html("#FFFCE0"))
	PixelPrimitives.px(img, tx + 3, ty - 25, 4, 12, Color.html("#B45309"))
	PixelPrimitives.px(img, tx - 12, ty - 24, 4, 8, Color.html("#D97706"))
	PixelPrimitives.px(img, tx - 11, ty - 23, 3, 6, Color.html("#23131C"))
	PixelPrimitives.px(img, tx - 12, ty - 24, 2, 2, Color.html("#FDE047"))
	PixelPrimitives.px(img, tx + 8, ty - 24, 4, 8, Color.html("#B45309"))
	PixelPrimitives.px(img, tx + 8, ty - 23, 3, 6, Color.html("#23131C"))
	PixelPrimitives.px(img, tx + 10, ty - 24, 2, 2, Color.html("#F59E0B"))
	PixelPrimitives.px(img, tx, ty - 22, 1, 5, Color.html("#78350F"))
	PixelPrimitives.px(img, tx - 2, ty - 20, 5, 1, Color.html("#78350F"))

	# Right Bay: Framed Golden Growth Bar-Chart Award
	var fx := 131
	var fy := 56
	PixelPrimitives.px(img, fx, fy, 26, 30, Color.html("#120A14"))
	PixelPrimitives.px(img, fx + 1, fy + 1, 24, 28, Color.html("#C98A3A"))
	PixelPrimitives.px(img, fx + 1, fy + 1, 24, 1, Color.html("#FEF08A"))
	PixelPrimitives.px(img, fx + 3, fy + 3, 20, 24, Color.html("#181A33"))
	PixelPrimitives.px(img, fx + 5, fy + 21, 3, 4, Color.html("#F59E0B"))
	PixelPrimitives.px(img, fx + 9, fy + 18, 3, 7, Color.html("#FBBF24"))
	PixelPrimitives.px(img, fx + 13, fy + 14, 3, 11, Color.html("#FACC15"))
	PixelPrimitives.px(img, fx + 17, fy + 10, 3, 15, Color.html("#FDE047"))
	PixelPrimitives.px(img, fx + 17, fy + 10, 3, 1, Color.WHITE)
	PixelPrimitives.line(img, fx + 6, fy + 17, fx + 18, fy + 7, Color.html("#FEF08A"), 1)
	PixelPrimitives.px(img, fx + 16, fy + 6, 4, 1, Color.WHITE)
	PixelPrimitives.px(img, fx + 19, fy + 6, 1, 4, Color.WHITE)

	# SHELF 2 (y = 134)
	_draw_vertical_books(img, 27, 134, [
		{"w": 6, "h": 27, "body": "#8C2F35", "hi": "#BA4A4E", "band": "#F5C451"},
		{"w": 7, "h": 30, "body": "#253966", "hi": "#4463A6", "band": "#F5C451"},
		{"w": 6, "h": 26, "body": "#2D524A", "hi": "#4A7D70", "band": "#FCE18A"},
		{"w": 7, "h": 29, "body": "#9C5E2D", "hi": "#C78246", "band": "#FCE18A"},
		{"w": 6, "h": 25, "body": "#2B4275", "hi": "#4A68A8", "band": "#F5C451"},
		{"w": 6, "h": 28, "body": "#493166", "hi": "#6F4E99", "band": "#E5B454"},
	])

	# Centered Crystal Faceted Executive Award (x = 98, y = 134)
	var cx := 98
	var cy := 134
	PixelPrimitives.px(img, cx - 8, cy - 4, 16, 4, Color.html("#130C18"))
	PixelPrimitives.px(img, cx - 7, cy - 3, 14, 2, Color.html("#64748B"))
	PixelPrimitives.px(img, cx - 6, cy - 3, 10, 1, Color.html("#E2E8F0"))
	for row in range(22):
		var half_w := maxi(1, int(round((float(row) / 7.0) * 6.0))) if row < 7 else 6 - int(floor(float(row - 7) * 0.14))
		var y := cy - 26 + row
		PixelPrimitives.px(img, cx - half_w - 1, y, half_w * 2 + 2, 1, Color.html("#1A162D"))
		PixelPrimitives.px(img, cx - half_w, y, half_w, 1, Color.html("#E2F1FF") if row < 10 else Color.html("#94B8E0"))
		PixelPrimitives.px(img, cx, y, half_w, 1, Color.html("#7D9EC7") if row < 10 else Color.html("#4E6B94"))
	PixelPrimitives.px(img, cx - 2, cy - 20, 2, 10, Color.WHITE)
	PixelPrimitives.px(img, cx - 1, cy - 23, 1, 3, Color.WHITE)

	# Right Bay: Miniature Blue-and-Gold Executive Globe (x = 144, y = 117)
	var gx := 144
	var gy := 117
	PixelPrimitives.px(img, gx - 6, 131, 12, 3, Color.html("#140C14"))
	PixelPrimitives.px(img, gx - 5, 131, 10, 2, Color.html("#D97706"))
	PixelPrimitives.px(img, gx - 3, 131, 6, 1, Color.html("#FEF08A"))
	PixelPrimitives.px(img, gx - 1, 127, 2, 4, Color.html("#F59E0B"))
	PixelPrimitives.circle(img, gx, gy, 10, Color.html("#140D1C"))
	PixelPrimitives.circle(img, gx, gy, 9, Color.html("#F59E0B"))
	PixelPrimitives.circle(img, gx, gy, 8, Color.html("#1D4ED8"))
	PixelPrimitives.circle(img, gx - 1, gy - 1, 6, Color.html("#2563EB"))
	PixelPrimitives.px(img, gx - 5, gy - 4, 4, 3, Color.html("#FBBF24"))
	PixelPrimitives.px(img, gx - 3, gy, 3, 4, Color.html("#D97706"))
	PixelPrimitives.px(img, gx + 1, gy - 3, 5, 4, Color.html("#F59E0B"))
	PixelPrimitives.px(img, gx + 2, gy + 2, 3, 3, Color.html("#D97706"))
	PixelPrimitives.px(img, gx - 5, gy - 5, 2, 2, Color.html("#DBEAFE"))

	# Compact Upright Potted Shelf Plant (x = 115..129, y = 134)
	PixelPrimitives.px(img, 117, 126, 9, 8, Color.html("#140C16"))
	PixelPrimitives.px(img, 118, 127, 7, 6, Color.html("#9A5B3C"))
	PixelPrimitives.px(img, 118, 127, 3, 6, Color.html("#C47B54"))
	PixelPrimitives.px(img, 119, 114, 5, 13, Color.html("#1B5E32"))
	PixelPrimitives.px(img, 115, 116, 5, 9, Color.html("#2D8A47"))
	PixelPrimitives.px(img, 123, 117, 5, 8, Color.html("#2D8A47"))
	PixelPrimitives.px(img, 120, 110, 3, 9, Color.html("#62B84F"))
	PixelPrimitives.px(img, 117, 114, 2, 5, Color.html("#8CE063"))
	PixelPrimitives.px(img, 124, 115, 2, 4, Color.html("#8CE063"))

	# SHELF 3 (y = 182)
	_draw_vertical_books(img, 126, 182, [
		{"w": 7, "h": 28, "body": "#253966", "hi": "#4463A6", "band": "#F5C451"},
		{"w": 6, "h": 25, "body": "#8C2F35", "hi": "#BA4A4E", "band": "#F5C451"},
		{"w": 7, "h": 30, "body": "#2D524A", "hi": "#4A7D70", "band": "#FCE18A"},
		{"w": 6, "h": 27, "body": "#9C5E2D", "hi": "#C78246", "band": "#FCE18A"},
		{"w": 6, "h": 24, "body": "#3B2C5E", "hi": "#5F4A8F", "band": "#E5B454"},
	])

	# Lower Bookcase Base Cabinet & Plinth (y: 236..286)
	PixelPrimitives.px(img, inner_x, 236, inner_w, 44, Color.html("#2A141B"))
	PixelPrimitives.px(img, cab_x - 2, 278, cab_w + 4, 8, Color.html("#421E1F"))
	PixelPrimitives.px(img, cab_x - 2, 278, cab_w + 4, 1, Color.html("#9E5A3E"))
	PixelPrimitives.px(img, cab_x - 2, 285, cab_w + 4, 2, Color.html("#0E0710"))


static func _draw_leaf_cluster(canvas: CanvasItem, lx: int, ly: int, r: int, bright: bool) -> void:
	OfficeSkyline._draw_circle(canvas, lx, ly, r + 1, Color.html("#10261A"))
	OfficeSkyline._draw_circle(canvas, lx, ly, r, Color.html("#3F8F3D") if bright else Color.html("#256332"))
	var hi_w := maxi(2, r)
	var hi_h := maxi(1, int(floor(float(r) * 0.6)))
	canvas.draw_rect(
		Rect2(lx - int(floor(float(r) * 0.4)), ly - int(floor(float(r) * 0.4)), hi_w, hi_h),
		Color.html("#8AD95B") if bright else Color.html("#5BB048"),
		true
	)


static func draw_bookshelf_dynamic(canvas: CanvasItem, t: float) -> void:
	# Subtle recessed shelf bay under-lighting
	var shimmer := sin(t * 2.0) * 0.012
	var cone_a := Color(1.0, 190.0 / 255.0, 96.0 / 255.0, 0.08 + shimmer)
	var cone_b := Color(1.0, 214.0 / 255.0, 128.0 / 255.0, 0.11 + shimmer)
	var led_a := Color.html("#F59E0B")
	var led_b := Color.html("#FEF08A")

	for cy in [38, 92, 140]:
		for cx in [47, 98, 143]:
			canvas.draw_rect(Rect2(cx - 18, cy + 2, 36, 44), cone_a, true)
			canvas.draw_rect(Rect2(cx - 11, cy + 2, 22, 30), cone_b, true)
			canvas.draw_rect(Rect2(cx - 6, cy, 12, 2), led_a, true)
			canvas.draw_rect(Rect2(cx - 4, cy, 8, 2), led_b, true)
			canvas.draw_rect(Rect2(cx - 2, cy, 4, 1), Color.WHITE, true)

	# Trophy rim sparkle
	if int(floor(t * 2.2)) % 6 == 0:
		canvas.draw_rect(Rect2(98 - 6, 86 - 27, 1, 3), Color.WHITE, true)
		canvas.draw_rect(Rect2(98 - 7, 86 - 26, 3, 1), Color.WHITE, true)

	# Crystal obelisk sparkle
	if int(floor(t * 1.8 + 2.0)) % 5 == 0:
		canvas.draw_rect(Rect2(98 + 2, 134 - 19, 1, 3), Color.WHITE, true)
		canvas.draw_rect(Rect2(98 + 1, 134 - 18, 3, 1), Color.WHITE, true)

	# Trailing ivy resting on top of bookcase cornice
	var sway := int(round(sin(t * 1.4) * 0.8))
	for item in CROWN_CLUSTERS:
		_draw_leaf_cluster(canvas, int(item[0]) + sway, int(item[1]), int(item[2]), bool(item[3]))
	for item in VINE_LEFT:
		_draw_leaf_cluster(canvas, int(item[0]) + sway, int(item[1]), int(item[2]), bool(item[3]))
