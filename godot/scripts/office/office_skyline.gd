class_name OfficeSkyline
extends RefCounted
## Panoramic sunset sky (4x4 Bayer dithered), stars, sun, clouds, jetliner,
## parallax city towers, window mullions, dust motes, and ceiling soffit fixtures.

const WIN_LEFT: int = 176
const WIN_W: int = PixelPrimitives.BASE_W - WIN_LEFT # 464
const HORIZON_Y: int = 224

const FAR_TOWERS: Array = [
	{"x": 184, "y": 158, "w": 18, "h": 66},
	{"x": 222, "y": 146, "w": 20, "h": 78},
	{"x": 268, "y": 154, "w": 22, "h": 70},
	{"x": 312, "y": 144, "w": 18, "h": 80},
	{"x": 356, "y": 162, "w": 24, "h": 62},
	{"x": 428, "y": 156, "w": 20, "h": 68},
	{"x": 468, "y": 142, "w": 22, "h": 82},
	{"x": 518, "y": 154, "w": 20, "h": 70},
	{"x": 572, "y": 148, "w": 24, "h": 76},
	{"x": 612, "y": 160, "w": 22, "h": 64},
]

const MID_TOWERS: Array = [
	{"x": 192, "y": 130, "w": 26, "h": 94, "body": "#242352", "shade": "#151536", "rim": "#D97B7C", "crownGlow": true, "spire": false, "beacon": false, "seed": 11},
	{"x": 228, "y": 154, "w": 22, "h": 70, "body": "#2C2657", "shade": "#19163A", "rim": "#E58A72", "crownGlow": false, "spire": false, "beacon": false, "seed": 23},
	{"x": 256, "y": 144, "w": 20, "h": 80, "body": "#262354", "shade": "#151436", "rim": "#EB9272", "crownGlow": false, "spire": false, "beacon": false, "seed": 37},
	{"x": 292, "y": 132, "w": 24, "h": 92, "body": "#22214F", "shade": "#131333", "rim": "#F29D70", "crownGlow": false, "spire": true, "beacon": true, "seed": 47},
	{"x": 322, "y": 158, "w": 26, "h": 66, "body": "#31295C", "shade": "#1B173D", "rim": "#F5AA78", "crownGlow": false, "spire": false, "beacon": false, "seed": 59},
	{"x": 356, "y": 164, "w": 22, "h": 60, "body": "#2E2759", "shade": "#19163A", "rim": "#F7B47C", "crownGlow": false, "spire": false, "beacon": false, "seed": 71},
	{"x": 428, "y": 150, "w": 24, "h": 74, "body": "#242352", "shade": "#141434", "rim": "#F7B47C", "crownGlow": true, "spire": false, "beacon": false, "seed": 83},
	{"x": 458, "y": 162, "w": 20, "h": 62, "body": "#2F2859", "shade": "#1A163B", "rim": "#EB9272", "crownGlow": false, "spire": false, "beacon": false, "seed": 97},
	{"x": 484, "y": 136, "w": 26, "h": 88, "body": "#222250", "shade": "#131334", "rim": "#F29E70", "crownGlow": false, "spire": true, "beacon": true, "seed": 109},
	{"x": 518, "y": 148, "w": 24, "h": 76, "body": "#292556", "shade": "#161538", "rim": "#E68C72", "crownGlow": false, "spire": false, "beacon": false, "seed": 127},
	{"x": 552, "y": 158, "w": 22, "h": 66, "body": "#2D2757", "shade": "#181539", "rim": "#DC8074", "crownGlow": false, "spire": false, "beacon": false, "seed": 139},
	{"x": 582, "y": 144, "w": 26, "h": 80, "body": "#23214F", "shade": "#141333", "rim": "#D97B7C", "crownGlow": true, "spire": false, "beacon": false, "seed": 151},
	{"x": 614, "y": 156, "w": 24, "h": 68, "body": "#282454", "shade": "#161436", "rim": "#CF7378", "crownGlow": false, "spire": false, "beacon": false, "seed": 163},
]


static func bake_sky_gradient() -> ImageTexture:
	var img := Image.create(WIN_W, 216, false, Image.FORMAT_RGBA8)
	var bands: Array = [
		{"y": 16, "c": Color.html("#171E52")},
		{"y": 44, "c": Color.html("#24296B")},
		{"y": 74, "c": Color.html("#3F327C")},
		{"y": 102, "c": Color.html("#6E3C8B")},
		{"y": 128, "c": Color.html("#B04D84")},
		{"y": 150, "c": Color.html("#E26F72")},
		{"y": 170, "c": Color.html("#F69A5E")},
		{"y": 190, "c": Color.html("#FDCF74")},
		{"y": 210, "c": Color.html("#FFE79E")},
	]

	for i in range(bands.size() - 1):
		var y0: int = bands[i]["y"]
		var y1: int = bands[i + 1]["y"]
		var span := y1 - y0
		var c0: Color = bands[i]["c"]
		var c1: Color = bands[i + 1]["c"]
		img.fill_rect(Rect2i(0, y0 - 16, WIN_W, span), c0)

		var dither_h := mini(12, span)
		for dy in range(dither_h):
			var y := y1 - dither_h + dy
			var threshold := (float(dy + 1) / float(dither_h + 1)) * 16.0
			var bayer_row: Array = PixelPrimitives.BAYER_4[y & 3]
			for x in range(WIN_LEFT, PixelPrimitives.BASE_W):
				if float(bayer_row[x & 3]) < threshold:
					img.set_pixel(x - WIN_LEFT, y - 16, c1)

	img.fill_rect(Rect2i(0, 210 - 16, WIN_W, 22), Color.html("#FFE69A"))
	return ImageTexture.create_from_image(img)


static func _draw_px(canvas: CanvasItem, x: int, y: int, w: int, h: int, color: Color) -> void:
	if w <= 0 or h <= 0:
		return
	canvas.draw_rect(Rect2(x, y, w, h), color, true)


static func _draw_circle(canvas: CanvasItem, cx: int, cy: int, r: int, color: Color) -> void:
	var r2 := r * r
	for dy in range(-r, r + 1):
		var dx_max := int(floor(sqrt(float(r2 - dy * dy))))
		canvas.draw_rect(Rect2(cx - dx_max, cy + dy, dx_max * 2 + 1, 1), color, true)


static func _draw_cloud(canvas: CanvasItem, cx: float, cy: float, w: int, h: int, hi: Color, mid: Color, low: Color) -> void:
	var ix := int(round(cx))
	var iy := int(round(cy))
	_draw_px(canvas, ix, iy + int(floor(h * 0.48)), w, int(ceil(h * 0.52)), low)
	_draw_px(canvas, ix + 5, iy + int(floor(h * 0.25)), w - 10, int(ceil(h * 0.56)), mid)
	_draw_px(canvas, ix + int(floor(w * 0.14)), iy, int(floor(w * 0.34)), int(ceil(h * 0.5)), hi)
	_draw_px(canvas, ix + int(floor(w * 0.44)), iy - 2, int(floor(w * 0.26)), int(ceil(h * 0.55)), hi)
	_draw_px(canvas, ix + int(floor(w * 0.65)), iy + 2, int(floor(w * 0.22)), int(ceil(h * 0.42)), mid)
	_draw_px(canvas, ix + int(floor(w * 0.18)), iy, int(floor(w * 0.26)), 1, Color.html("#FFE8B0"))
	_draw_px(canvas, ix - 10, iy + h - 3, 14, 2, low)
	_draw_px(canvas, ix + w - 4, iy + h - 4, 16, 2, low)


static func draw_sky_dynamic(canvas: CanvasItem, t: float, sky_shift_x: int) -> void:
	# Twilight stars
	var c_star_hi := Color.html("#E2EEFF")
	var c_star_lo := Color.html("#93A8E8")
	for s in range(26):
		var st_x := WIN_LEFT + 10 + int(floor(PixelPrimitives.hash2d(s, 3, 91) * float(WIN_W - 20)))
		var st_y := 20 + int(floor(PixelPrimitives.hash2d(s, 9, 47) * 58.0))
		if int(floor(t * 1.6 + float(s * 3))) % 7 != 0:
			_draw_px(canvas, st_x, st_y, 1, 1, c_star_hi if s % 3 == 0 else c_star_lo)

	# Glowing Setting Sun Disk
	var sun_x := 404 + int(round(float(sky_shift_x) * 0.4))
	var sun_y := 160
	_draw_circle(canvas, sun_x, sun_y, 26, Color(1.0, 218.0 / 255.0, 128.0 / 255.0, 0.16))
	_draw_circle(canvas, sun_x, sun_y, 18, Color(1.0, 232.0 / 255.0, 156.0 / 255.0, 0.28))
	_draw_circle(canvas, sun_x, sun_y, 11, Color.html("#FDE68A"))
	_draw_circle(canvas, sun_x, sun_y, 8, Color.html("#FFF8D6"))
	_draw_circle(canvas, sun_x, sun_y, 5, Color.WHITE)

	# Layered Pixel Sunset Clouds
	var drift := fmod(t * 2.1, 480.0)
	var sx := sky_shift_x
	_draw_cloud(canvas, 190.0 + fmod(drift * 0.45, 460.0) - 50.0 + sx, 118, 68, 14, Color.html("#F5A58E"), Color.html("#C35A84"), Color.html("#693B7E"))
	_draw_cloud(canvas, 310.0 + fmod(drift * 0.32, 460.0) - 70.0 + sx, 134, 84, 15, Color.html("#FFCC8E"), Color.html("#DF7585"), Color.html("#7B4284"))
	_draw_cloud(canvas, 480.0 + fmod(drift * 0.40, 460.0) - 80.0 + sx, 102, 72, 13, Color.html("#EA978E"), Color.html("#A84E84"), Color.html("#55337A"))
	_draw_cloud(canvas, 540.0 + fmod(drift * 0.28, 440.0) - 60.0 + sx, 68, 60, 11, Color.html("#A5639B"), Color.html("#673B85"), Color.html("#3B2C70"))

	# Commercial Jetliner with Soft Vapor Contrail
	var plane_cycle := fmod(t * 7.5, 260.0)
	var px_pos := int(round(520.0 - plane_cycle * 0.55 + float(sx)))
	var py_pos := int(round(122.0 - plane_cycle * 0.05))
	for c in range(1, 27):
		var cx := px_pos + 14 + c * 2
		var cy := py_pos + 2 - int(floor(float(c) * 0.18))
		var alpha := maxf(0.05, 0.46 - float(c) * 0.017)
		_draw_px(canvas, cx, cy, 3, 2 if c > 12 else 1, Color(1.0, 224.0 / 255.0, 210.0 / 255.0, alpha))

	_draw_px(canvas, px_pos + 1, py_pos + 2, 14, 2, Color.html("#E8EEF8"))
	_draw_px(canvas, px_pos + 3, py_pos + 1, 10, 1, Color.WHITE)
	_draw_px(canvas, px_pos, py_pos + 2, 2, 1, Color.html("#CBD5E1"))
	_draw_px(canvas, px_pos + 2, py_pos + 1, 2, 1, Color.html("#334155"))
	_draw_px(canvas, px_pos + 5, py_pos + 3, 7, 1, Color.html("#64748B"))
	_draw_px(canvas, px_pos + 6, py_pos + 4, 5, 2, Color.html("#94A3B8"))
	_draw_px(canvas, px_pos + 12, py_pos - 1, 3, 3, Color.html("#E2E8F0"))
	_draw_px(canvas, px_pos + 13, py_pos - 1, 2, 2, Color.html("#EF4444"))
	if int(floor(t * 3.5)) % 2 == 0:
		_draw_px(canvas, px_pos + 8, py_pos + 5, 1, 1, Color.html("#FF5C7A"))

	# Far Atmospheric City Skyline
	var far_body := Color.html("#4C336E")
	var far_rim := Color.html("#BC6F8B")
	var far_win := Color.html("#E2987C")
	for ft in FAR_TOWERS:
		var ftx: int = ft["x"]
		var fty: int = ft["y"]
		var ftw: int = ft["w"]
		var fth: int = ft["h"]
		_draw_px(canvas, ftx + sx, fty, ftw, fth, far_body)
		_draw_px(canvas, ftx + sx, fty, ftw, 1, far_rim)
		for wy in range(fty + 5, HORIZON_Y - 4, 6):
			for wx in range(3, ftw - 3, 4):
				if PixelPrimitives.hash2d(wx + ftx, wy, 19) > 0.52:
					_draw_px(canvas, ftx + wx + sx, wy, 2, 2, far_win)

	# Midground Detailed Illuminated Skyscrapers
	var c_cyan := Color.html("#8CE3FF")
	var c_gold := Color.html("#FFE07A")
	var c_amber := Color.html("#F5A547")
	var c_spire := Color.html("#5A4D85")
	var c_crown_a := Color.html("#FFE58F")
	var c_crown_b := Color.html("#FFFBEB")

	for mt in MID_TOWERS:
		var bx: int = int(mt["x"]) + sx
		var my: int = mt["y"]
		var mw: int = mt["w"]
		var mh: int = mt["h"]
		var body := Color.html(mt["body"])
		var shade := Color.html(mt["shade"])
		var rim := Color.html(mt["rim"])
		var m_seed: int = mt["seed"]

		_draw_px(canvas, bx, my, mw, mh, body)
		_draw_px(canvas, bx + mw - 5, my, 5, mh, shade)
		_draw_px(canvas, bx, my, 1, mh, rim)
		_draw_px(canvas, bx, my, mw - 4, 1, rim)

		if mt["spire"]:
			_draw_px(canvas, bx + 4, my - 6, mw - 8, 6, body)
			_draw_px(canvas, bx + 8, my - 12, mw - 16, 6, body)
			_draw_px(canvas, bx + int(floor(mw * 0.5)), my - 22, 1, 10, c_spire)
			_draw_px(canvas, bx + 4, my - 6, 1, 6, rim)

		if mt["crownGlow"]:
			_draw_px(canvas, bx + 3, my + 3, mw - 8, 4, c_crown_a)
			_draw_px(canvas, bx + 4, my + 4, mw - 10, 2, c_crown_b)

		if mt["beacon"]:
			var ax := bx + int(floor(mw * 0.5))
			var ay := my - 23 if mt["spire"] else my - 11
			var pulse := int(floor(t * 2.0 + float(m_seed))) % 4 < 2
			_draw_px(canvas, ax, ay, 1, 1, Color.html("#FF4D6D") if pulse else Color.html("#7A1C32"))
			if pulse:
				var glow := Color(1.0, 77.0 / 255.0, 109.0 / 255.0, 0.45)
				_draw_px(canvas, ax - 1, ay, 1, 1, glow)
				_draw_px(canvas, ax + 1, ay, 1, 1, glow)

		var start_y := my + 10 if mt["crownGlow"] else my + 5
		for wy in range(start_y, HORIZON_Y - 2, 5):
			for wx in range(3, mw - 6, 4):
				var r := PixelPrimitives.hash2d(wx, wy, m_seed)
				if r > 0.32:
					var off := r > 0.86 and (int(floor(t * 0.8 + float(wx * 3 + wy * 5))) % 8 == 0)
					if not off:
						var wc := c_cyan if r > 0.88 else (c_gold if r > 0.58 else c_amber)
						_draw_px(canvas, bx + wx, wy, 2, 3, wc)


static func bake_window_mullions_and_sill(img: Image) -> void:
	# Subtle Diagonal Glass Reflections across Panoramic Panes
	var glass_col := Color(1.0, 224.0 / 255.0, 240.0 / 255.0, 0.035)
	for band in range(4):
		var rx := 210 + band * 115
		for y in range(16, HORIZON_Y):
			var frac := float(y - 16) / float(HORIZON_Y - 16)
			var x_start := int(round(lerpf(float(rx), float(rx - 58), frac)))
			var x_end := int(round(lerpf(float(rx + 26), float(rx - 32), frac)))
			PixelPrimitives.px(img, x_start, y, x_end - x_start, 1, glass_col)

	# 5px Steel Grid Mullions
	var frame_dark := Color.html("#110E20")
	var frame_mid := Color.html("#1E1A33")
	var frame_rim := Color.html("#5E405E")
	var mullion_t := 5

	for hy in [16, 56, 100, 144, 188]:
		PixelPrimitives.px(img, WIN_LEFT, hy, WIN_W, mullion_t, frame_dark)
		PixelPrimitives.px(img, WIN_LEFT, hy + 1, WIN_W, 1, frame_mid)
		PixelPrimitives.px(img, WIN_LEFT, hy + mullion_t, WIN_W, 1, frame_rim)

	for vx in range(WIN_LEFT, PixelPrimitives.BASE_W, 42):
		PixelPrimitives.px(img, vx, 16, mullion_t, HORIZON_Y - 16, frame_dark)
		PixelPrimitives.px(img, vx + 1, 16, 1, HORIZON_Y - 16, frame_mid)
		PixelPrimitives.px(img, vx + mullion_t, 16, 1, HORIZON_Y - 16, frame_rim)

	# Architectural Sill & Lower Wall Apron beneath Panoramic Windows
	PixelPrimitives.px(img, WIN_LEFT, HORIZON_Y, WIN_W, 4, Color.html("#423557"))
	PixelPrimitives.px(img, WIN_LEFT, HORIZON_Y, WIN_W, 1, Color.html("#9E778B"))
	PixelPrimitives.px(img, WIN_LEFT, HORIZON_Y + 4, WIN_W, 6, Color.html("#151124"))
	PixelPrimitives.px(img, WIN_LEFT, HORIZON_Y + 10, WIN_W, 16, Color.html("#27203A"))


static func draw_window_dust_motes(canvas: CanvasItem, t: float) -> void:
	for p in range(10):
		var px_mote := int(round(float(WIN_LEFT + 24) + fmod(float(p * 43) + t * (1.2 + float(p % 3) * 0.4), float(WIN_W - 48))))
		var py_mote := int(round(136.0 + fmod(float(p * 17) + sin(t * 0.9 + float(p)) * 6.0, 78.0)))
		var alpha := 0.25 + (sin(t * 1.8 + float(p) * 1.7) + 1.0) * 0.22
		_draw_px(canvas, px_mote, py_mote, 1, 1, Color(1.0, 238.0 / 255.0, 170.0 / 255.0, alpha))


static func bake_ceiling_soffit_and_fixtures(img: Image) -> void:
	PixelPrimitives.px(img, 0, 0, PixelPrimitives.BASE_W, 14, Color.html("#151024"))
	PixelPrimitives.px(img, 0, 12, PixelPrimitives.BASE_W, 2, Color.html("#2B2040"))
	PixelPrimitives.px(img, WIN_LEFT, 13, WIN_W, 1, Color.html("#4C365A"))
	PixelPrimitives.px(img, 0, 14, PixelPrimitives.BASE_W, 2, Color.html("#0D0A18"))

	for cx in [180, 506]:
		var top_hw := 24.0
		var bot_hw := 19.0
		var height := 16
		for row in range(height):
			var frac := float(row) / float(height - 1)
			var hw := int(round(top_hw - frac * (top_hw - bot_hw)))
			var x: int = cx - hw
			var w: int = hw * 2
			PixelPrimitives.px(img, x - 1, row, w + 2, 1, Color.html("#0E0A16"))
			if row < 11:
				var body_col := Color.html("#5E3836") if row < 3 else (Color.html("#4A2B2C") if row < 8 else Color.html("#382024"))
				PixelPrimitives.px(img, x, row, w, 1, body_col)
				PixelPrimitives.px(img, x, row, 3, 1, Color.html("#8C5647"))
				PixelPrimitives.px(img, x + w - 3, row, 3, 1, Color.html("#261419"))
				if row == 1:
					PixelPrimitives.px(img, x + 3, row, w - 6, 1, Color.html("#7A4940"))
			elif row == 11:
				PixelPrimitives.px(img, x, row, w, 1, Color.html("#9E5E2B"))
				PixelPrimitives.px(img, x + 2, row, w - 4, 1, Color.html("#E09F48"))
			else:
				PixelPrimitives.px(img, x, row, w, 1, Color.html("#3B2224"))
				var pad := 4 if row == 15 else 2
				var dw := w - pad * 2
				var dx := x + pad
				if row == 12:
					PixelPrimitives.px(img, dx, row, dw, 1, Color.html("#F59E0B"))
				elif row == 13:
					PixelPrimitives.px(img, dx, row, dw, 1, Color.html("#FDE047"))
					PixelPrimitives.px(img, dx + 4, row, dw - 8, 1, Color.html("#FEF9C3"))
				elif row == 14:
					PixelPrimitives.px(img, dx, row, dw, 1, Color.html("#FEF08A"))
					PixelPrimitives.px(img, dx + 5, row, dw - 10, 1, Color.WHITE)
				else:
					PixelPrimitives.px(img, dx, row, dw, 1, Color.html("#D97706"))


static func draw_ceiling_lights_glow(canvas: CanvasItem, t: float) -> void:
	var pulse := sin(t * 2.2) * 0.015
	for cx in [180, 506]:
		# Concentric crisp warm glow bands approximating the radial gradient smoothly
		for ring in range(6, 0, -1):
			var frac := float(ring) / 6.0
			var rx := int(round(38.0 * frac))
			var ry := int(round(20.0 * frac))
			var a := (1.0 - frac) * (0.14 + pulse * 0.5)
			var col := Color(1.0, lerpf(168.0 / 255.0, 224.0 / 255.0, 1.0 - frac), lerpf(75.0 / 255.0, 130.0 / 255.0, 1.0 - frac), a)
			for dy in range(0, ry):
				var half_w := int(round(float(rx) * sqrt(maxf(0.0, 1.0 - pow(float(dy) / float(maxi(1, ry)), 2.0)))))
				_draw_px(canvas, cx - half_w, 16 + dy, half_w * 2, 1, col)
