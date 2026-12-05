class_name CorporateFonts
extends RefCounted
## Provides cached static Outfit FontFile resources at exact weights matching the React UI.

const WEIGHT_PATHS: Dictionary = {
	500: "res://assets/fonts/Outfit-Medium.ttf",
	600: "res://assets/fonts/Outfit-SemiBold.ttf",
	700: "res://assets/fonts/Outfit-Bold.ttf",
	800: "res://assets/fonts/Outfit-ExtraBold.ttf",
	900: "res://assets/fonts/Outfit-Black.ttf",
}
const PIXELIFY_PATH := "res://assets/fonts/PixelifySans.ttf"

static var _cache: Dictionary = {}


static func get_outfit(weight: int = 600) -> Font:
	var w := 600
	if WEIGHT_PATHS.has(weight):
		w = weight
	if _cache.has(w):
		return _cache[w] as Font
	var font := load(WEIGHT_PATHS[w]) as Font
	if font != null:
		_cache[w] = font
	return font


static func medium() -> Font:
	return get_outfit(500)


static func semibold() -> Font:
	return get_outfit(600)


static func bold() -> Font:
	return get_outfit(700)


static func extrabold() -> Font:
	return get_outfit(800)


static func black() -> Font:
	return get_outfit(900)


static func pixelify() -> Font:
	if _cache.has("px"):
		return _cache["px"] as Font
	var font := load(PIXELIFY_PATH) as Font
	if font != null:
		_cache["px"] = font
	return font


static func clear_cache() -> void:
	_cache.clear()
