class_name GameColors
extends MiniGameBase
## Mini-Game 2: Rainbow Paint — Tap the illustrated object matching Pip's color!
## Multiple distinct illustrated items/animals/shapes per color so kids truly learn colors!
## Easy: 3 items with colored frames. Medium: 4 items with neutral frames. Hard: 6 items, neutral frames & no labels.

const COLOR_VARIANTS := {
	"red": [
		{"kind": "item", "key": "strawberry", "name": "Strawberry"},
		{"kind": "item", "key": "apple", "name": "Apple"},
		{"kind": "shape", "key": "heart", "name": "Heart", "shape_col": Color(0.93, 0.25, 0.25)},
	],
	"orange": [
		{"kind": "item", "key": "pumpkin", "name": "Pumpkin"},
		{"kind": "animal", "key": "tiger", "name": "Tiger"},
		{"kind": "animal", "key": "fox", "name": "Fox"},
		{"kind": "item", "key": "butterfly", "name": "Butterfly"},
	],
	"yellow": [
		{"kind": "item", "key": "banana", "name": "Banana"},
		{"kind": "animal", "key": "duck", "name": "Duck"},
		{"kind": "animal", "key": "bee", "name": "Bee"},
		{"kind": "animal", "key": "giraffe", "name": "Giraffe"},
		{"kind": "item", "key": "star_item", "name": "Star"},
	],
	"green": [
		{"kind": "item", "key": "leaf", "name": "Leaf"},
		{"kind": "animal", "key": "frog", "name": "Frog"},
		{"kind": "animal", "key": "turtle", "name": "Turtle"},
		{"kind": "shape", "key": "triangle", "name": "Triangle", "shape_col": Color(0.28, 0.74, 0.36)},
	],
	"blue": [
		{"kind": "item", "key": "blueberry", "name": "Blueberry"},
		{"kind": "animal", "key": "whale", "name": "Whale"},
		{"kind": "item", "key": "fish", "name": "Fish"},
	],
	"purple": [
		{"kind": "item", "key": "grapes", "name": "Grapes"},
		{"kind": "shape", "key": "diamond", "name": "Diamond", "shape_col": Color(0.60, 0.34, 0.88)},
	],
	"pink": [
		{"kind": "item", "key": "flower", "name": "Flower"},
		{"kind": "animal", "key": "pig", "name": "Pig"},
	],
	"brown": [
		{"kind": "item", "key": "teddy", "name": "Teddy Bear"},
		{"kind": "animal", "key": "owl", "name": "Owl"},
		{"kind": "animal", "key": "monkey", "name": "Monkey"},
	],
}

var _swatch_panel: PanelContainer
var _swatch_dot: ColorRect
var _swatch_label: Label
var _grid: GridContainer
var _target_color: Dictionary = {}
var _used_colors: Array[String] = []

func _setup_game() -> void:
	skill_id = "colors"
	var vb := VBoxContainer.new()
	_stage_host.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)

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
	_grid.add_theme_constant_override("h_separation", 20)
	_grid.add_theme_constant_override("v_separation", 16)
	grid_c.add_child(_grid)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _grid.get_children():
		c.queue_free()

	var diff := GameState.get_game_difficulty(skill_id)
	var count := GameState.get_choice_count_for(skill_id, 3, 4, 6)
	_grid.columns = 4 if count == 4 else 3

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

	var card_size := Vector2(240, 210) if count <= 3 else (Vector2(210, 195) if count == 4 else Vector2(205, 160))
	for entry in choices:
		var cid := str(entry["id"])
		var variants: Array = COLOR_VARIANTS.get(cid, [{"kind": "item", "key": entry["item"], "name": entry["item_name"]}])
		var pick: Dictionary = variants[randi() % variants.size()]

		var card := StorybookCard.new()
		card.card_id = cid
		card.art_kind = str(pick["kind"])
		card.art_key = str(pick["key"])
		if pick.has("shape_col"):
			card.shape_color_override = pick["shape_col"]
		card.label_text = str(pick["name"]) if diff != "hard" else ""
		# Easy gives helpful color frames; Medium & Hard use neutral frames so kids judge the actual object color!
		if diff == "easy":
			card.badge_color = entry["color"]
			card.border_color = entry["color"]
		else:
			card.badge_color = Color.TRANSPARENT
			card.border_color = Color(0.88, 0.82, 0.72)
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
		card.dance()
		mark_round_won(["color_yes_" + str(_target_color["id"])], card.global_position + card.size * 0.5, 1.3)
	else:
		mark_wrong_tap(card)
