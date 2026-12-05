extends VBoxContainer
## Play modal body: Continue Career vs New Company slot selection & launch feedback.

signal close_requested

var _selected_slot: String = "continue"

@onready var _continue_card: Button = $SlotsGrid/ContinueCard
@onready var _continue_title: Label = $SlotsGrid/ContinueCard/Pad/VBox/Title
@onready var _continue_sub: Label = $SlotsGrid/ContinueCard/Pad/VBox/Sub
@onready var _continue_meta: Label = $SlotsGrid/ContinueCard/Pad/VBox/Meta

@onready var _new_card: Button = $SlotsGrid/NewCard
@onready var _new_title: Label = $SlotsGrid/NewCard/Pad/VBox/Title
@onready var _new_sub: Label = $SlotsGrid/NewCard/Pad/VBox/Sub
@onready var _new_meta: Label = $SlotsGrid/NewCard/Pad/VBox/Meta

@onready var _feedback_box: PanelContainer = $FeedbackBox
@onready var _feedback_label: Label = $FeedbackBox/FeedbackLabel
@onready var _back_btn: Button = $ActionsRow/BackButton
@onready var _launch_btn: Button = $ActionsRow/LaunchButton


func _ready() -> void:
	var f_med := CorporateFonts.medium()
	var f_semi := CorporateFonts.semibold()
	var f_bold := CorporateFonts.bold()
	var f_extra := CorporateFonts.extrabold()

	for lbl in [_continue_title, _new_title]:
		lbl.add_theme_font_override("font", f_bold)
		lbl.add_theme_font_size_override("font_size", 14)
	for lbl in [_continue_sub, _new_sub]:
		lbl.add_theme_font_override("font", f_med)
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color.html("#C6CBE3"))
	for lbl in [_continue_meta, _new_meta]:
		lbl.add_theme_font_override("font", f_med)
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color.html("#94A3B8"))

	_feedback_box.add_theme_stylebox_override("panel", UiStyles.make_flat(Color.html("#1D2B24"), Color.html("#4ADE80"), 2, 14, 10))
	_feedback_label.add_theme_font_override("font", f_med)
	_feedback_label.add_theme_font_size_override("font_size", 13)
	_feedback_label.add_theme_color_override("font_color", Color.html("#BBF7D0"))
	_feedback_box.visible = false

	UiStyles.style_button(
		_back_btn,
		Color.html("#1D1B30"), Color.html("#2A2745"), Color.html("#141222"),
		Color.html("#64748B"), Color.html("#94A3B8"),
		Color.WHITE, f_semi, 13
	)
	UiStyles.style_button(
		_launch_btn,
		Color.html("#F5A81B"), Color.html("#FDE047"), Color.html("#D97706"),
		Color.html("#FEF08A"), Color.html("#FFFDE7"),
		Color.html("#1E130A"), f_extra, 14
	)

	_continue_card.pressed.connect(_on_select_slot.bind("continue"))
	_new_card.pressed.connect(_on_select_slot.bind("new"))
	_back_btn.pressed.connect(_on_back_pressed)
	_launch_btn.pressed.connect(_on_launch_pressed)

	reset_state()


func reset_state() -> void:
	_selected_slot = "continue"
	if is_node_ready():
		_feedback_box.visible = false
		_refresh_cards()


func _on_select_slot(slot: String) -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_click()
	_selected_slot = slot
	_feedback_box.visible = false
	_refresh_cards()


func _refresh_cards() -> void:
	_apply_card_style(_continue_card, _selected_slot == "continue")
	_apply_card_style(_new_card, _selected_slot == "new")
	_continue_title.add_theme_color_override("font_color", Color.html("#FEF08A"))
	_new_title.add_theme_color_override("font_color", Color.WHITE)
	_launch_btn.text = "Load Office" if _selected_slot == "continue" else "Launch Venture"


func _apply_card_style(btn: Button, selected: bool) -> void:
	var bg := Color.html("#282446") if selected else Color.html("#171628")
	var border := Color.html("#FACC15") if selected else Color.html("#383459")
	var hover_border := Color.html("#FACC15") if selected else Color.html("#7B76A8")
	var n := UiStyles.make_flat(bg, border, 2, 0, 0)
	var h := UiStyles.make_flat(bg, hover_border, 2, 0, 0)
	var f := UiStyles.make_flat(bg, Color.html("#FEF08A"), 2, 0, 0)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", f)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _on_back_pressed() -> void:
	close_requested.emit()


func _on_launch_pressed() -> void:
	var audio := get_tree().get_first_node_in_group("audio_manager")
	if audio != null:
		audio.play_start()
	_feedback_label.text = (
		"Loaded Founders HQ (Year 3, Q2). Ready in the executive suite."
		if _selected_slot == "continue"
		else "Incorporated new venture with $250,000 seed capital."
	)
	_feedback_box.visible = true
