extends TextureRect
## Multi-frame crisp pixel-art sprite viewer driven by PNG sprite strips.

@export var sprite_name: String = "play":
	set(v):
		sprite_name = v
		_reload_sprite()

@export var display_size: int = 24:
	set(v):
		display_size = v
		_update_size()

@export var animate: bool = false:
	set(v):
		if animate == v:
			return
		animate = v
		if animate:
			_frame_index = 1
			_accum = 0.0
		else:
			_frame_index = 0
			_accum = 0.0
		_apply_frame()

@export var fps: float = 7.0

var _atlas: AtlasTexture = null
var _frame_w: int = 16
var _frame_h: int = 16
var _frame_count: int = 4
var _frame_index: int = 0
var _accum: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	_reload_sprite()


func _reload_sprite() -> void:
	var meta := PixelSpriteCatalog.get_sprite_meta(sprite_name)
	_frame_w = int(meta.get("w", 16))
	_frame_h = int(meta.get("h", 16))
	_frame_count = int(meta.get("frames", 4))

	var sheet := PixelSpriteCatalog.get_sheet(sprite_name)
	if sheet != null:
		_atlas = AtlasTexture.new()
		_atlas.atlas = sheet
		_apply_frame()
		texture = _atlas
	_update_size()


func _update_size() -> void:
	var h := int(round(float(display_size) * float(_frame_h) / float(maxi(1, _frame_w))))
	custom_minimum_size = Vector2(display_size, h)
	size = custom_minimum_size


func _apply_frame() -> void:
	if _atlas == null:
		return
	var idx := _frame_index % maxi(1, _frame_count)
	_atlas.region = Rect2(idx * _frame_w, 0, _frame_w, _frame_h)


func _process(delta: float) -> void:
	if not animate:
		return
	var step_sec := maxf(0.06, 1.0 / maxf(1.0, fps))
	_accum += delta
	if _accum >= step_sec:
		_accum = fmod(_accum, step_sec)
		_frame_index = (_frame_index + 1) % maxi(1, _frame_count)
		_apply_frame()
