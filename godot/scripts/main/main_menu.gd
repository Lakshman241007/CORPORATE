extends Control
## Root main menu controller managing:
## - Proportional 1280x720 desktop stage vs adapted compact/mobile layout
## - 6-button keyboard navigation (ArrowUp, ArrowDown, Enter) & modal ESC closing
## - SettingsManager persistence + immediate updates to AudioManager, OfficeBackground, and UI

const STAGE_W: float = 1280.0
const STAGE_H: float = 720.0

const LEFT_MENU_ITEMS: Array = [
	{"id": "play", "label": "Play", "sprite": "play", "primary": true},
	{"id": "company", "label": "My Company", "sprite": "company", "primary": false},
	{"id": "leaderboards", "label": "Leaderboards", "sprite": "trophy", "primary": false},
	{"id": "updates", "label": "Updates", "sprite": "megaphone", "primary": false},
	{"id": "settings", "label": "Settings", "sprite": "settings", "primary": false},
	{"id": "credits", "label": "Credits", "sprite": "credits", "primary": false},
]

var _focused_index: int = -1
var _menu_buttons: Array = []
var _is_compact: bool = false
var _is_two_col_compact: bool = false

@onready var _settings_mgr: SettingsManager = $SettingsManager
@onready var _audio_mgr: AudioManager = $AudioManager
@onready var _office_bg: Control = $OfficeBackground

@onready var _desktop_stage: Control = $DesktopStage
@onready var _desktop_logo_slot: Control = $DesktopStage/LogoSlot
@onready var _desktop_nav_slot: Control = $DesktopStage/NavSlot
@onready var _desktop_ea_slot: Control = $DesktopStage/EarlyAccessSlot
@onready var _desktop_dock_slot: Control = $DesktopStage/DockSlot

@onready var _compact_scrim: ColorRect = $CompactScrim
@onready var _compact_scroll: ScrollContainer = $CompactScrim/CompactScroll
@onready var _compact_logo_slot: CenterContainer = $CompactScrim/CompactScroll/Pad/VBox/LogoSlot
@onready var _compact_mid_grid: GridContainer = $CompactScrim/CompactScroll/Pad/VBox/MidCenter/MidGrid
@onready var _compact_nav_slot: VBoxContainer = $CompactScrim/CompactScroll/Pad/VBox/MidCenter/MidGrid/NavSlot
@onready var _compact_ea_slot: VBoxContainer = $CompactScrim/CompactScroll/Pad/VBox/MidCenter/MidGrid/EarlyAccessSlot
@onready var _compact_dock_slot: CenterContainer = $CompactScrim/CompactScroll/Pad/VBox/DockSlot

@onready var _logo: Control = $DesktopStage/LogoSlot/CorporateLogo
@onready var _nav_stack: VBoxContainer = $DesktopStage/NavSlot/NavStack
@onready var _ea_panel: Control = $DesktopStage/EarlyAccessSlot/EarlyAccessPanel
@onready var _dock: Control = $DesktopStage/DockSlot/BottomDock
@onready var _modal: Control = $MenuModal

@onready var _menu_btn_scene: PackedScene = preload("res://scenes/components/pixel_menu_button.tscn")


func _ready() -> void:
	_audio_mgr.add_to_group("audio_manager")

	_build_menu_buttons()

	_ea_panel.activated.connect(_open_modal.bind("early-access"))
	_dock.pillar_selected.connect(_open_modal)
	_modal.closed.connect(_on_modal_closed)
	_modal.setting_toggled.connect(_on_setting_toggled)
	_settings_mgr.settings_changed.connect(_apply_settings)

	_apply_settings(_settings_mgr.get_dict())
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()


func _exit_tree() -> void:
	CorporateFonts.clear_cache()
	PixelSpriteCatalog.clear_cache()


func _build_menu_buttons() -> void:
	for child in _nav_stack.get_children():
		child.queue_free()
	_menu_buttons.clear()

	for idx in range(LEFT_MENU_ITEMS.size()):
		var item: Dictionary = LEFT_MENU_ITEMS[idx]
		var btn := _menu_btn_scene.instantiate()
		btn.setup(item["id"], item["label"], item["sprite"], bool(item["primary"]))
		btn.activated.connect(_open_modal)
		btn.hover_changed.connect(_on_button_hover_changed)
		_nav_stack.add_child(btn)
		_menu_buttons.append(btn)


func _on_button_hover_changed(is_hovered: bool) -> void:
	if is_hovered and _focused_index != -1:
		_set_focused_index(-1)


func _set_focused_index(new_idx: int) -> void:
	_focused_index = new_idx
	for i in range(_menu_buttons.size()):
		_menu_buttons[i].focused_by_kb = (i == _focused_index)


func _open_modal(modal_id: String) -> void:
	_dock.active_id = modal_id if modal_id in ["build", "hire", "develop", "grow", "compete"] else ""
	_modal.open_modal(modal_id, _settings_mgr.get_dict())


func _on_modal_closed() -> void:
	_dock.active_id = ""


func _on_setting_toggled(key: String, value: bool) -> void:
	_settings_mgr.update_setting(key, value)


func _apply_settings(settings: Dictionary) -> void:
	var sfx_on := bool(settings.get("sfx_enabled", true))
	var parallax_on := bool(settings.get("parallax_enabled", true))
	var reduced := bool(settings.get("reduced_motion", false))

	_audio_mgr.set_audio_enabled(sfx_on)
	_office_bg.parallax_enabled = parallax_on
	_office_bg.reduced_motion = reduced
	_logo.reduced_motion = reduced
	_ea_panel.reduced_motion = reduced
	_dock.reduced_motion = reduced
	for btn in _menu_buttons:
		btn.reduced_motion = reduced
	_modal.update_settings(settings)


func _update_responsive_layout() -> void:
	var vp := get_viewport_rect().size
	var aspect := vp.x / maxf(1.0, vp.y)
	var next_compact := vp.x < 820.0 or aspect < 1.02
	var next_two_col := vp.x >= 580.0

	if next_compact != _is_compact:
		_is_compact = next_compact
		if _is_compact:
			_logo.compact = true
			_logo.reparent(_compact_logo_slot, false)
			_nav_stack.reparent(_compact_nav_slot, false)
			_ea_panel.reparent(_compact_ea_slot, false)
			_dock.reparent(_compact_dock_slot, false)
		else:
			_logo.compact = false
			_logo.reparent(_desktop_logo_slot, false)
			_nav_stack.reparent(_desktop_nav_slot, false)
			_ea_panel.reparent(_desktop_ea_slot, false)
			_dock.reparent(_desktop_dock_slot, false)

	_desktop_stage.visible = not _is_compact
	_compact_scrim.visible = _is_compact

	if not _is_compact:
		var stage_scale := minf(vp.x / STAGE_W, vp.y / STAGE_H)
		_desktop_stage.scale = Vector2(stage_scale, stage_scale)
		_desktop_stage.position = (vp - Vector2(STAGE_W, STAGE_H) * stage_scale) * 0.5
		_ea_panel.custom_minimum_size = Vector2(256, 214)
		_ea_panel.size = Vector2(256, 214)
		_dock.custom_minimum_size = Vector2(748, 102)
	else:
		_is_two_col_compact = next_two_col
		_compact_mid_grid.columns = 2 if _is_two_col_compact else 1
		var inner_w := clampf(vp.x - 48.0, 260.0, 560.0)
		if _is_two_col_compact:
			var col_w := floorf((inner_w - 20.0) * 0.5)
			_compact_nav_slot.custom_minimum_size = Vector2(col_w, 0)
			_compact_ea_slot.custom_minimum_size = Vector2(col_w, 0)
			_ea_panel.custom_minimum_size = Vector2(col_w, 214)
		else:
			_compact_nav_slot.custom_minimum_size = Vector2(inner_w, 0)
			_compact_ea_slot.custom_minimum_size = Vector2(inner_w, 0)
			_ea_panel.custom_minimum_size = Vector2(inner_w, 214)
		var dock_w := clampf(vp.x - 48.0, 300.0, 700.0)
		_dock.custom_minimum_size = Vector2(dock_w, 102)


func _unhandled_input(event: InputEvent) -> void:
	if _modal.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_DOWN:
			get_viewport().set_input_as_handled()
			var next_idx := 0 if _focused_index < 0 else (_focused_index + 1) % LEFT_MENU_ITEMS.size()
			_set_focused_index(next_idx)
			_audio_mgr.play_hover(next_idx == 0)
		elif event.keycode == KEY_UP:
			get_viewport().set_input_as_handled()
			var prev_idx := LEFT_MENU_ITEMS.size() - 1 if _focused_index < 0 else (_focused_index - 1 + LEFT_MENU_ITEMS.size()) % LEFT_MENU_ITEMS.size()
			_set_focused_index(prev_idx)
			_audio_mgr.play_hover(prev_idx == 0)
		elif (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER) and _focused_index >= 0:
			get_viewport().set_input_as_handled()
			var item: Dictionary = LEFT_MENU_ITEMS[_focused_index]
			if bool(item["primary"]):
				_audio_mgr.play_start()
			else:
				_audio_mgr.play_click()
			_open_modal(item["id"])
