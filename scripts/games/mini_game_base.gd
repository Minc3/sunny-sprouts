class_name MiniGameBase
extends Control
## Shared base class for all 8 Sunny Sprouts mini-games:
## handles 5-round star progress bar, Pip celebration hooks, confetti bursts,
## round completion banner + golden star + sticker unlock celebration!

signal request_home
signal celebrate_pip
signal nudge_pip
signal confetti_burst(pos: Vector2)
signal confetti_big

var skill_id: String = ""
var total_rounds: int = 5
var current_round: int = 0
var input_locked: bool = false

var _progress_row: HBoxContainer
var _star_dots: Array[Control] = []
var _stage_host: Control
var _done_overlay: PanelContainer
var _round_timer: Timer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_round_timer = Timer.new()
	_round_timer.one_shot = true
	_round_timer.timeout.connect(_on_round_timer_timeout)
	add_child(_round_timer)
	_build_base_layout()
	_setup_game()

func _build_base_layout() -> void:
	var vbox := VBoxContainer.new()
	add_child(vbox)
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 10)

	# Progress star dots bar
	var top_center := CenterContainer.new()
	top_center.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(top_center)

	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1, 1, 1, 0.84), Color(0.95, 0.85, 0.56), 20, 3, 4))
	top_center.add_child(pill)

	_progress_row = HBoxContainer.new()
	_progress_row.add_theme_constant_override("separation", 10)
	pill.add_child(_progress_row)

	for i in range(total_rounds):
		var dot := _StarDot.new()
		_progress_row.add_child(dot)
		_star_dots.append(dot)

	_stage_host = Control.new()
	_stage_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(_stage_host)

func _setup_game() -> void:
	pass

func _start_next_round(_with_intro: bool = false) -> void:
	pass

func _update_star_dots() -> void:
	for i in range(_star_dots.size()):
		_star_dots[i].filled = i < current_round
		_star_dots[i].queue_redraw()

func mark_round_won(voice_clips: Array[String], confetti_pos: Vector2 = Vector2.ZERO, delay_sec: float = 2.0) -> void:
	input_locked = true
	current_round += 1
	_update_star_dots()
	SfxManager.play("correct")
	celebrate_pip.emit()
	if confetti_pos != Vector2.ZERO:
		confetti_burst.emit(confetti_pos)
	else:
		confetti_burst.emit(global_position + size * 0.5)

	if not voice_clips.is_empty():
		VoiceManager.speak_sequence(voice_clips)

	_round_timer.stop()
	_round_timer.start(delay_sec)

func _on_round_timer_timeout() -> void:
	if not is_inside_tree():
		return
	if current_round >= total_rounds:
		_show_victory_banner()
	else:
		input_locked = false
		_start_next_round(false)

func mark_wrong_tap(card: Control = null) -> void:
	SfxManager.play("oops")
	nudge_pip.emit()
	if card and card.has_method("shake"):
		card.shake()
	VoiceManager.speak_random(["oops_1", "oops_2", "oops_3"])

func _show_victory_banner() -> void:
	input_locked = true
	var new_sticker := GameState.award_star(skill_id)
	SfxManager.play("fanfare")
	celebrate_pip.emit()
	confetti_big.emit()

	if new_sticker != "":
		VoiceManager.speak_sequence(["round_complete_1", "sticker_new"])
	else:
		VoiceManager.speak_random(["round_complete_1", "round_complete_2"])

	var dim := ColorRect.new()
	dim.color = Color(0.14, 0.16, 0.22, 0.36)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var cc := CenterContainer.new()
	dim.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_done_overlay = PanelContainer.new()
	_done_overlay.custom_minimum_size = Vector2(540, 340)
	_done_overlay.add_theme_stylebox_override("panel", UiTheme.make_panel(UiTheme.CREAM, UiTheme.SUN_GOLD, 34, 7, 14))
	cc.add_child(_done_overlay)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	_done_overlay.add_child(vb)

	var title := Label.new()
	title.text = "Woohoo! Golden Star!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", UiTheme.INK)
	vb.add_child(title)

	var sub := Label.new()
	if new_sticker != "":
		var sname := new_sticker.capitalize()
		for e in GameState.STICKER_CATALOG:
			if e["id"] == new_sticker:
				sname = e["name"]
				break
		sub.text = "You unlocked a new Sticker: " + sname + "!"
		sub.add_theme_color_override("font_color", UiTheme.CORAL_DARK)
	else:
		sub.text = "You have " + str(GameState.stars) + " Golden Stars!"
		sub.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 22)
	vb.add_child(sub)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 20)
	vb.add_child(btn_row)

	var play_again := Button.new()
	play_again.text = "Play Again!"
	play_again.custom_minimum_size = Vector2(200, 66)
	UiTheme.style_pill_button(play_again, UiTheme.MINT, UiTheme.MINT_DARK, Color.WHITE, 24)
	play_again.pressed.connect(func():
		SfxManager.play("tap")
		_round_timer.stop()
		dim.queue_free()
		current_round = 0
		input_locked = false
		_update_star_dots()
		_start_next_round(false)
	)
	btn_row.add_child(play_again)

	var home_btn := Button.new()
	home_btn.text = "More Games"
	home_btn.custom_minimum_size = Vector2(200, 66)
	UiTheme.style_pill_button(home_btn, UiTheme.SKY, UiTheme.SKY_DARK, Color.WHITE, 24)
	home_btn.pressed.connect(func():
		SfxManager.play("tap")
		request_home.emit()
	)
	btn_row.add_child(home_btn)

class _StarDot extends Control:
	var filled: bool = false
	func _ready() -> void:
		custom_minimum_size = Vector2(30, 30)
	func _draw() -> void:
		var col := UiTheme.SUN_GOLD if filled else Color(0.84, 0.80, 0.72)
		StorybookArt.draw_shape(self, "star", size * 0.5, 19.0, col, 0.0, not filled)
