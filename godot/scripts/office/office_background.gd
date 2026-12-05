extends Control
## Procedural 640x360 modern HD pixel-art executive office background with
## layered parallax, Bayer sunset sky, animated city & props, and nearest-neighbor cover scaling.

var parallax_enabled: bool = true
var reduced_motion: bool = false:
	set(value):
		reduced_motion = value
		if reduced_motion:
			_elapsed = 0.0
			_sky_shift_x = 0
			_pointer_cx = 0.0
			_pointer_cy = 0.0
			_queue_all_redraws()

var _elapsed: float = 0.0
var _pointer_tx: float = 0.0
var _pointer_ty: float = 0.0
var _pointer_cx: float = 0.0
var _pointer_cy: float = 0.0
var _sky_shift_x: int = 0

@onready var _subviewport: SubViewport = $SubViewport
@onready var _display_rect: TextureRect = $DisplayRect
@onready var _sky_gradient_sprite: Sprite2D = $SubViewport/SkyGradientSprite
@onready var _sky_dynamic: Node2D = $SubViewport/SkyDynamic
@onready var _mid_static_sprite: Sprite2D = $SubViewport/MidStaticSprite
@onready var _mid_dynamic: Node2D = $SubViewport/MidDynamic
@onready var _fore_static_sprite: Sprite2D = $SubViewport/ForeStaticSprite
@onready var _fore_dynamic: Node2D = $SubViewport/ForeDynamic


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bake_static_layers()
	_display_rect.texture = _subviewport.get_texture()
	_sky_dynamic.draw.connect(_on_draw_sky_dynamic)
	_mid_dynamic.draw.connect(_on_draw_mid_dynamic)
	_fore_dynamic.draw.connect(_on_draw_fore_dynamic)
	_queue_all_redraws()


func _bake_static_layers() -> void:
	# 1. Sky Sunset Bayer Gradient (x: 176..640, y: 16..232)
	_sky_gradient_sprite.texture = OfficeSkyline.bake_sky_gradient()
	_sky_gradient_sprite.centered = false
	_sky_gradient_sprite.position = Vector2(OfficeSkyline.WIN_LEFT, 16)

	# 2. Mid Static Layer: Window glass/mullions/sill, bookshelf, ceiling soffit, floor, rug, back plant pots
	var mid_img := Image.create(PixelPrimitives.BASE_W, PixelPrimitives.BASE_H, false, Image.FORMAT_RGBA8)
	mid_img.fill(Color(0, 0, 0, 0))
	OfficeSkyline.bake_window_mullions_and_sill(mid_img)
	OfficeBookshelf.bake_bookshelf(mid_img)
	OfficeSkyline.bake_ceiling_soffit_and_fixtures(mid_img)
	OfficeFurniture.bake_floor_and_lounge(mid_img)
	_mid_static_sprite.texture = ImageTexture.create_from_image(mid_img)
	_mid_static_sprite.centered = false

	# 3. Foreground Static Layer: CEO Chair + Mahogany Desk + Static Desk Props
	# (Note: sofa is baked in mid_img; only plants behind sofa sit behind mid_img/fore_img?
	# Wait: sofa should occlude the back lounge plants! So put sofa+lantern+left baseboard into fore_img!)
	var fore_img := Image.create(PixelPrimitives.BASE_W, PixelPrimitives.BASE_H, false, Image.FORMAT_RGBA8)
	fore_img.fill(Color(0, 0, 0, 0))
	OfficeFurniture.bake_sofa_and_lantern(fore_img)
	OfficeFurniture.bake_ceo_chair(fore_img)
	OfficeFurniture.bake_desk_and_static_props(fore_img)
	_fore_static_sprite.texture = ImageTexture.create_from_image(fore_img)
	_fore_static_sprite.centered = false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var vp_size := get_viewport_rect().size
		var nx := (mm.position.x / maxf(1.0, vp_size.x) - 0.5) * 2.0
		var ny := (mm.position.y / maxf(1.0, vp_size.y) - 0.5) * 2.0
		_pointer_tx = clampf(nx, -1.0, 1.0)
		_pointer_ty = clampf(ny, -1.0, 1.0)


func _process(delta: float) -> void:
	if not reduced_motion:
		_elapsed += delta
	else:
		_elapsed = 0.0

	var target_x := _pointer_tx if (parallax_enabled and not reduced_motion) else 0.0
	var target_y := _pointer_ty if (parallax_enabled and not reduced_motion) else 0.0
	var damp := 1.0 - pow(1.0 - 0.06, clampf(delta * 60.0, 0.1, 4.0))
	_pointer_cx += (target_x - _pointer_cx) * damp
	_pointer_cy += (target_y - _pointer_cy) * damp
	_sky_shift_x = int(round(_pointer_cx * -4.0))

	_queue_all_redraws()


func _queue_all_redraws() -> void:
	if _sky_dynamic != null:
		_sky_dynamic.queue_redraw()
	if _mid_dynamic != null:
		_mid_dynamic.queue_redraw()
	if _fore_dynamic != null:
		_fore_dynamic.queue_redraw()


func _on_draw_sky_dynamic() -> void:
	OfficeSkyline.draw_sky_dynamic(_sky_dynamic, _elapsed, _sky_shift_x)


func _on_draw_mid_dynamic() -> void:
	OfficeFurniture.draw_lounge_plants_behind_sofa(_mid_dynamic, _elapsed)


func _on_draw_fore_dynamic() -> void:
	OfficeSkyline.draw_window_dust_motes(_fore_dynamic, _elapsed)
	OfficeBookshelf.draw_bookshelf_dynamic(_fore_dynamic, _elapsed)
	OfficeSkyline.draw_ceiling_lights_glow(_fore_dynamic, _elapsed)
	OfficeFurniture.draw_furniture_dynamic(_fore_dynamic, _elapsed)
