class_name ParentCornerModal
extends Control
## Parent Controls & Per-Game Difficulty Settings (opened by holding Parents).

signal closed

var _easy_btn: Button
var _med_btn: Button
var _hard_btn: Button
var _captions_btn: Button
var _music_btn: Button
var _sfx_btn: Button
var _game_diff_btns: Dictionary = {}
var _progress_lbl: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.12, 0.14, 0.18, 0.56)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var cc := CenterContainer.new()
	dim.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 580)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel(UiTheme.CREAM, UiTheme.SKY, 32, 6, 16))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "Parent Corner & Per-Game Difficulty"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", UiTheme.INK)
	vb.add_child(title)

	# Global Difficulty Presets
	var age_row := HBoxContainer.new()
	age_row.add_theme_constant_override("separation", 10)
	vb.add_child(age_row)

	_easy_btn = Button.new()
	_easy_btn.text = "All Easy (Ages 2-4)"
	_easy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_easy_btn.custom_minimum_size = Vector2(0, 48)
	_easy_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_age_mode("easy")
		_refresh()
	)
	age_row.add_child(_easy_btn)

	_med_btn = Button.new()
	_med_btn.text = "All Medium (Ages 4-6)"
	_med_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_med_btn.custom_minimum_size = Vector2(0, 48)
	_med_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_age_mode("medium")
		_refresh()
	)
	age_row.add_child(_med_btn)

	_hard_btn = Button.new()
	_hard_btn.text = "All Hard (Ages 6-8)"
	_hard_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hard_btn.custom_minimum_size = Vector2(0, 48)
	_hard_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_age_mode("hard")
		_refresh()
	)
	age_row.add_child(_hard_btn)

	# Per-game difficulty customization grid
	var per_lbl := Label.new()
	per_lbl.text = "Customize Each Mini-Game (tap any game to change its level):"
	per_lbl.add_theme_font_size_override("font_size", 17)
	per_lbl.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	vb.add_child(per_lbl)

	var per_grid := GridContainer.new()
	per_grid.columns = 4
	per_grid.add_theme_constant_override("h_separation", 8)
	per_grid.add_theme_constant_override("v_separation", 8)
	vb.add_child(per_grid)

	for gid in ["animals", "habitats", "colors", "counting", "numbers", "letters", "shapes", "drawing", "sounds", "memory", "patterns"]:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(func():
			SfxManager.play("tap")
			GameState.cycle_game_difficulty(gid)
			_refresh()
		)
		per_grid.add_child(b)
		_game_diff_btns[gid] = b

	# Audio & Captions Toggles
	var tog_row := HBoxContainer.new()
	tog_row.add_theme_constant_override("separation", 10)
	vb.add_child(tog_row)

	_captions_btn = Button.new()
	_captions_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_captions_btn.custom_minimum_size = Vector2(0, 48)
	_captions_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_show_captions(not GameState.show_captions)
		_refresh()
	)
	tog_row.add_child(_captions_btn)

	_music_btn = Button.new()
	_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_music_btn.custom_minimum_size = Vector2(0, 48)
	_music_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_music_enabled(not GameState.music_enabled)
		_refresh()
	)
	tog_row.add_child(_music_btn)

	_sfx_btn = Button.new()
	_sfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sfx_btn.custom_minimum_size = Vector2(0, 48)
	_sfx_btn.pressed.connect(func():
		GameState.set_sfx_enabled(not GameState.sfx_enabled)
		SfxManager.play("tap")
		_refresh()
	)
	tog_row.add_child(_sfx_btn)

	# Progress Summary
	var prog_box := PanelContainer.new()
	prog_box.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1, 1, 1, 0.9), Color(0.88, 0.84, 0.76), 18, 3, 2))
	vb.add_child(prog_box)

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 16)
	_progress_lbl.add_theme_color_override("font_color", UiTheme.INK)
	_progress_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prog_box.add_child(_progress_lbl)

	# Bottom buttons
	var bot := HBoxContainer.new()
	bot.alignment = BoxContainer.ALIGNMENT_CENTER
	bot.add_theme_constant_override("separation", 18)
	vb.add_child(bot)

	var reset_btn := Button.new()
	reset_btn.text = "Reset Stars"
	reset_btn.custom_minimum_size = Vector2(180, 52)
	UiTheme.style_pill_button(reset_btn, UiTheme.CORAL, UiTheme.CORAL_DARK, Color.WHITE, 19)
	reset_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.reset_progress()
		_refresh()
	)
	bot.add_child(reset_btn)

	var done_btn := Button.new()
	done_btn.text = "Back to Game"
	done_btn.custom_minimum_size = Vector2(220, 52)
	UiTheme.style_pill_button(done_btn, UiTheme.MINT, UiTheme.MINT_DARK, Color.WHITE, 21)
	done_btn.pressed.connect(func():
		SfxManager.play("tap")
		closed.emit()
		queue_free()
	)
	bot.add_child(done_btn)

func _refresh() -> void:
	var no_overrides := GameState.game_difficulties.is_empty()
	var is_e := no_overrides and GameState.age_mode == "easy"
	var is_m := no_overrides and GameState.age_mode == "medium"
	var is_h := no_overrides and GameState.age_mode == "hard"
	UiTheme.style_pill_button(_easy_btn, UiTheme.MINT if is_e else Color(0.88, 0.86, 0.82), UiTheme.MINT_DARK if is_e else Color(0.74, 0.72, 0.68), Color.WHITE if is_e else UiTheme.INK, 16, 18)
	UiTheme.style_pill_button(_med_btn, UiTheme.SUN_GOLD if is_m else Color(0.88, 0.86, 0.82), UiTheme.SUN_DARK if is_m else Color(0.74, 0.72, 0.68), UiTheme.INK, 16, 18)
	UiTheme.style_pill_button(_hard_btn, UiTheme.CORAL if is_h else Color(0.88, 0.86, 0.82), UiTheme.CORAL_DARK if is_h else Color(0.74, 0.72, 0.68), Color.WHITE if is_h else UiTheme.INK, 16, 18)

	var short_names := {
		"animals": "Animals", "habitats": "Homes", "colors": "Colors", "counting": "Counting",
		"numbers": "Numbers", "letters": "Letters", "shapes": "Shapes", "drawing": "Drawing",
		"sounds": "Sounds", "memory": "Memory", "patterns": "Patterns",
	}
	for gid in _game_diff_btns.keys():
		var btn: Button = _game_diff_btns[gid]
		var d := GameState.get_game_difficulty(gid)
		btn.text = "%s: %s" % [short_names[gid], d.capitalize()]
		match d:
			"easy": UiTheme.style_pill_button(btn, UiTheme.MINT, UiTheme.MINT_DARK, Color.WHITE, 13, 15)
			"medium": UiTheme.style_pill_button(btn, UiTheme.SUN_GOLD, UiTheme.SUN_DARK, UiTheme.INK, 13, 15)
			"hard": UiTheme.style_pill_button(btn, UiTheme.CORAL, UiTheme.CORAL_DARK, Color.WHITE, 13, 15)

	_captions_btn.text = "Captions: ON" if GameState.show_captions else "Captions: OFF"
	UiTheme.style_pill_button(_captions_btn, UiTheme.SKY if GameState.show_captions else Color(0.84, 0.82, 0.78), UiTheme.SKY_DARK if GameState.show_captions else Color(0.70, 0.68, 0.64), Color.WHITE if GameState.show_captions else UiTheme.INK, 16, 18)

	_music_btn.text = "Music: ON" if GameState.music_enabled else "Music: OFF"
	UiTheme.style_pill_button(_music_btn, UiTheme.LAVENDER if GameState.music_enabled else Color(0.84, 0.82, 0.78), UiTheme.LAVENDER_DARK if GameState.music_enabled else Color(0.70, 0.68, 0.64), Color.WHITE if GameState.music_enabled else UiTheme.INK, 16, 18)

	_sfx_btn.text = "Sounds: ON" if GameState.sfx_enabled else "Sounds: OFF"
	UiTheme.style_pill_button(_sfx_btn, UiTheme.SUN_GOLD if GameState.sfx_enabled else Color(0.84, 0.82, 0.78), UiTheme.SUN_DARK if GameState.sfx_enabled else Color(0.70, 0.68, 0.64), UiTheme.INK, 16, 18)

	var sr := GameState.skill_rounds
	_progress_lbl.text = (
		"Golden Stars: %d   |   Stickers Unlocked: %d / %d\n" % [GameState.stars, GameState.unlocked_stickers.size(), GameState.STICKER_CATALOG.size()] +
		"Animals: %d  Homes: %d  Colors: %d  Counting: %d  Numbers: %d  Letters: %d\n" % [sr["animals"], sr["habitats"], sr["colors"], sr["counting"], sr["numbers"], sr["letters"]] +
		"Shapes: %d  Drawing: %d  Sounds: %d  Memory: %d  Patterns: %d" % [sr["shapes"], sr["drawing"], sr["sounds"], sr["memory"], sr["patterns"]]
	)
