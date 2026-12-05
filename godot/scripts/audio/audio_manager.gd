class_name AudioManager
extends Node
## Independent Ambient Music Loop player + Pooled Pixel SFX player.

const AMBIENT_LOOP_PATH := "res://assets/audio/ambient_menu_loop.wav"
const SFX_PATHS: Dictionary = {
	"hover_primary": "res://assets/audio/sfx_hover_primary.wav",
	"hover": "res://assets/audio/sfx_hover.wav",
	"dock_hover": "res://assets/audio/sfx_dock_hover.wav",
	"click": "res://assets/audio/sfx_click.wav",
	"play_start": "res://assets/audio/sfx_play_start.wav",
	"close": "res://assets/audio/sfx_close.wav",
}

const SFX_POOL_SIZE := 8
const TARGET_MUSIC_LINEAR := 0.28
const TARGET_SFX_LINEAR := 0.40

var sfx_enabled: bool = true
var music_enabled: bool = true
var music_volume: float = TARGET_MUSIC_LINEAR
var sfx_volume: float = TARGET_SFX_LINEAR

var _music_player: AudioStreamPlayer = null
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _sfx_streams: Dictionary = {}
var _music_tween: Tween = null


func _ready() -> void:
	_setup_music_player()
	_setup_sfx_pool()
	if music_enabled and sfx_enabled:
		start_music()


func _exit_tree() -> void:
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	for p in _sfx_pool:
		p.stop()
		p.stream = null
	_sfx_streams.clear()


func _setup_music_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "AmbientMusicPlayer"
	_music_player.bus = &"Music" if AudioServer.get_bus_index("Music") >= 0 else &"Master"
	_music_player.volume_db = -80.0

	var stream := load(AMBIENT_LOOP_PATH)
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		# 16-bit stereo = 4 bytes per frame
		var frame_bytes := 4 if wav.stereo else 2
		if wav.format == AudioStreamWAV.FORMAT_8_BITS:
			frame_bytes = 2 if wav.stereo else 1
		wav.loop_end = int(wav.data.size() / maxi(1, frame_bytes))
	_music_player.stream = stream
	add_child(_music_player)


func _setup_sfx_pool() -> void:
	var bus_name := &"SFX" if AudioServer.get_bus_index("SFX") >= 0 else &"Master"
	for key in SFX_PATHS.keys():
		var s := load(SFX_PATHS[key]) as AudioStream
		if s != null:
			_sfx_streams[key] = s

	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		p.bus = bus_name
		p.volume_db = linear_to_db(sfx_volume)
		add_child(p)
		_sfx_pool.append(p)


func set_audio_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	music_enabled = enabled
	if enabled:
		start_music()
	else:
		stop_music()


func set_sfx_only_enabled(enabled: bool) -> void:
	sfx_enabled = enabled


func set_music_only_enabled(enabled: bool) -> void:
	music_enabled = enabled
	if enabled:
		start_music()
	else:
		stop_music()


func start_music() -> void:
	if _music_player == null or _music_player.stream == null:
		return
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	if not _music_player.playing:
		_music_player.volume_db = -80.0
		_music_player.play()
	_music_tween = create_tween()
	_music_tween.tween_property(_music_player, "volume_db", linear_to_db(maxf(0.001, music_volume)), 0.65)


func stop_music() -> void:
	if _music_player == null or not _music_player.playing:
		return
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween()
	_music_tween.tween_property(_music_player, "volume_db", -80.0, 0.26)
	_music_tween.tween_callback(func() -> void:
		if not (music_enabled and sfx_enabled) and _music_player != null:
			_music_player.stop()
	)


func _play_sfx(key: String) -> void:
	if not sfx_enabled:
		return
	var stream := _sfx_streams.get(key, null) as AudioStream
	if stream == null or _sfx_pool.is_empty():
		return
	var player := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % _sfx_pool.size()
	player.stream = stream
	player.volume_db = linear_to_db(maxf(0.001, sfx_volume))
	player.play()


func play_hover(is_primary: bool = false) -> void:
	_play_sfx("hover_primary" if is_primary else "hover")


func play_dock_hover() -> void:
	_play_sfx("dock_hover")


func play_click() -> void:
	_play_sfx("click")


func play_start() -> void:
	_play_sfx("play_start")


func play_close() -> void:
	_play_sfx("close")
