extends Control
## Main root shell for Sunny Sprouts:
## Meadow backdrop, top navigation bar, screen router, animated Pip the Fox + speech bubble,
## and joyful confetti celebration layer.

var _backdrop: MeadowBackdrop
var _home_btn: Button
var _star_label: Label
var _sticker_btn: Button
var _repeat_btn: Button
var _parent_btn: Button
var _parent_hold_timer: float = 0.0
var _parent_holding: bool = false

var _screen_host: Control
var _current_screen: Control = null
var _pip: PipFox
var _speech_panel: PanelContainer
var _speech_label: Label
var _confetti: ConfettiOverlay

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_shell()

	GameState.stars_changed.connect(_on_stars_changed)
	GameState.settings_changed.connect(_on_settings_changed)
	VoiceManager.caption_changed.connect(_on_caption_changed)
	_on_stars_changed(GameState.stars)
	_on_settings_changed()

	# Support automated screenshot verification via CLI args `--screen=<id>` / `--screenshot=<path>`
	var start_screen := "hub"
	var screenshot_path := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screen="):
			start_screen = arg.trim_prefix("--screen=")
		elif arg.begins_with("--screenshot="):
			screenshot_path = arg.trim_prefix("--screenshot=")

	if start_screen == "hub":
		_show_hub(true)
	elif start_screen == "stickers":
		_show_stickers()
	else:
		_launch_game(start_screen)

	if screenshot_path != "":
		_take_screenshot_and_quit(screenshot_path)

func _take_screenshot_and_quit(path: String) -> void:
	for _i in range(18):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(path)
	get_tree().quit()

func _build_shell() -> void:
	_backdrop = MeadowBackdrop.new()
	add_child(_backdrop)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 12)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 6)
	margin.add_child(root_vb)

	# --- TOP BAR ---
	var top_bar := HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 58)
	top_bar.add_theme_constant_override("separation", 12)
	root_vb.add_child(top_bar)

	_home_btn = Button.new()
	_home_btn.text = "< Home"
	_home_btn.custom_minimum_size = Vector2(138, 54)
	UiTheme.style_pill_button(_home_btn, UiTheme.CORAL, UiTheme.CORAL_DARK, Color.WHITE, 21)
	_home_btn.pressed.connect(func():
		SfxManager.play("tap")
		_show_hub(false)
	)
	top_bar.add_child(_home_btn)

	# Star counter pill
	var star_pill := PanelContainer.new()
	star_pill.add_theme_stylebox_override("panel", UiTheme.make_panel(UiTheme.CREAM, UiTheme.SUN_GOLD, 26, 4, 5))
	top_bar.add_child(star_pill)

	var star_hb := HBoxContainer.new()
	star_hb.add_theme_constant_override("separation", 8)
	star_pill.add_child(star_hb)

	var star_ico := _MiniStarIcon.new()
	star_hb.add_child(star_ico)

	_star_label = Label.new()
	_star_label.text = "0 Stars"
	_star_label.add_theme_font_size_override("font_size", 22)
	_star_label.add_theme_color_override("font_color", UiTheme.INK)
	star_hb.add_child(_star_label)

	_sticker_btn = Button.new()
	_sticker_btn.text = "Stickers"
	_sticker_btn.custom_minimum_size = Vector2(152, 54)
	UiTheme.style_pill_button(_sticker_btn, UiTheme.LAVENDER, UiTheme.LAVENDER_DARK, Color.WHITE, 21)
	_sticker_btn.pressed.connect(func():
		SfxManager.play("tap")
		_show_stickers()
	)
	top_bar.add_child(_sticker_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_repeat_btn = Button.new()
	_repeat_btn.text = "Hear Again"
	_repeat_btn.custom_minimum_size = Vector2(168, 54)
	UiTheme.style_pill_button(_repeat_btn, UiTheme.SKY, UiTheme.SKY_DARK, Color.WHITE, 21)
	_repeat_btn.pressed.connect(func():
		SfxManager.play("tap")
		_pip.celebrate()
		VoiceManager.repeat_last_prompt()
	)
	top_bar.add_child(_repeat_btn)

	_parent_btn = Button.new()
	_parent_btn.text = "Parents (Hold)"
	_parent_btn.custom_minimum_size = Vector2(170, 54)
	UiTheme.style_pill_button(_parent_btn, Color(0.94, 0.90, 0.82), Color(0.76, 0.70, 0.60), UiTheme.INK_SOFT, 17)
	_parent_btn.button_down.connect(func():
		_parent_holding = true
		_parent_hold_timer = 0.0
	)
	_parent_btn.button_up.connect(func():
		_parent_holding = false
		_parent_hold_timer = 0.0
		_parent_btn.text = "Parents (Hold)"
	)
	top_bar.add_child(_parent_btn)

	# --- ACTIVE SCREEN STAGE ---
	_screen_host = Control.new()
	_screen_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(_screen_host)

	# --- BOTTOM COMPANION BAR (PIP THE FOX + SPEECH BUBBLE) ---
	var bot_bar := HBoxContainer.new()
	bot_bar.custom_minimum_size = Vector2(0, 128)
	bot_bar.add_theme_constant_override("separation", 14)
	bot_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vb.add_child(bot_bar)

	_pip = PipFox.new()
	_pip.custom_minimum_size = Vector2(138, 128)
	_pip.tapped.connect(_on_pip_tapped)
	bot_bar.add_child(_pip)

	_speech_panel = PanelContainer.new()
	_speech_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speech_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speech_panel.custom_minimum_size = Vector2(540, 76)
	_speech_panel.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1.0, 0.99, 0.95, 0.95), UiTheme.SUN_GOLD, 28, 4, 6))
	bot_bar.add_child(_speech_panel)

	_speech_label = Label.new()
	_speech_label.text = "Hi there, little explorer! Pick a game to play!"
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speech_label.add_theme_font_size_override("font_size", 23)
	_speech_label.add_theme_color_override("font_color", UiTheme.INK)
	_speech_panel.add_child(_speech_label)

	# Topmost confetti overlay
	_confetti = ConfettiOverlay.new()
	add_child(_confetti)
	_confetti.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	if _parent_holding:
		_parent_hold_timer += delta
		var pct := clampi(int((_parent_hold_timer / 1.1) * 100.0), 0, 100)
		_parent_btn.text = "Hold... %d%%" % pct
		if _parent_hold_timer >= 1.1:
			_parent_holding = false
			_parent_hold_timer = 0.0
			_parent_btn.text = "Parents (Hold)"
			SfxManager.play("tap")
			var modal := ParentCornerModal.new()
			add_child(modal)

func _clear_screen() -> void:
	if is_instance_valid(_current_screen):
		_current_screen.queue_free()
		_current_screen = null
	VoiceManager.stop_voice()

func _show_hub(is_initial: bool) -> void:
	_clear_screen()
	_home_btn.visible = false
	_sticker_btn.visible = true

	var hub := HubScreen.new()
	hub.launch_game.connect(_launch_game)
	_screen_host.add_child(hub)
	_current_screen = hub

	if is_initial and not GameState.has_welcomed:
		GameState.has_welcomed = true
		VoiceManager.speak("welcome_1", true)
	else:
		VoiceManager.speak("hub_prompt", true)

func _show_stickers() -> void:
	_clear_screen()
	_home_btn.visible = true
	_sticker_btn.visible = false

	var sb := StickerBookScreen.new()
	sb.confetti_burst.connect(func(pos: Vector2): _confetti.burst(pos, 26))
	sb.celebrate_pip.connect(func(): _pip.celebrate())
	_screen_host.add_child(sb)
	_current_screen = sb

func _launch_game(game_id: String) -> void:
	_clear_screen()
	_home_btn.visible = true
	_sticker_btn.visible = true

	var game: MiniGameBase = null
	match game_id:
		"animals": game = GameAnimals.new()
		"habitats": game = GameHabitats.new()
		"colors": game = GameColors.new()
		"counting": game = GameCounting.new()
		"numbers": game = GameNumbers.new()
		"letters": game = GameLetters.new()
		"shapes": game = GameShapes.new()
		"drawing": game = GameDrawing.new()
		"sounds": game = GameSounds.new()
		"memory": game = GameMemory.new()
		"patterns": game = GamePatterns.new()
		_:
			_show_hub(false)
			return

	game.request_home.connect(func(): _show_hub(false))
	game.celebrate_pip.connect(func(): _pip.celebrate())
	game.nudge_pip.connect(func(): _pip.nudge())
	game.confetti_burst.connect(func(pos: Vector2): _confetti.burst(pos, 32))
	game.confetti_big.connect(func(): _confetti.burst_celebration())
	_screen_host.add_child(game)
	_current_screen = game

func _on_pip_tapped() -> void:
	if _current_screen is MiniGameBase:
		VoiceManager.repeat_last_prompt()
	else:
		VoiceManager.speak_random(["pip_giggle_1", "pip_giggle_2", "pip_giggle_3"])

func _on_stars_changed(total: int) -> void:
	_star_label.text = str(total) + (" Star" if total == 1 else " Stars")

func _on_settings_changed() -> void:
	_speech_panel.visible = GameState.show_captions

func _on_caption_changed(text: String) -> void:
	if text != "":
		_speech_label.text = text

class _MiniStarIcon extends Control:
	func _ready() -> void:
		custom_minimum_size = Vector2(28, 28)
	func _draw() -> void:
		StorybookArt.draw_shape(self, "star", size * 0.5, 19.0, UiTheme.SUN_GOLD, 0.0, false)
