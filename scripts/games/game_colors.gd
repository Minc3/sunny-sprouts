class_name GameColors
extends MiniGameBase
## Mini-Game 2: Rainbow Paint — Tap the illustrated object matching Pip's color!

var _swatch_panel: PanelContainer
var _swatch_dot: ColorRect
var _swatch_label: Label
var _grid: GridContainer
var _target_color: Dictionary = {}
var _used_colors: Array[String] = []

func _setup_game() -> void:
	skill_id = "colors"
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)
	_stage_host.add_child(vb)

	# Paint swatch banner
	var top_c := CenterContainer.new()
	vb.add_child(top_c)

	_swatch_panel = PanelContainer.new()
	_swatch_panel.add_theme_stylebox_override("panel", UiTheme.make_panel(UiTheme.CREAM, Color(0.90, 0.84, 0.72), 26, 4, 6))
	top_c.add_child(_swatch_panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	_swatch_panel.add_child(hb)

	_swatch_dot = ColorRect.new()
	_swatch_dot.custom_minimum_size = Vector2(36, 36)
	hb.add_child(_swatch_dot)

	_swatch_label = Label.new()
	_swatch_label.add_theme_font_size_override("font_size", 28)
	_swatch_label.add_theme_color_override("font_color", UiTheme.INK)
	hb.add_child(_swatch_label)

	var grid_c := CenterContainer.new()
	vb.add_child(grid_c)

	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 18)
	grid_c.add_child(_grid)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _grid.get_children():
		c.queue_free()

	var count := GameState.get_choice_count(3, 6)
	_grid.columns = 3

	var pool := StorybookArt.COLOR_DATA.duplicate()
	pool.shuffle()

	var target: Dictionary = {}
	for entry in pool:
		if not _used_colors.has(entry["id"]):
			target = entry
			break
	if target.is_empty():
		_used_colors.clear()
		target = pool[0]
	_used_colors.append(target["id"])
	_target_color = target

	_swatch_dot.color = target["color"]
	_swatch_label.text = "Find: " + str(target["name"])

	var choices: Array[Dictionary] = [target]
	for entry in pool:
		if choices.size() >= count:
			break
		if entry["id"] != target["id"]:
			choices.append(entry)
	choices.shuffle()

	var card_size := Vector2(240, 210) if count <= 3 else Vector2(210, 165)
	for entry in choices:
		var card := StorybookCard.new()
		card.card_id = entry["id"]
		card.art_kind = "item"
		card.art_key = entry["item"]
		card.label_text = entry["item_name"]
		card.badge_color = entry["color"]
		card.border_color = entry["color"]
		card.custom_minimum_size = card_size
		card.pressed.connect(_on_card_pressed)
		_grid.add_child(card)

	var prompt := "color_find_" + str(target["id"])
	if with_intro:
		VoiceManager.speak_sequence(["intro_colors", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_card_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == str(_target_color["id"]):
		card.celebrate()
		mark_round_won(["color_yes_" + str(_target_color["id"])], card.global_position + card.size * 0.5, 2.1)
	else:
		mark_wrong_tap(card)
