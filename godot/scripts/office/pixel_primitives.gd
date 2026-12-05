class_name PixelPrimitives
extends RefCounted
## Shared pixel-art drawing primitives & deterministic hash for 640x360 HD office rendering.

const BASE_W: int = 640
const BASE_H: int = 360

const BAYER_4: Array = [
	[0, 8, 2, 10],
	[12, 4, 14, 6],
	[3, 11, 1, 9],
	[15, 7, 13, 5],
]


static func px(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	if w <= 0 or h <= 0:
		return
	var img_w := img.get_width()
	var img_h := img.get_height()
	var x0 := maxi(0, x)
	var y0 := maxi(0, y)
	var x1 := mini(img_w, x + w)
	var y1 := mini(img_h, y + h)
	if x0 >= x1 or y0 >= y1:
		return

	if color.a >= 0.999:
		img.fill_rect(Rect2i(x0, y0, x1 - x0, y1 - y0), color)
	else:
		var a := color.a
		var inv_a := 1.0 - a
		for py in range(y0, y1):
			for px_i in range(x0, x1):
				var dst := img.get_pixel(px_i, py)
				var out_a := a + dst.a * inv_a
				if out_a <= 0.0001:
					continue
				var out_r := (color.r * a + dst.r * dst.a * inv_a) / out_a
				var out_g := (color.g * a + dst.g * dst.a * inv_a) / out_a
				var out_b := (color.b * a + dst.b * dst.a * inv_a) / out_a
				img.set_pixel(px_i, py, Color(out_r, out_g, out_b, out_a))


static func hline(img: Image, x: int, y: int, w: int, color: Color) -> void:
	px(img, x, y, w, 1, color)


static func vline(img: Image, x: int, y: int, h: int, color: Color) -> void:
	px(img, x, y, 1, h, color)


static func circle(img: Image, cx: int, cy: int, r: int, color: Color) -> void:
	var r2 := r * r
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			if dx * dx + dy * dy <= r2:
				px(img, cx + dx, cy + dy, 1, 1, color)


static func line(img: Image, x0: int, y0: int, x1: int, y1: int, color: Color, thickness: int = 1) -> void:
	var steps := maxi(maxi(absi(x1 - x0), absi(y1 - y0)), 1)
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var x := int(round(lerpf(float(x0), float(x1), t)))
		var y := int(round(lerpf(float(y0), float(y1), t)))
		px(img, x, y, thickness, thickness, color)


static func hash2d(x: int, y: int, seed_val: int = 0) -> float:
	# Exact 32-bit unsigned integer hash matching pixelPrimitives.ts
	var n: int = (x * 374761393 + y * 668265263 + seed_val * 1442695041) & 0xFFFFFFFF
	n = (n ^ (n >> 13)) & 0xFFFFFFFF
	n = (n * 1274126177) & 0xFFFFFFFF
	n = (n ^ (n >> 16)) & 0xFFFFFFFF
	return float(n) / 4294967295.0


static func hex(code: String, alpha: float = 1.0) -> Color:
	var c := Color.html(code)
	c.a = alpha
	return c
