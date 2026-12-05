class_name OfficeFurniture
extends RefCounted
## Reflective tiled floor, right lounge, CEO executive chair, mahogany desk,
## under-counter LED strip, and all 9 grounded desktop props + animated flora/steam.

const BOUQUET_SPECS: Array = [
	{
		"startDx": -2,
		"endDx": -8,
		"baseTopY": 213,
		"phase": 0.0,
		"petalDark": "#9F1239",
		"petalMid": "#FB7185",
		"petalHi": "#FFE4E6",
		"coreCol": "#FDE047",
		"radius": 4,
	},
	{
		"startDx": 2,
		"endDx": 8,
		"baseTopY": 214,
		"phase": 1.8,
		"petalDark": "#4C1D95",
		"petalMid": "#A78BFA",
		"petalHi": "#EDE9FE",
		"coreCol": "#FEF08A",
		"radius": 4,
	},
	{
		"startDx": 0,
		"endDx": 0,
		"baseTopY": 207,
		"phase": 0.9,
		"petalDark": "#92400E",
		"petalMid": "#F59E0B",
		"petalHi": "#FEF08A",
		"coreCol": "#FFFFFF",
		"radius": 5,
	},
]


static func _bake_plant_pot(img: Image, px_x: int, base_y: int, scale: float) -> void:
	var pot_w := int(round(14.0 * scale))
	var pot_h := int(round(12.0 * scale))
	var pot_top_y := base_y - pot_h
	var half_pot := int(floor(float(pot_w) * 0.5))
	PixelPrimitives.px(img, px_x - half_pot - 1, pot_top_y - 1, pot_w + 2, pot_h + 2, Color.html("#130D1C"))
	PixelPrimitives.px(img, px_x - half_pot, pot_top_y, pot_w, pot_h, Color.html("#5C5475"))
	PixelPrimitives.px(img, px_x - half_pot, pot_top_y, int(ceil(float(pot_w) * 0.4)), pot_h, Color.html("#887FA6"))
	PixelPrimitives.px(img, px_x - half_pot - 1, pot_top_y - 1, pot_w + 2, 3, Color.html("#130D1C"))
	PixelPrimitives.px(img, px_x - half_pot, pot_top_y, pot_w, 2, Color.html("#3B231E"))


static func _draw_plant_foliage(canvas: CanvasItem, px_x: int, base_y: int, scale: float, t: float) -> void:
	var sway := sin(t * 1.4 + float(px_x)) * 0.8
	var pot_h := int(round(12.0 * scale))
	var pot_top_y := base_y - pot_h
	var trunk_h := int(round(18.0 * scale))

	var c_ink := Color.html("#120B14")
	var c_bark := Color.html("#6E4230")
	var c_bark_hi := Color.html("#9C6549")

	for dy in range(trunk_h + 1):
		var frac := float(dy) / float(maxi(1, trunk_h))
		var sx := int(round(float(px_x) + sway * frac))
		var sy := pot_top_y - dy
		canvas.draw_rect(Rect2(sx - 2, sy, 4, 1), c_ink, true)
		canvas.draw_rect(Rect2(sx - 1, sy, 2, 1), c_bark, true)
		canvas.draw_rect(Rect2(sx - 1, sy, 1, 1), c_bark_hi, true)

	var fronds: Array = [
		[-10, -8, 5], [10, -8, 5], [-8, -14, 6], [8, -13, 6],
		[0, -13, 6], [-5, -20, 7], [5, -19, 7], [0, -24, 7],
	]
	var c_leaf_ink := Color.html("#10291B")
	var c_leaf_top := Color.html("#4EA844")
	var c_leaf_mid := Color.html("#2A7039")
	var c_leaf_hi := Color.html("#9BE864")

	for f in fronds:
		var dx: int = f[0]
		var dy: int = f[1]
		var r: int = f[2]
		var height_frac := minf(1.0, absf(float(dy)) / 24.0)
		var fx := int(round(float(px_x) + float(dx) * scale + sway * height_frac))
		var fy := pot_top_y + int(round(float(dy) * scale))
		var fr := maxi(2, int(round(float(r) * scale)))
		OfficeSkyline._draw_circle(canvas, fx, fy, fr + 1, c_leaf_ink)
		OfficeSkyline._draw_circle(canvas, fx, fy, fr, c_leaf_top if dy < -18 else c_leaf_mid)
		canvas.draw_rect(Rect2(fx - 1, fy - int(floor(float(fr) * 0.5)), maxi(2, fr), 2), c_leaf_hi, true)

	var stem_h := maxi(5, int(round(7.0 * scale)))
	for dy in range(stem_h):
		var sx := int(round(float(px_x) + sway * (float(dy) / 18.0)))
		var sy := pot_top_y - dy
		canvas.draw_rect(Rect2(sx - 2, sy, 4, 1), c_ink, true)
		canvas.draw_rect(Rect2(sx - 1, sy, 2, 1), c_bark, true)
		canvas.draw_rect(Rect2(sx - 1, sy, 1, 1), c_bark_hi, true)


static func bake_floor_and_lounge(img: Image) -> void:
	var floor_top := 248
	var c0 := Color.html("#44365C")
	var c1 := Color.html("#594870")
	var c2 := Color.html("#362D4D")
	var floor_h := PixelPrimitives.BASE_H - floor_top
	for y in range(floor_top, PixelPrimitives.BASE_H):
		var f := float(y - floor_top) / float(floor_h - 1)
		var col := c0.lerp(c1, f * 2.0) if f < 0.5 else c1.lerp(c2, (f - 0.5) * 2.0)
		PixelPrimitives.hline(img, 0, y, PixelPrimitives.BASE_W, col)

	for ry in [254, 263, 274, 287, 303, 322, 344]:
		PixelPrimitives.px(img, 0, ry, PixelPrimitives.BASE_W, 1, Color.html("#26203B"))
		PixelPrimitives.px(img, 0, ry + 1, PixelPrimitives.BASE_W, 1, Color(195.0 / 255.0, 175.0 / 255.0, 220.0 / 255.0, 0.12))

	var vp_x := 336
	var vp_y := 170
	var seam_col := Color(34.0 / 255.0, 28.0 / 255.0, 54.0 / 255.0, 0.65)
	for col in range(-9, 10):
		var x_bot := vp_x + col * 58
		var x_top := vp_x + int(round(float(x_bot - vp_x) * (float(floor_top - vp_y) / float(PixelPrimitives.BASE_H - vp_y))))
		PixelPrimitives.line(img, x_top, floor_top, x_bot, PixelPrimitives.BASE_H, seam_col, 1)

	# Warm sunset & lamp sheen rectangles
	PixelPrimitives.px(img, 18, 286, 94, 42, Color(248.0 / 255.0, 176.0 / 255.0, 128.0 / 255.0, 0.22))
	PixelPrimitives.px(img, 36, 294, 58, 22, Color(1.0, 214.0 / 255.0, 152.0 / 255.0, 0.24))
	PixelPrimitives.px(img, 546, 258, 86, 48, Color(248.0 / 255.0, 178.0 / 255.0, 118.0 / 255.0, 0.24))
	PixelPrimitives.px(img, 566, 290, 68, 42, Color(218.0 / 255.0, 158.0 / 255.0, 180.0 / 255.0, 0.18))

	# Round Braided Accent Rug
	for dy in range(-11, 12):
		var half_w := int(round(sqrt(maxf(0.0, 1.0 - float(dy * dy) / 121.0)) * 54.0))
		var y := 264 + dy
		var col := Color.html("#2A223D") if dy > 8 else (Color.html("#6E6385") if dy % 2 == 0 else Color.html("#584E6E"))
		PixelPrimitives.px(img, 634 - half_w, y, half_w * 2, 1, col)
		if dy == -9 or dy == -7:
			PixelPrimitives.px(img, 634 - half_w + 4, y, half_w * 2 - 8, 1, Color.html("#9E8EB0"))

	# Plant pots (foliage drawn dynamically in MidDynamic, occluded by sofa in ForeStatic)
	_bake_plant_pot(img, 534, 218, 0.82)
	_bake_plant_pot(img, 632, 218, 0.9)

	# Far-left floor baseboard & small potted plant pot
	PixelPrimitives.px(img, 0, 250, 16, 38, Color.html("#4F354C"))
	PixelPrimitives.px(img, 0, 250, 16, 2, Color.html("#8F6270"))
	_bake_plant_pot(img, 2, 286, 0.95)


static func bake_sofa_and_lantern(img: Image) -> void:
	# Modern Charcoal Executive Lounge Sofa (x: 540..640, grounded at y = 248)
	PixelPrimitives.px(img, 542, 246, 98, 4, Color(12.0 / 255.0, 8.0 / 255.0, 22.0 / 255.0, 0.65))
	PixelPrimitives.px(img, 548, 241, 4, 7, Color.html("#1B1426"))
	PixelPrimitives.px(img, 549, 241, 1, 7, Color.html("#6B4845"))
	PixelPrimitives.px(img, 616, 241, 4, 7, Color.html("#1B1426"))
	PixelPrimitives.px(img, 540, 196, 100, 46, Color.html("#110D1C"))
	PixelPrimitives.px(img, 566, 194, 74, 28, Color.html("#110D1C"))
	PixelPrimitives.px(img, 568, 196, 34, 24, Color.html("#3F3A5C"))
	PixelPrimitives.px(img, 570, 196, 30, 3, Color.html("#6F6894"))
	PixelPrimitives.px(img, 568, 198, 2, 22, Color.html("#9E85A8"))
	PixelPrimitives.px(img, 604, 196, 36, 24, Color.html("#3A3554"))
	PixelPrimitives.px(img, 606, 196, 34, 3, Color.html("#6A638D"))
	PixelPrimitives.px(img, 584, 207, 2, 2, Color.html("#221E36"))
	PixelPrimitives.px(img, 620, 207, 2, 2, Color.html("#221E36"))
	PixelPrimitives.px(img, 542, 206, 22, 34, Color.html("#363252"))
	PixelPrimitives.px(img, 542, 206, 22, 3, Color.html("#726A99"))
	PixelPrimitives.px(img, 542, 208, 2, 32, Color.html("#B08596"))
	PixelPrimitives.px(img, 564, 219, 76, 13, Color.html("#4A446B"))
	PixelPrimitives.px(img, 566, 219, 34, 3, Color.html("#7F77A8"))
	PixelPrimitives.px(img, 602, 219, 38, 3, Color.html("#7971A1"))
	PixelPrimitives.px(img, 600, 220, 2, 11, Color.html("#26223B"))
	PixelPrimitives.px(img, 544, 232, 96, 9, Color.html("#2A2642"))
	PixelPrimitives.px(img, 544, 232, 96, 1, Color.html("#544E78"))

	# Throw Pillow
	PixelPrimitives.px(img, 596, 201, 22, 18, Color.html("#161124"))
	PixelPrimitives.px(img, 598, 202, 18, 16, Color.html("#C9A89B"))
	PixelPrimitives.px(img, 598, 202, 12, 12, Color.html("#EAD4C3"))
	PixelPrimitives.px(img, 599, 203, 6, 6, Color.html("#FFF2E3"))
	PixelPrimitives.px(img, 610, 208, 6, 10, Color.html("#8F716F"))

	# Standing Floor Lantern Frame (x: 621..637, y: 216..250)
	PixelPrimitives.px(img, 621, 216, 16, 34, Color.html("#140C14"))
	PixelPrimitives.px(img, 623, 220, 12, 26, Color.html("#F59E0B"))
	PixelPrimitives.px(img, 625, 221, 8, 24, Color.html("#FDE047"))
	PixelPrimitives.px(img, 627, 224, 4, 18, Color.html("#FFFCE6"))
	PixelPrimitives.px(img, 621, 216, 16, 4, Color.html("#2A1D29"))
	PixelPrimitives.px(img, 621, 246, 16, 4, Color.html("#2A1D29"))
	PixelPrimitives.px(img, 626, 220, 1, 26, Color.html("#2A1D29"))
	PixelPrimitives.px(img, 631, 220, 1, 26, Color.html("#2A1D29"))


static func bake_ceo_chair(img: Image) -> void:
	var cx := 332
	PixelPrimitives.px(img, cx - 46, 178, 92, 66, Color.html("#0E0A16"))
	PixelPrimitives.px(img, cx - 40, 173, 80, 10, Color.html("#0E0A16"))
	PixelPrimitives.px(img, cx - 32, 171, 64, 5, Color.html("#0E0A16"))

	# Sculpted Upper Headrest Cushion
	PixelPrimitives.px(img, cx - 38, 174, 76, 22, Color.html("#342636"))
	PixelPrimitives.px(img, cx - 32, 173, 64, 4, Color.html("#5A4357"))
	PixelPrimitives.px(img, cx - 30, 173, 60, 2, Color.html("#D99679"))
	PixelPrimitives.px(img, cx - 38, 176, 3, 18, Color.html("#9E685C"))
	PixelPrimitives.px(img, cx + 35, 176, 3, 18, Color.html("#8E5F5E"))
	PixelPrimitives.px(img, cx - 24, 178, 48, 4, Color.html("#473649"))
	PixelPrimitives.px(img, cx - 42, 196, 84, 3, Color.html("#130D1A"))

	# Center Diamond-Tufted Executive Leather Backrest
	PixelPrimitives.px(img, cx - 31, 199, 62, 43, Color.html("#382A3A"))
	PixelPrimitives.px(img, cx - 31, 199, 62, 3, Color.html("#523E52"))

	var tuft_col := Color.html("#1B1320")
	var tuft_hi := Color.html("#5C465C")
	for offset in range(-36, 37, 18):
		PixelPrimitives.line(img, cx + offset - 14, 201, cx + offset + 22, 239, tuft_col, 1)
		PixelPrimitives.line(img, cx + offset - 13, 201, cx + offset + 23, 239, tuft_hi, 1)
		PixelPrimitives.line(img, cx + offset + 14, 201, cx + offset - 22, 239, tuft_col, 1)

	# Side bolsters clipping diagonals cleanly
	PixelPrimitives.px(img, cx - 45, 199, 13, 43, Color.html("#2B1F2E"))
	PixelPrimitives.px(img, cx - 45, 199, 2, 41, Color.html("#9E6A5E"))
	PixelPrimitives.px(img, cx - 41, 201, 4, 38, Color.html("#443347"))
	PixelPrimitives.px(img, cx + 32, 199, 13, 43, Color.html("#271C2A"))
	PixelPrimitives.px(img, cx + 43, 199, 2, 41, Color.html("#8A5C58"))
	PixelPrimitives.px(img, cx + 34, 201, 4, 38, Color.html("#3E2E42"))

	# Tufted leather button dimples
	var buttons: Array = [
		[cx - 18, 210], [cx, 210], [cx + 18, 210],
		[cx - 9, 222], [cx + 9, 222],
		[cx - 18, 233], [cx, 233], [cx + 18, 233],
	]
	for b in buttons:
		PixelPrimitives.px(img, b[0] - 1, b[1] - 1, 3, 3, Color.html("#140D18"))
		PixelPrimitives.px(img, b[0], b[1] - 2, 2, 1, Color.html("#755B73"))

	# Curved Leather Armrests
	PixelPrimitives.px(img, cx - 52, 234, 12, 10, Color.html("#100B16"))
	PixelPrimitives.px(img, cx - 50, 235, 9, 6, Color.html("#3B2C3E"))
	PixelPrimitives.px(img, cx - 49, 235, 7, 2, Color.html("#73586E"))
	PixelPrimitives.px(img, cx + 40, 234, 12, 10, Color.html("#100B16"))
	PixelPrimitives.px(img, cx + 41, 235, 9, 6, Color.html("#3B2C3E"))
	PixelPrimitives.px(img, cx + 42, 235, 7, 2, Color.html("#73586E"))


static func _bake_pedestal(img: Image, px_x: int, w: int) -> void:
	PixelPrimitives.px(img, px_x, 268, w, 82, Color.html("#3C1B1E"))
	PixelPrimitives.px(img, px_x + 2, 268, 2, 82, Color.html("#7D3E31"))
	PixelPrimitives.px(img, px_x + w - 4, 268, 2, 82, Color.html("#241014"))
	PixelPrimitives.px(img, px_x + 6, 276, w - 12, 62, Color.html("#240F14"))
	PixelPrimitives.px(img, px_x + 8, 278, w - 16, 58, Color.html("#4E2324"))
	PixelPrimitives.px(img, px_x + 8, 278, w - 16, 2, Color.html("#8F4C38"))
	PixelPrimitives.px(img, px_x - 3, 342, w + 6, 9, Color.html("#120911"))
	PixelPrimitives.px(img, px_x - 2, 343, w + 4, 3, Color.html("#6E342A"))
	PixelPrimitives.px(img, px_x - 2, 343, w + 4, 1, Color.html("#C47B52"))
	PixelPrimitives.px(img, px_x - 2, 346, w + 4, 4, Color.html("#36181B"))


static func bake_desk_and_static_props(img: Image) -> void:
	var desk_l := 112
	var desk_r := 566
	var desk_w := desk_r - desk_l

	# Contact shadow
	PixelPrimitives.px(img, desk_l - 4, 349, desk_w + 8, 6, Color(9.0 / 255.0, 6.0 / 255.0, 18.0 / 255.0, 0.72))
	PixelPrimitives.px(img, desk_l, 256, desk_w, 95, Color.html("#120911"))

	# Perspective Mahogany Desktop Trapezoid
	for row in range(20):
		var frac := float(row) / 19.0
		var x_l := int(round(136.0 - frac * 24.0))
		var x_r := int(round(542.0 + frac * 24.0))
		var y := 238 + row
		PixelPrimitives.px(img, x_l - 1, y, x_r - x_l + 2, 1, Color.html("#130A12"))
		if row == 0:
			PixelPrimitives.px(img, x_l, y, x_r - x_l, 1, Color.html("#C47B56"))
		elif row < 19:
			var col := Color.html("#7D3B32") if row < 6 else (Color.html("#692F2A") if row < 13 else Color.html("#572523"))
			PixelPrimitives.px(img, x_l, y, x_r - x_l, 1, col)

	# Glossy Desktop Reflections
	PixelPrimitives.px(img, 142, 240, 84, 16, Color(240.0 / 255.0, 154.0 / 255.0, 72.0 / 255.0, 0.34))
	PixelPrimitives.px(img, 154, 243, 56, 11, Color(254.0 / 255.0, 214.0 / 255.0, 118.0 / 255.0, 0.36))
	PixelPrimitives.px(img, 168, 246, 28, 5, Color(1.0, 242.0 / 255.0, 192.0 / 255.0, 0.32))
	PixelPrimitives.px(img, 292, 241, 212, 14, Color(186.0 / 255.0, 134.0 / 255.0, 168.0 / 255.0, 0.25))
	PixelPrimitives.px(img, 320, 244, 156, 8, Color(244.0 / 255.0, 192.0 / 255.0, 182.0 / 255.0, 0.22))
	PixelPrimitives.px(img, 492, 242, 54, 13, Color(196.0 / 255.0, 152.0 / 255.0, 206.0 / 255.0, 0.22))

	# Desk Front Molding Lip & Overhang
	PixelPrimitives.px(img, desk_l - 2, 258, desk_w + 4, 2, Color.html("#E59C68"))
	PixelPrimitives.px(img, desk_l - 2, 260, desk_w + 4, 5, Color.html("#6B3028"))
	PixelPrimitives.px(img, desk_l - 2, 265, desk_w + 4, 3, Color.html("#2D1318"))
	PixelPrimitives.px(img, desk_l, 268, desk_w, 4, Color.html("#130911"))

	_bake_pedestal(img, desk_l, 34)
	_bake_pedestal(img, desk_r - 34, 34)

	# Center Architectural Fascia Panel
	var center_x := desk_l + 34
	var center_w := desk_w - 68
	PixelPrimitives.px(img, center_x, 268, center_w, 82, Color.html("#36181C"))
	PixelPrimitives.px(img, center_x + 4, 272, center_w - 8, 70, Color.html("#200D13"))
	PixelPrimitives.px(img, center_x + 6, 274, center_w - 12, 66, Color.html("#421E21"))
	PixelPrimitives.px(img, center_x, 340, center_w, 10, Color.html("#2B1317"))
	PixelPrimitives.px(img, center_x, 340, center_w, 2, Color.html("#8F4C36"))
	PixelPrimitives.px(img, center_x, 348, center_w, 3, Color.html("#100810"))
	PixelPrimitives.px(img, center_x + 9, 279, center_w - 18, 56, Color.html("#2D1418"))
	PixelPrimitives.px(img, center_x + 10, 280, center_w - 20, 54, Color.html("#3B1A1E"))
	PixelPrimitives.px(img, center_x + 9, 334, center_w - 18, 1, Color.html("#6E372B"))

	# PROP 1: Articulated Brass & Black Executive Desk Lamp
	PixelPrimitives.px(img, 138, 249, 28, 2, Color.html("#1A0B12"))
	PixelPrimitives.px(img, 140, 244, 24, 6, Color.html("#130B14"))
	PixelPrimitives.px(img, 142, 245, 20, 4, Color.html("#A6632C"))
	PixelPrimitives.px(img, 145, 245, 14, 2, Color.html("#F5C451"))
	PixelPrimitives.px(img, 148, 245, 7, 1, Color.html("#FEF9C3"))
	PixelPrimitives.px(img, 150, 198, 5, 46, Color.html("#130B14"))
	PixelPrimitives.px(img, 151, 198, 3, 46, Color.html("#B87333"))
	PixelPrimitives.px(img, 152, 198, 1, 46, Color.html("#FDE047"))
	PixelPrimitives.circle(img, 152, 196, 4, Color.html("#130B14"))
	PixelPrimitives.circle(img, 152, 196, 3, Color.html("#D97706"))
	PixelPrimitives.px(img, 151, 195, 2, 2, Color.html("#FEF08A"))
	PixelPrimitives.line(img, 154, 194, 194, 168, Color.html("#130B14"), 5)
	PixelPrimitives.line(img, 155, 194, 194, 169, Color.html("#C9843B"), 3)
	PixelPrimitives.line(img, 155, 193, 193, 168, Color.html("#FEF08A"), 1)

	var shade_rows: Array = [
		[194, 14, 163], [190, 21, 164], [187, 27, 165], [184, 32, 166],
		[182, 36, 167], [181, 38, 168], [180, 40, 169], [180, 41, 170],
		[181, 41, 171], [182, 41, 172], [183, 40, 173], [185, 38, 174],
	]
	for i in range(shade_rows.size()):
		var sx: int = shade_rows[i][0]
		var sw: int = shade_rows[i][1]
		var sy: int = shade_rows[i][2]
		PixelPrimitives.px(img, sx - 1, sy, sw + 2, 1, Color.html("#0E0B18"))
		if i > 0:
			var sc := Color.html("#4C466B") if i < 3 else (Color.html("#2A2540") if i < 8 else Color.html("#1B182E"))
			PixelPrimitives.px(img, sx, sy, sw, 1, sc)
			if i >= 2 and i <= 6:
				PixelPrimitives.px(img, sx + sw - 10, sy, 5, 1, Color.html("#8A84B0") if i <= 4 else Color.html("#5D5782"))
			PixelPrimitives.px(img, sx, sy, 2, 1, Color.html("#C47D5C"))

	var bulb_rows: Array = [
		[186, 36, 175], [185, 38, 176], [187, 35, 177],
		[190, 30, 178], [194, 22, 179], [199, 12, 180],
	]
	for i in range(bulb_rows.size()):
		var bx: int = bulb_rows[i][0]
		var bw: int = bulb_rows[i][1]
		var by: int = bulb_rows[i][2]
		PixelPrimitives.px(img, bx - 1, by, bw + 2, 1, Color.html("#130C18"))
		var bc := Color.html("#F59E0B") if i < 2 else (Color.html("#FDE047") if i < 4 else Color.html("#FFFBE6"))
		PixelPrimitives.px(img, bx, by, bw, 1, bc)
		if i >= 1 and i <= 4:
			PixelPrimitives.px(img, bx + 5, by, maxi(4, bw - 10), 1, Color.WHITE)

	# PROP 2: Three Stacked Gold-Trimmed Executive Books
	PixelPrimitives.px(img, 164, 250, 49, 2, Color.html("#1A0B14"))
	PixelPrimitives.px(img, 166, 240, 46, 10, Color.html("#120B16"))
	PixelPrimitives.px(img, 168, 241, 42, 8, Color.html("#23243B"))
	PixelPrimitives.px(img, 168, 241, 42, 2, Color.html("#3E4166"))
	PixelPrimitives.px(img, 172, 244, 34, 2, Color.html("#F5C451"))
	PixelPrimitives.px(img, 174, 244, 4, 2, Color.html("#23243B"))
	PixelPrimitives.px(img, 184, 244, 2, 2, Color.html("#23243B"))
	PixelPrimitives.px(img, 195, 244, 2, 2, Color.html("#23243B"))

	PixelPrimitives.px(img, 165, 231, 46, 10, Color.html("#120B16"))
	PixelPrimitives.px(img, 167, 232, 42, 8, Color.html("#2F2536"))
	PixelPrimitives.px(img, 167, 232, 42, 2, Color.html("#574663"))
	PixelPrimitives.px(img, 170, 235, 36, 2, Color.html("#FDE047"))
	PixelPrimitives.px(img, 176, 235, 2, 2, Color.html("#2F2536"))
	PixelPrimitives.px(img, 186, 235, 2, 2, Color.html("#2F2536"))
	PixelPrimitives.px(img, 197, 235, 2, 2, Color.html("#2F2536"))

	PixelPrimitives.px(img, 167, 221, 44, 10, Color.html("#120B16"))
	PixelPrimitives.px(img, 169, 222, 40, 8, Color.html("#263866"))
	PixelPrimitives.px(img, 169, 222, 40, 2, Color.html("#5473BA"))
	PixelPrimitives.px(img, 170, 222, 34, 1, Color.html("#F6C992"))
	PixelPrimitives.px(img, 174, 225, 30, 2, Color.html("#FEF08A"))
	PixelPrimitives.px(img, 180, 225, 2, 2, Color.html("#263866"))
	PixelPrimitives.px(img, 191, 225, 2, 2, Color.html("#263866"))

	# PROP 3: 3/4 Perspective Metallic Executive Laptop
	PixelPrimitives.px(img, 216, 249, 80, 2, Color.html("#1A0B14"))
	var lid_h := 44
	for row in range(lid_h):
		var frac := float(row) / float(lid_h - 1)
		var x_l := int(round(209.0 + frac * 11.0))
		var x_r := int(round(268.0 + frac * 11.0))
		var y := 200 + row
		var w := x_r - x_l
		PixelPrimitives.px(img, x_l - 1, y, w + 3, 1, Color.html("#100D1B"))
		if row == 0:
			PixelPrimitives.px(img, x_l, y - 1, w + 1, 1, Color.html("#100D1B"))
		elif row == 1:
			PixelPrimitives.px(img, x_l, y, w, 1, Color.html("#F8D4A2"))
			PixelPrimitives.px(img, x_l + 22, y, w - 22, 1, Color.html("#C5C1E0"))
		elif row < lid_h - 1:
			var base_c := Color.html("#585373") if row < 15 else (Color.html("#494563") if row < 30 else Color.html("#3C3854"))
			PixelPrimitives.px(img, x_l, y, w, 1, base_c)
			var sheen_x := x_l + int(round(10.0 + frac * 8.0))
			PixelPrimitives.px(img, sheen_x, y, 14, 1, Color.html("#676185") if row < 20 else Color.html("#565173"))
			PixelPrimitives.px(img, x_l, y, 2, 1, Color.html("#F0B684") if row < 26 else Color.html("#B57B6E"))
			PixelPrimitives.px(img, x_r - 1, y, 2, 1, Color.html("#9F9AC0") if row < 24 else Color.html("#7C779E"))

	# 3-Tower Corporate Logo on Laptop Lid
	var lx := 237
	var ly := 215
	PixelPrimitives.px(img, lx, ly + 5, 5, 1, Color.html("#E8EEF8"))
	PixelPrimitives.px(img, lx, ly + 5, 1, 8, Color.html("#E8EEF8"))
	PixelPrimitives.px(img, lx + 1, ly + 6, 4, 6, Color.html("#433E5C"))
	PixelPrimitives.px(img, lx + 2, ly + 7, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx + 2, ly + 9, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx + 7, ly, 2, 2, Color.WHITE)
	PixelPrimitives.px(img, lx + 5, ly + 2, 6, 1, Color.WHITE)
	PixelPrimitives.px(img, lx + 5, ly + 2, 1, 11, Color.WHITE)
	PixelPrimitives.px(img, lx + 10, ly + 2, 1, 11, Color.html("#E8EEF8"))
	PixelPrimitives.px(img, lx + 6, ly + 3, 4, 9, Color.html("#3E3957"))
	PixelPrimitives.px(img, lx + 7, ly + 4, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, lx + 9, ly + 4, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, lx + 7, ly + 6, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, lx + 9, ly + 6, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, lx + 7, ly + 8, 1, 1, Color.html("#E2E8F0"))
	PixelPrimitives.px(img, lx + 9, ly + 8, 1, 1, Color.html("#E2E8F0"))
	PixelPrimitives.px(img, lx + 7, ly + 10, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx + 9, ly + 10, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx + 11, ly + 6, 5, 1, Color.html("#E8EEF8"))
	PixelPrimitives.px(img, lx + 15, ly + 6, 1, 7, Color.html("#E8EEF8"))
	PixelPrimitives.px(img, lx + 11, ly + 7, 4, 5, Color.html("#433E5C"))
	PixelPrimitives.px(img, lx + 12, ly + 8, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx + 12, ly + 10, 1, 1, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, lx - 1, ly + 13, 18, 1, Color.html("#F1F5FF"))

	# Laptop Lower Chassis + Keyboard Deck
	PixelPrimitives.px(img, 218, 243, 62, 6, Color.html("#100D1B"))
	PixelPrimitives.px(img, 220, 244, 58, 2, Color.html("#8F8AB0"))
	PixelPrimitives.px(img, 220, 244, 18, 1, Color.html("#E8B288"))
	PixelPrimitives.px(img, 220, 246, 58, 2, Color.html("#474363"))
	PixelPrimitives.px(img, 230, 246, 4, 1, Color.html("#161326"))
	PixelPrimitives.px(img, 238, 246, 4, 1, Color.html("#161326"))
	for s in range(20):
		var kx := 278 + s
		var top_y := int(round(244.0 - float(s) * 0.18))
		var bot_y := int(round(249.0 - float(s) * 0.14))
		PixelPrimitives.px(img, kx, top_y - 1, 1, 1, Color.html("#100D1B"))
		PixelPrimitives.px(img, kx, bot_y, 1, 2, Color.html("#100D1B"))
		PixelPrimitives.px(img, kx, top_y, 1, 2, Color.html("#E2E2F4") if s < 16 else Color.html("#BEBBD9"))
		if s < 4:
			PixelPrimitives.px(img, kx, top_y, 1, 2, Color.html("#CBE4FF"))
		PixelPrimitives.px(img, kx, top_y + 2, 1, maxi(1, bot_y - (top_y + 2)), Color.html("#545073"))
	PixelPrimitives.px(img, 298, 241, 1, 7, Color.html("#100D1B"))
	PixelPrimitives.px(img, 280, 244, 6, 1, Color.html("#2B2742"))
	PixelPrimitives.px(img, 287, 243, 6, 1, Color.html("#2B2742"))
	PixelPrimitives.px(img, 277, 243, 2, 4, Color.html("#161326"))

	# PROP 4: White Ceramic Coffee Mug on Matching Saucer
	PixelPrimitives.px(img, 296, 249, 26, 2, Color.html("#1A0B14"))
	PixelPrimitives.px(img, 297, 246, 24, 4, Color.html("#131020"))
	PixelPrimitives.px(img, 299, 247, 20, 2, Color.html("#E2E8F0"))
	PixelPrimitives.px(img, 301, 247, 14, 1, Color.WHITE)
	PixelPrimitives.px(img, 316, 235, 5, 9, Color.html("#131020"))
	PixelPrimitives.px(img, 317, 236, 3, 7, Color.html("#CBD5E1"))
	PixelPrimitives.px(img, 317, 238, 2, 3, Color.html("#131020"))
	PixelPrimitives.px(img, 300, 232, 17, 15, Color.html("#131020"))
	PixelPrimitives.px(img, 301, 233, 15, 13, Color.html("#E2E8F0"))
	PixelPrimitives.px(img, 301, 233, 5, 13, Color.WHITE)
	PixelPrimitives.px(img, 312, 233, 4, 13, Color.html("#94A3B8"))
	PixelPrimitives.px(img, 301, 233, 15, 1, Color.html("#F8FAFC"))
	PixelPrimitives.px(img, 306, 237, 5, 6, Color.html("#1E1B36"))
	PixelPrimitives.px(img, 304, 239, 2, 4, Color.html("#1E1B36"))
	PixelPrimitives.px(img, 311, 240, 2, 3, Color.html("#1E1B36"))
	PixelPrimitives.px(img, 307, 238, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, 309, 238, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, 307, 240, 1, 1, Color.WHITE)
	PixelPrimitives.px(img, 309, 240, 1, 1, Color.WHITE)

	# PROP 5: Executive Golden "CEO" Nameplate Base
	PixelPrimitives.px(img, 320, 252, 66, 3, Color.html("#1A0B14"))
	PixelPrimitives.px(img, 322, 249, 62, 4, Color.html("#140B10"))
	PixelPrimitives.px(img, 324, 249, 58, 2, Color.html("#D97706"))
	PixelPrimitives.px(img, 326, 249, 54, 1, Color.html("#FEF08A"))
	PixelPrimitives.px(img, 325, 235, 56, 15, Color.html("#140B10"))
	PixelPrimitives.px(img, 327, 236, 52, 13, Color.html("#F59E0B"))
	PixelPrimitives.px(img, 327, 236, 52, 2, Color.html("#FEF08A"))
	PixelPrimitives.px(img, 327, 247, 52, 2, Color.html("#B45309"))
	PixelPrimitives.px(img, 329, 238, 48, 9, Color.html("#3B1C12"))
	PixelPrimitives.px(img, 330, 239, 46, 2, Color.html("#572B1A"))

	# PROP 6: Cylindrical Pen Holder + 2 Angled Pens
	PixelPrimitives.px(img, 387, 249, 18, 2, Color.html("#1A0B14"))
	PixelPrimitives.line(img, 392, 233, 396, 220, Color.html("#120C18"), 4)
	PixelPrimitives.line(img, 393, 233, 396, 221, Color.html("#F59E0B"), 2)
	PixelPrimitives.px(img, 395, 219, 2, 2, Color.html("#FEF9C3"))
	PixelPrimitives.line(img, 398, 233, 403, 222, Color.html("#120C18"), 4)
	PixelPrimitives.line(img, 399, 233, 403, 223, Color.html("#3B82F6"), 2)
	PixelPrimitives.px(img, 402, 221, 2, 2, Color.html("#E2E8F0"))
	PixelPrimitives.px(img, 388, 232, 16, 18, Color.html("#130C16"))
	PixelPrimitives.px(img, 389, 233, 14, 16, Color.html("#272038"))
	PixelPrimitives.px(img, 390, 233, 4, 16, Color.html("#4A4063"))
	PixelPrimitives.px(img, 389, 233, 14, 2, Color.html("#F59E0B"))
	PixelPrimitives.px(img, 389, 247, 14, 2, Color.html("#B45309"))

	# PROP 7: Spiral-Bound Executive Desk Flip Calendar
	PixelPrimitives.px(img, 408, 249, 30, 2, Color.html("#1A0B14"))
	PixelPrimitives.px(img, 409, 229, 28, 21, Color.html("#130E1C"))
	PixelPrimitives.px(img, 411, 231, 24, 17, Color.html("#E8ECF8"))
	PixelPrimitives.px(img, 411, 231, 24, 4, Color.html("#272442"))
	PixelPrimitives.px(img, 411, 235, 24, 1, Color.html("#CBD5E1"))
	for rx in range(413, 432, 4):
		PixelPrimitives.px(img, rx, 227, 2, 5, Color.html("#94A3B8"))
		PixelPrimitives.px(img, rx, 227, 2, 2, Color.WHITE)
	for gy in range(238, 246, 3):
		PixelPrimitives.px(img, 413, gy, 20, 1, Color.html("#94A3B8"))
	for gx in range(417, 430, 4):
		PixelPrimitives.px(img, gx, 236, 1, 11, Color.html("#94A3B8"))
	PixelPrimitives.px(img, 422, 239, 3, 2, Color.html("#F59E0B"))

	# PROP 8 (Static Vase): Porcelain & Gold Amphora Flower Vase
	var vx := 454
	PixelPrimitives.px(img, vx - 10, 248, 20, 2, Color.html("#1A0B14"))
	var vase_half_widths: Array = [5, 4, 3, 3, 4, 6, 7, 8, 9, 9, 9, 9, 8, 8, 7, 6, 5, 4, 5, 6, 7, 7]
	for i in range(vase_half_widths.size()):
		var y := 226 + i
		var hw: int = vase_half_widths[i]
		var x := vx - hw
		var w := hw * 2
		PixelPrimitives.px(img, x - 1, y, w + 2, 1, Color.html("#120C18"))
		if i == 0:
			PixelPrimitives.px(img, x, y, w, 1, Color.html("#F59E0B"))
			PixelPrimitives.px(img, x + 1, y, maxi(2, w - 4), 1, Color.html("#FEF08A"))
		elif i == 9 or i == 10:
			PixelPrimitives.px(img, x, y, w, 1, Color.html("#D97706"))
			PixelPrimitives.px(img, x + 1, y, int(ceil(float(w) * 0.45)), 1, Color.html("#FEF08A"))
			PixelPrimitives.px(img, x + w - 3, y, 3, 1, Color.html("#92400E"))
		elif i >= 19:
			PixelPrimitives.px(img, x, y, w, 1, Color.html("#92400E") if i == 21 else Color.html("#D97706"))
			PixelPrimitives.px(img, x + 1, y, int(ceil(float(w) * 0.45)), 1, Color.html("#FDE047"))
		else:
			PixelPrimitives.px(img, x, y, w, 1, Color.html("#E6D8CA"))
			PixelPrimitives.px(img, x, y, maxi(2, int(ceil(float(w) * 0.36))), 1, Color.html("#F7EFE6"))
			if i >= 5 and i <= 14:
				PixelPrimitives.px(img, x + 1, y, 2, 1, Color.WHITE)
			var sh_w := maxi(2, int(floor(float(w) * 0.28)))
			PixelPrimitives.px(img, x + w - sh_w, y, sh_w, 1, Color.html("#B5A092"))
	PixelPrimitives.px(img, vx - 7, 248, 14, 1, Color.html("#120C18"))

	# PROP 9: Illuminated Vintage Brass Globe on 2 Aligned Reference Books
	PixelPrimitives.px(img, 465, 251, 68, 2, Color.html("#1A0B14"))
	PixelPrimitives.px(img, 466, 242, 65, 10, Color.html("#120C18"))
	PixelPrimitives.px(img, 468, 243, 24, 8, Color.html("#3B5C9E"))
	PixelPrimitives.px(img, 468, 243, 24, 2, Color.html("#7AA2EB"))
	PixelPrimitives.px(img, 472, 246, 16, 1, Color.html("#FDE047"))
	PixelPrimitives.px(img, 492, 243, 37, 8, Color.html("#2A223B"))
	PixelPrimitives.px(img, 492, 244, 35, 6, Color.html("#E8D5B0"))
	PixelPrimitives.px(img, 492, 246, 35, 1, Color.html("#B89B6E"))
	PixelPrimitives.px(img, 474, 235, 55, 8, Color.html("#120C18"))
	PixelPrimitives.px(img, 476, 236, 51, 6, Color.html("#6B3626"))
	PixelPrimitives.px(img, 476, 236, 51, 2, Color.html("#B86A42"))
	PixelPrimitives.px(img, 478, 236, 47, 1, Color.html("#F2B872"))

	var gx := 502
	var gy := 208
	PixelPrimitives.px(img, gx - 11, 231, 22, 5, Color.html("#140C14"))
	PixelPrimitives.px(img, gx - 9, 232, 18, 3, Color.html("#C2741E"))
	PixelPrimitives.px(img, gx - 6, 232, 10, 2, Color.html("#FDE047"))
	PixelPrimitives.px(img, gx - 2, 225, 4, 7, Color.html("#B45309"))
	PixelPrimitives.px(img, gx - 1, 225, 2, 7, Color.html("#FACC15"))
	PixelPrimitives.circle(img, gx, gy, 20, Color.html("#140D18"))
	PixelPrimitives.circle(img, gx, gy, 19, Color.html("#F59E0B"))
	PixelPrimitives.circle(img, gx - 1, gy, 18, Color.html("#140D18"))
	PixelPrimitives.circle(img, gx, gy, 17, Color.html("#A86146"))
	PixelPrimitives.circle(img, gx - 1, gy - 1, 15, Color.html("#D48A55"))
	PixelPrimitives.circle(img, gx - 3, gy - 3, 12, Color.html("#F2BD74"))
	PixelPrimitives.px(img, gx - 10, gy - 8, 9, 6, Color.html("#6E3F44"))
	PixelPrimitives.px(img, gx - 8, gy - 2, 6, 8, Color.html("#5C343F"))
	PixelPrimitives.px(img, gx + 2, gy - 10, 10, 7, Color.html("#693C43"))
	PixelPrimitives.px(img, gx + 4, gy - 3, 9, 9, Color.html("#57313D"))
	PixelPrimitives.px(img, gx + 1, gy + 6, 7, 5, Color.html("#4F2B38"))
	PixelPrimitives.px(img, gx - 15, gy, 30, 1, Color(62.0 / 255.0, 32.0 / 255.0, 42.0 / 255.0, 0.25))
	PixelPrimitives.px(img, gx, gy - 15, 1, 30, Color(62.0 / 255.0, 32.0 / 255.0, 42.0 / 255.0, 0.25))
	PixelPrimitives.px(img, gx - 10, gy - 10, 5, 5, Color.html("#FFF8D1"))
	PixelPrimitives.px(img, gx - 11, gy - 7, 2, 5, Color.html("#FDE68A"))
	PixelPrimitives.px(img, gx - 8, gy - 11, 4, 2, Color.WHITE)
	PixelPrimitives.px(img, gx - 1, gy - 21, 3, 3, Color.html("#FEF08A"))
	PixelPrimitives.px(img, gx - 1, gy + 18, 3, 3, Color.html("#F59E0B"))


static func draw_lounge_plants_behind_sofa(canvas: CanvasItem, t: float) -> void:
	_draw_plant_foliage(canvas, 534, 218, 0.82, t)
	_draw_plant_foliage(canvas, 632, 218, 0.9, t)


static func draw_furniture_dynamic(canvas: CanvasItem, t: float) -> void:
	# Floor lantern golden flicker pool
	var lantern_flicker := sin(t * 4.8) * 0.02
	OfficeSkyline._draw_circle(canvas, 629, 248, 24, Color(1.0, 184.0 / 255.0, 72.0 / 255.0, 0.22 + lantern_flicker))
	OfficeSkyline._draw_circle(canvas, 629, 246, 14, Color(1.0, 220.0 / 255.0, 120.0 / 255.0, 0.28 + lantern_flicker))

	# Left floor plant foliage
	_draw_plant_foliage(canvas, 2, 286, 0.95, t)

	# Under-counter desk LED strip
	var center_x := 112 + 34
	var center_w := (566 - 112) - 68
	var led_pulse := sin(t * 2.4) * 0.03
	canvas.draw_rect(Rect2(center_x + 4, 274, center_w - 8, 14), Color(1.0, 178.0 / 255.0, 66.0 / 255.0, 0.22 + led_pulse), true)
	canvas.draw_rect(Rect2(center_x + 8, 274, center_w - 16, 7), Color(1.0, 224.0 / 255.0, 128.0 / 255.0, 0.34 + led_pulse), true)
	canvas.draw_rect(Rect2(center_x + 2, 272, center_w - 4, 3), Color.html("#F59E0B"), true)
	canvas.draw_rect(Rect2(center_x + 4, 272, center_w - 8, 2), Color.html("#FDE047"), true)
	canvas.draw_rect(Rect2(center_x + 10, 273, center_w - 20, 1), Color.html("#FFFCE6"), true)

	# Desk lamp volumetric golden light cone + floating dust motes
	var cone_flicker := sin(t * 6.0) * 0.012
	var cone_pts := PackedVector2Array([
		Vector2(184, 179),
		Vector2(224, 178),
		Vector2(244, 249),
		Vector2(154, 249),
	])
	canvas.draw_colored_polygon(cone_pts, Color(1.0, 212.0 / 255.0, 110.0 / 255.0, 0.13 + cone_flicker))
	for m in range(8):
		var mx := int(round(170.0 + fmod(float(m * 13) + t * (1.8 + float(m % 3)), 54.0)))
		var my := int(round(186.0 + fmod(float(m * 9) + sin(t * 1.4 + float(m)) * 5.0, 48.0)))
		canvas.draw_rect(Rect2(mx, my, 1, 1), Color.html("#FFF7C2") if m % 2 == 0 else Color.html("#FDE047"), true)

	# Laptop breathing cyan power LED
	var led_col := Color.html("#7DD3FC") if int(floor(t * 1.5)) % 4 != 0 else Color.html("#334155")
	canvas.draw_rect(Rect2(225, 246, 1, 1), led_col, true)

	# Coffee mug rising pixel steam wisps
	for s in range(14):
		var progress := fmod(t * 0.52 + float(s) / 14.0, 1.0)
		var sy := int(round(230.0 - progress * 26.0))
		var wave := int(round(sin(progress * PI * 3.0 + t * 2.1) * 2.5))
		var sx := 308 + wave
		var alpha := sin(progress * PI) * 0.68
		if alpha > 0.12:
			canvas.draw_rect(Rect2(sx, sy, 3 if progress > 0.5 else 2, 2), Color(245.0 / 255.0, 245.0 / 255.0, 1.0, alpha), true)

	# CEO Nameplate Letters with periodic highlight
	var ceo_col := Color.WHITE if int(floor(t * 2.0)) % 10 == 0 else Color.html("#FCE7A2")
	# C
	canvas.draw_rect(Rect2(339, 240, 5, 1), ceo_col, true)
	canvas.draw_rect(Rect2(338, 241, 2, 3), ceo_col, true)
	canvas.draw_rect(Rect2(339, 244, 5, 1), ceo_col, true)
	# E
	canvas.draw_rect(Rect2(350, 240, 6, 1), ceo_col, true)
	canvas.draw_rect(Rect2(350, 241, 2, 4), ceo_col, true)
	canvas.draw_rect(Rect2(350, 242, 5, 1), ceo_col, true)
	canvas.draw_rect(Rect2(350, 244, 6, 1), ceo_col, true)
	# O
	canvas.draw_rect(Rect2(363, 240, 5, 1), ceo_col, true)
	canvas.draw_rect(Rect2(362, 241, 2, 3), ceo_col, true)
	canvas.draw_rect(Rect2(367, 241, 2, 3), ceo_col, true)
	canvas.draw_rect(Rect2(363, 244, 5, 1), ceo_col, true)

	# Animated Flower Bouquet Stems & Blossoms in Porcelain Vase (x = 454, neckY = 226)
	var vx := 454
	var neck_y := 226
	var computed: Array = []
	var c_stem_ink := Color.html("#0F2417")
	var c_stem_mid := Color.html("#2E8B44")
	var c_stem_hi := Color.html("#7CE868")

	for spec in BOUQUET_SPECS:
		var phase: float = spec["phase"]
		var breeze_x := sin(t * 2.1 + phase) * 1.15
		var bob_y := int(round(sin(t * 2.6 + phase * 1.3) * 0.65))
		var target_y: int = int(spec["baseTopY"]) + bob_y
		var span_y := maxi(1, neck_y - target_y)
		var last_x: int = vx + int(spec["startDx"])
		for y in range(neck_y, target_y - 1, -1):
			var frac := float(neck_y - y) / float(span_y)
			var curve_frac := frac * (1.15 - 0.15 * frac)
			var sx := int(round(float(vx + int(spec["startDx"])) + (float(int(spec["endDx"]) - int(spec["startDx"])) + breeze_x) * curve_frac))
			last_x = sx
			canvas.draw_rect(Rect2(sx - 1, y, 3, 1), c_stem_ink, true)
			canvas.draw_rect(Rect2(sx, y, 2, 1), c_stem_mid, true)
			canvas.draw_rect(Rect2(sx, y, 1, 1), c_stem_hi, true)
		computed.append({"fx": last_x, "fy": target_y, "spec": spec})

	# Vase leaves
	var leaf_bob_l := int(round(sin(t * 2.1) * 0.55))
	var leaf_bob_r := int(round(sin(t * 2.1 + 1.5) * 0.55))
	canvas.draw_rect(Rect2(vx - 8, 223 + leaf_bob_l, 6, 3), c_stem_ink, true)
	canvas.draw_rect(Rect2(vx - 10, 224 + leaf_bob_l, 4, 2), c_stem_ink, true)
	canvas.draw_rect(Rect2(vx - 7, 224 + leaf_bob_l, 5, 2), c_stem_mid, true)
	canvas.draw_rect(Rect2(vx - 9, 224 + leaf_bob_l, 4, 1), c_stem_hi, true)

	canvas.draw_rect(Rect2(vx + 3, 223 + leaf_bob_r, 6, 3), c_stem_ink, true)
	canvas.draw_rect(Rect2(vx + 7, 224 + leaf_bob_r, 4, 2), c_stem_ink, true)
	canvas.draw_rect(Rect2(vx + 3, 224 + leaf_bob_r, 5, 2), Color.html("#237037"), true)
	canvas.draw_rect(Rect2(vx + 5, 224 + leaf_bob_r, 4, 1), Color.html("#68D158"), true)

	# Blossoms
	var c_petal_ink := Color.html("#120B18")
	for item in computed:
		var fx: int = item["fx"]
		var fy: int = item["fy"]
		var spec: Dictionary = item["spec"]
		var r: int = spec["radius"]
		var p_dark := Color.html(spec["petalDark"])
		var p_mid := Color.html(spec["petalMid"])
		var p_hi := Color.html(spec["petalHi"])
		var p_core := Color.html(spec["coreCol"])
		OfficeSkyline._draw_circle(canvas, fx, fy, r + 1, c_petal_ink)
		OfficeSkyline._draw_circle(canvas, fx, fy, r, p_mid)
		canvas.draw_rect(Rect2(fx - r + 1, fy + r - 2, (r - 1) * 2, 2), p_dark, true)
		canvas.draw_rect(Rect2(fx - r + 1, fy - r + 1, r, 2), p_hi, true)
		canvas.draw_rect(Rect2(fx - r + 1, fy - r + 2, 2, r - 1), p_hi, true)
		canvas.draw_rect(Rect2(fx - 1, fy - r, 2, 1), p_hi, true)
		canvas.draw_rect(Rect2(fx - r, fy - 1, 1, 2), p_hi, true)
		canvas.draw_rect(Rect2(fx + r - 1, fy - 1, 1, 2), p_mid, true)
		canvas.draw_rect(Rect2(fx - 1, fy - 1, 3, 3), p_dark, true)
		canvas.draw_rect(Rect2(fx - 1, fy - 1, 2, 2), p_core, true)

	# Small accent buds
	var bud_lx: int = computed[0]["fx"] + 4
	var bud_ly: int = computed[0]["fy"] - 4
	canvas.draw_rect(Rect2(bud_lx - 1, bud_ly, 3, 4), c_stem_ink, true)
	canvas.draw_rect(Rect2(bud_lx, bud_ly, 2, 2), Color.html("#F472B6"), true)
	canvas.draw_rect(Rect2(bud_lx, bud_ly, 1, 1), Color.html("#FCE7F3"), true)

	var bud_rx: int = computed[1]["fx"] - 4
	var bud_ry: int = computed[1]["fy"] - 4
	canvas.draw_rect(Rect2(bud_rx - 1, bud_ry, 3, 4), c_stem_ink, true)
	canvas.draw_rect(Rect2(bud_rx, bud_ry, 2, 2), Color.html("#38BDF8"), true)
	canvas.draw_rect(Rect2(bud_rx, bud_ry, 1, 1), Color.html("#E0F2FE"), true)

	# Pollen motes above bouquet
	for sp in range(2):
		var cycle := fmod(t * 0.45 + float(sp) * 0.5, 1.0)
		var sp_x := int(round(float(vx) + (-5.0 if sp == 0 else 5.0) + sin(cycle * TAU + t) * 2.0))
		var sp_y := int(round(205.0 - cycle * 10.0))
		var sp_alpha := sin(cycle * PI) * 0.75
		if sp_alpha > 0.18:
			canvas.draw_rect(Rect2(sp_x, sp_y, 1, 1), Color(254.0 / 255.0, 240.0 / 255.0, 138.0 / 255.0, sp_alpha), true)

	# Foreground corner leaf silhouette (bottom-left)
	var fg_sway := int(round(sin(t * 1.1) * 1.0))
	var fg_leaves: Array = [
		[16, 354, 18, "#143824", "#2C6E3B"],
		[42, 360, 16, "#123020", "#266136"],
		[8, 332, 14, "#184229", "#3B8545"],
		[28, 340, 13, "#1A4A2D", "#49994D"],
	]
	var fg_ink := Color.html("#091811")
	for fl in fg_leaves:
		var flx: int = int(fl[0]) + fg_sway
		var fly: int = int(fl[1])
		var fr: int = int(fl[2])
		OfficeSkyline._draw_circle(canvas, flx, fly, fr + 1, fg_ink)
		OfficeSkyline._draw_circle(canvas, flx, fly, fr, Color.html(fl[3]))
		OfficeSkyline._draw_circle(canvas, flx - 3, fly - 3, int(floor(float(fr) * 0.65)), Color.html(fl[4]))

	# Subtle ceiling shadow vignette
	canvas.draw_rect(Rect2(0, 0, PixelPrimitives.BASE_W, 5), Color(8.0 / 255.0, 6.0 / 255.0, 18.0 / 255.0, 0.14), true)
