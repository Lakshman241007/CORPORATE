class_name PixelSpriteCatalog
extends RefCounted
## Catalog of pixel-art sprite sheets generated from src/pixel/sprites.ts.

const SPRITE_DEFS: Dictionary = {
	"play": {"w": 16, "h": 16, "frames": 4},
	"company": {"w": 16, "h": 16, "frames": 4},
	"trophy": {"w": 16, "h": 16, "frames": 4},
	"megaphone": {"w": 16, "h": 16, "frames": 4},
	"settings": {"w": 16, "h": 16, "frames": 4},
	"credits": {"w": 16, "h": 16, "frames": 4},
	"hire": {"w": 18, "h": 16, "frames": 4},
	"develop": {"w": 18, "h": 16, "frames": 4},
	"grow": {"w": 16, "h": 16, "frames": 4},
	"crown": {"w": 18, "h": 14, "frames": 4},
}

static var _textures: Dictionary = {}


static func get_sheet(sprite_name: String) -> Texture2D:
	if _textures.has(sprite_name):
		return _textures[sprite_name] as Texture2D
	var path := "res://assets/sprites/%s.png" % sprite_name
	var tex := load(path) as Texture2D
	if tex != null:
		_textures[sprite_name] = tex
	return tex


static func get_sprite_meta(sprite_name: String) -> Dictionary:
	return SPRITE_DEFS.get(sprite_name, {"w": 16, "h": 16, "frames": 4})


static func clear_cache() -> void:
	_textures.clear()
