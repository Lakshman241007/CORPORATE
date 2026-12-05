extends Control
## Modal dialog shell matching MenuModal.tsx: dark backdrop, click-outside & ESC close,
## quantized pixel-art entrance, header icon/title, and dynamic modal body scene loader.

signal closed
signal setting_toggled(key: String, value: bool)

const MODAL_META: Dictionary = {
	"play": {"title": "Start Executive Career", "sprite": "play", "scene": "res://scenes/modals/play_modal.tscn"},
	"company": {"title": "My Company", "sprite": "company", "scene": "res://scenes/modals/company_modal.tscn"},
	"leaderboards": {"title": "Global CEO Leaderboards", "sprite": "trophy", "scene": "res://scenes/modals/leaderboard_modal.tscn"},
	"updates": {"title": "Patch Notes — v1.0 Early Access", "sprite": "megaphone", "scene": "res://scenes/modals/updates_modal.tscn"},
	"settings": {"title": "Game Settings", "sprite": "settings", "scene": "res://scenes/modals/settings_modal.tscn"},
	"credits": {"title": "Credits", "sprite": "credits", "scene": "res://scenes/modals/credits_modal.tscn"},
	"early-access": {"title": "Early Access Roadmap", "sprite": "crown", "scene": "res://scenes/modals/early_access_modal.tscn"},
	"build": {"title": "Build Your Headquarters", "sprite": "company", "scene": "res://scenes/modals/pillar_modal.tscn"},
	"hire": {"title": "Hire Executive Talent", "sprite": "hire", "scene": "res://scenes/modals/pillar_modal.tscn"},
	"develop": {"title": "Develop Flagship Products", "sprite": "develop", "scene": "res://scenes/modals/pillar_modal.tscn"},
	"grow": {"title": "Grow Market Valuation", "sprite": "grow", "scene": "res://scenes/modals/pillar_modal.tscn"},
	"compete": {"title": "Compete Against Rival CEOs", "sprite": "trophy", "scene": "res://scenes/modals/pillar_modal.tscn"},
}

var current_modal_id: String = ""
var reduced_motion: bool = false:
	set(v):
		reduced_motion = v
		if _header_sprite != null:
			_header_sprite.animate = visible and not reduced_motion

var _current_settings: Dictionary = {}
var _active_body: Node = null
var _anim_accum: float = 0.0
var _animating_in: bool = false

@onready var _backdrop: ColorRect = $Backdrop
@onready var _modal_card: Control = $CenterWrap/ModalCard
@onready var _frame: MarginContainer = $CenterWrap/ModalCard/PixelBox
@onready var _header_panel: PanelContainer = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel
@onready var _icon_slot: ColorRect = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel/HeaderRow/LeftGroup/IconSlot
@onready var _icon_border: ReferenceRect = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel/HeaderRow/LeftGroup/IconSlot/SlotBorder
@onready var _header_sprite: TextureRect = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel/HeaderRow/LeftGroup/IconSlot/Center/HeaderSprite
@onready var _title_label: Label = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel/HeaderRow/LeftGroup/TitleLabel
@onready var _esc_btn: Button = $CenterWrap/ModalCard/PixelBox/CardVBox/HeaderPanel/HeaderRow/EscButton
@onready var _body_scroll: ScrollContainer = $CenterWrap/ModalCard/PixelBox/CardVBox/BodyScroll
@onready var _body_pad: MarginContainer = $CenterWrap/ModalCard/PixelBox/CardVBox/BodyScroll/BodyPad


func _ready() -> void:
	visible = false
	_frame.step = 3
	_frame.set_palette(
		Color.html("#FEF08A"), Color.html("#E5A048"), Color.html("#9B5B1E"),
		Color.html("#1A182D"), Color.html("#151426"), Color.html("#100F1E"),
		Color.html("#080710"), Color(0, 0, 0, 0), 8
	)

	var hdr_sb := StyleBoxFlat.new()
	hdr_sb.bg_color = Color(33.0 / 255.0, 30.0 / 255.0, 56.0 / 255.0, 0.75)
	hdr_sb.border_color = Color.html("#2D2A4A")
	hdr_sb.border_width_bottom = 2
	hdr_sb.content_margin_left = 24
	hdr_sb.content_margin_right = 24
	hdr_sb.content_margin_top = 14
	hdr_sb.content_margin_bottom = 14
	_header_panel.add_theme_stylebox_override("panel", hdr_sb)

	_icon_slot.color = Color.html("#121120")
	_icon_border.border_color = Color.html("#47426B")
	_header_sprite.display_size = 20
	_header_sprite.fps = 5.0

	_title_label.add_theme_font_override("font", CorporateFonts.bold())
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color.html("#FEF08A"))
	_title_label.add_theme_color_override("font_shadow_color", Color.html("#0A0814"))
	_title_label.add_theme_constant_override("shadow_offset_x", 0)
	_title_label.add_theme_constant_override("shadow_offset_y", 2)

	UiStyles.style_button(
		_esc_btn,
		Color.html("#2A2644"), Color.html("#3A355E"), Color.html("#1F1C34"),
		Color.html("#94A3B8"), Color.html("#FEF08A"),
		Color.WHITE, CorporateFonts.bold(), 13
	)
	_esc_btn.pressed.connect(close_modal)
	_backdrop.gui_input.connect(_on_backdrop_gui_input)
	get_viewport().size_changed.connect(_sync_card_width)
	_sync_card_width()


func _sync_card_width() -> void:
	if _modal_card == null or _body_scroll == null or _body_pad == null:
		return
	var vp := get_viewport_rect().size
	var target_w := minf(540.0, maxf(280.0, vp.x - 32.0))
	_body_scroll.custom_minimum_size = Vector2.ZERO
	_modal_card.custom_minimum_size = Vector2(target_w, 0)
	_body_pad.custom_minimum_size = Vector2(target_w - 12.0, 0)
	var hdr_h := _header_panel.get_combined_minimum_size().y if _header_panel != null else 62.0
	var body_h := _body_pad.get_combined_minimum_size().y
	var max_h := maxf(180.0, vp.y - 40.0)
	var max_body_h := maxf(80.0, max_h - hdr_h - 14.0)
	var scroll_h := minf(body_h, max_body_h)
	_body_scroll.custom_minimum_size = Vector2(0, scroll_h)
	_modal_card.custom_minimum_size = Vector2(target_w, hdr_h + scroll_h + 12.0)
	_modal_card.size = _modal_card.custom_minimum_size


func _deferred_refit() -> void:
	_sync_card_width()
	await get_tree().process_frame
	if visible:
		_sync_card_width()


func open_modal(modal_id: String, settings: Dictionary) -> void:
	if not MODAL_META.has(modal_id):
		return
	current_modal_id = modal_id
	_current_settings = settings.duplicate()
	reduced_motion = bool(settings.get("reduced_motion", false))

	var meta: Dictionary = MODAL_META[modal_id]
	_title_label.text = meta["title"]
	_header_sprite.sprite_name = meta["sprite"]
	_header_sprite.animate = not reduced_motion

	for child in _body_pad.get_children():
		child.queue_free()
	_active_body = null

	var packed := load(meta["scene"]) as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		_active_body = inst
		if inst.has_signal("close_requested"):
			inst.close_requested.connect(close_modal)
		if modal_id == "settings" and inst.has_method("refresh_values"):
			inst.refresh_values(_current_settings)
			if inst.has_signal("setting_toggled"):
				inst.setting_toggled.connect(func(k: String, val: bool) -> void:
					setting_toggled.emit(k, val)
				)
		elif inst.has_method("set_pillar"):
			inst.set_pillar(modal_id)
		_body_pad.add_child(inst)

	_sync_card_width()
	call_deferred("_deferred_refit")
	visible = true

	if reduced_motion:
		_animating_in = false
		_modal_card.modulate.a = 1.0
		_modal_card.scale = Vector2.ONE
		_modal_card.pivot_offset = _modal_card.size * 0.5
	else:
		_animating_in = true
		_anim_accum = 0.0
		_apply_modal_anim_step(0)

	call_deferred("_focus_default_control")


func _focus_default_control() -> void:
	if _esc_btn != null and visible:
		_esc_btn.grab_focus()


func update_settings(settings: Dictionary) -> void:
	_current_settings = settings.duplicate()
	reduced_motion = bool(settings.get("reduced_motion", false))
	if current_modal_id == "settings" and _active_body != null and _active_body.has_method("refresh_values"):
		_active_body.refresh_values(_current_settings)


func close_modal() -> void:
	if not visible:
		return
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_close()
	visible = false
	current_modal_id = ""
	_header_sprite.animate = false
	closed.emit()


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_modal()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_modal()


func _process(delta: float) -> void:
	if not _animating_in or not visible:
		return
	_anim_accum += delta
	var step_idx := int(floor((_anim_accum / 0.16) * 4.0))
	if step_idx >= 4:
		_animating_in = false
		_modal_card.modulate.a = 1.0
		_modal_card.scale = Vector2.ONE
	else:
		_apply_modal_anim_step(step_idx)


func _apply_modal_anim_step(step_idx: int) -> void:
	var frac := float(step_idx) / 4.0
	_modal_card.pivot_offset = _modal_card.size * 0.5
	_modal_card.modulate.a = lerpf(0.0, 1.0, frac)
	var s := lerpf(0.97, 1.0, frac)
	_modal_card.scale = Vector2(s, s)
