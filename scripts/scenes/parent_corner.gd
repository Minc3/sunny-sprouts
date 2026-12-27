class_name ParentCornerModal
extends Control
## Parent Controls & Learning Progress Drawer (opened by holding the Parents button).

signal closed

var _little_btn: Button
var _super_btn: Button
var _captions_btn: Button
var _music_btn: Button
var _sfx_btn: Button
var _progress_lbl: Label

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_refresh()

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.12, 0.14, 0.18, 0.56)
	add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 520)
	panel.add_theme_stylebox_override("panel", UiTheme.make_panel(UiTheme.CREAM, UiTheme.SKY, 32, 6, 16))
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "Parent Corner & Learning Settings"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.INK)
	vb.add_child(title)

	# Age / Difficulty Mode
	var age_lbl := Label.new()
	age_lbl.text = "Difficulty Level:"
	age_lbl.add_theme_font_size_override("font_size", 20)
	age_lbl.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	vb.add_child(age_lbl)

	var age_row := HBoxContainer.new()
	age_row.add_theme_constant_override("separation", 14)
	vb.add_child(age_row)

	_little_btn = Button.new()
	_little_btn.text = "Little Explorer (Ages 2-4)"
	_little_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_little_btn.custom_minimum_size = Vector2(0, 56)
	_little_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_age_mode("little")
		_refresh()
	)
	age_row.add_child(_little_btn)

	_super_btn = Button.new()
	_super_btn.text = "Super Learner (Ages 5-7)"
	_super_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_super_btn.custom_minimum_size = Vector2(0, 56)
	_super_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_age_mode("super")
		_refresh()
	)
	age_row.add_child(_super_btn)

	# Audio & Captions Toggles
	var tog_row := HBoxContainer.new()
	tog_row.add_theme_constant_override("separation", 12)
	vb.add_child(tog_row)

	_captions_btn = Button.new()
	_captions_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_captions_btn.custom_minimum_size = Vector2(0, 54)
	_captions_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_show_captions(not GameState.show_captions)
		_refresh()
	)
	tog_row.add_child(_captions_btn)

	_music_btn = Button.new()
	_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_music_btn.custom_minimum_size = Vector2(0, 54)
	_music_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.set_music_enabled(not GameState.music_enabled)
		_refresh()
	)
	tog_row.add_child(_music_btn)

	_sfx_btn = Button.new()
	_sfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sfx_btn.custom_minimum_size = Vector2(0, 54)
	_sfx_btn.pressed.connect(func():
		GameState.set_sfx_enabled(not GameState.sfx_enabled)
		SfxManager.play("tap")
		_refresh()
	)
	tog_row.add_child(_sfx_btn)

	# Learning Progress Summary
	var prog_box := PanelContainer.new()
	prog_box.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1, 1, 1, 0.9), Color(0.88, 0.84, 0.76), 20, 3, 2))
	vb.add_child(prog_box)

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 18)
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
	reset_btn.custom_minimum_size = Vector2(180, 56)
	UiTheme.style_pill_button(reset_btn, UiTheme.CORAL, UiTheme.CORAL_DARK, Color.WHITE, 20)
	reset_btn.pressed.connect(func():
		SfxManager.play("tap")
		GameState.reset_progress()
		_refresh()
	)
	bot.add_child(reset_btn)

	var done_btn := Button.new()
	done_btn.text = "Back to Game"
	done_btn.custom_minimum_size = Vector2(220, 56)
	UiTheme.style_pill_button(done_btn, UiTheme.MINT, UiTheme.MINT_DARK, Color.WHITE, 22)
	done_btn.pressed.connect(func():
		SfxManager.play("tap")
		closed.emit()
		queue_free()
	)
	bot.add_child(done_btn)

func _refresh() -> void:
	var is_little := GameState.age_mode == "little"
	UiTheme.style_pill_button(_little_btn, UiTheme.MINT if is_little else Color(0.86, 0.84, 0.80), UiTheme.MINT_DARK if is_little else Color(0.72, 0.70, 0.66), Color.WHITE if is_little else UiTheme.INK, 19)
	UiTheme.style_pill_button(_super_btn, UiTheme.MINT if not is_little else Color(0.86, 0.84, 0.80), UiTheme.MINT_DARK if not is_little else Color(0.72, 0.70, 0.66), Color.WHITE if not is_little else UiTheme.INK, 19)

	_captions_btn.text = "Captions: ON" if GameState.show_captions else "Captions: OFF"
	UiTheme.style_pill_button(_captions_btn, UiTheme.SKY if GameState.show_captions else Color(0.82, 0.80, 0.76), UiTheme.SKY_DARK if GameState.show_captions else Color(0.68, 0.66, 0.62), Color.WHITE if GameState.show_captions else UiTheme.INK, 18)

	_music_btn.text = "Music: ON" if GameState.music_enabled else "Music: OFF"
	UiTheme.style_pill_button(_music_btn, UiTheme.LAVENDER if GameState.music_enabled else Color(0.82, 0.80, 0.76), UiTheme.LAVENDER_DARK if GameState.music_enabled else Color(0.68, 0.66, 0.62), Color.WHITE if GameState.music_enabled else UiTheme.INK, 18)

	_sfx_btn.text = "Sounds: ON" if GameState.sfx_enabled else "Sounds: OFF"
	UiTheme.style_pill_button(_sfx_btn, UiTheme.SUN_GOLD if GameState.sfx_enabled else Color(0.82, 0.80, 0.76), UiTheme.SUN_DARK if GameState.sfx_enabled else Color(0.68, 0.66, 0.62), UiTheme.INK, 18)

	var sr := GameState.skill_rounds
	_progress_lbl.text = (
		"Golden Stars Earned: %d   |   Stickers Unlocked: %d / %d\n" % [GameState.stars, GameState.unlocked_stickers.size(), GameState.STICKER_CATALOG.size()] +
		"Animals: %d   Colors: %d   Counting: %d   Letters: %d\n" % [sr["animals"], sr["colors"], sr["counting"], sr["letters"]] +
		"Shapes: %d   Sounds: %d   Memory: %d   Patterns: %d\n" % [sr["shapes"], sr["sounds"], sr["memory"], sr["patterns"]] +
		"Voice Engine: Kokoro-82M Neural Human Voice (Offline Built-in)"
	)
