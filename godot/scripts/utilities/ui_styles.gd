class_name UiStyles
extends RefCounted
## Shared pixel-art StyleBoxFlat & Label helpers for modal controls.


static func make_flat(bg: Color, border: Color, border_w: int = 2, pad_x: int = 12, pad_y: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func style_button(
	btn: Button,
	normal_bg: Color, hover_bg: Color, pressed_bg: Color,
	normal_border: Color, hover_border: Color,
	text_col: Color, font: Font, font_size: int
) -> void:
	var n := make_flat(normal_bg, normal_border, 2, 14, 7)
	var h := make_flat(hover_bg, hover_border, 2, 14, 7)
	var p := make_flat(pressed_bg, hover_border, 2, 14, 7)
	var f := make_flat(hover_bg, Color.html("#FEF08A"), 2, 14, 7)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)
	btn.add_theme_stylebox_override("focus", f)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_focus_color", text_col)
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
