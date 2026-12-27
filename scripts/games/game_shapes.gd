class_name GameShapes
extends MiniGameBase
## Mini-Game 5: Shape Workshop — Match the smiling shape to its wooden puzzle cutout!
## Easy: 3 shapes with signature colors.
## Medium: 4 shapes with randomized colors (match by shape, not color!).
## Hard: 6 shapes with randomized colors & no labels!

const RANDOM_SHAPE_COLORS := [
	Color(0.98, 0.44, 0.36),
	Color(0.28, 0.66, 0.96),
	Color(0.32, 0.78, 0.46),
	Color(1.0, 0.78, 0.18),
	Color(0.96, 0.40, 0.66),
	Color(0.64, 0.42, 0.94),
]

var _puzzle_slot: _PuzzleSlot
var _choices_grid: GridContainer
var _target_shape: Dictionary = {}
var _target_render_color: Color = UiTheme.SUN_GOLD
var _used_shapes: Array[String] = []

func _setup_game() -> void:
	skill_id = "shapes"
	var vb := VBoxContainer.new()
	_stage_host.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)

	var board_c := CenterContainer.new()
	vb.add_child(board_c)

	var board := PanelContainer.new()
	board.custom_minimum_size = Vector2(340, 185)
	board.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(0.92, 0.78, 0.56), UiTheme.WOOD_DARK, 30, 6, 10))
	board_c.add_child(board)

	var slot_c := CenterContainer.new()
	board.add_child(slot_c)

	_puzzle_slot = _PuzzleSlot.new()
	slot_c.add_child(_puzzle_slot)

	var row_c := CenterContainer.new()
	vb.add_child(row_c)

	_choices_grid = GridContainer.new()
	_choices_grid.add_theme_constant_override("h_separation", 18)
	_choices_grid.add_theme_constant_override("v_separation", 14)
	row_c.add_child(_choices_grid)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _choices_grid.get_children():
		c.queue_free()

	var diff := GameState.get_game_difficulty(skill_id)
	var count := GameState.get_choice_count_for(skill_id, 3, 4, 6)
	_choices_grid.columns = 4 if count == 4 else 3

	var pool := StorybookArt.SHAPE_DATA.duplicate()
	pool.shuffle()

	var target: Dictionary = {}
	for entry in pool:
		if not _used_shapes.has(entry["id"]):
			target = entry
			break
	if target.is_empty():
		_used_shapes.clear()
		target = pool[0]
	_used_shapes.append(target["id"])
	_target_shape = target

	var choices: Array[Dictionary] = [target]
	for entry in pool:
		if choices.size() >= count:
			break
		if entry["id"] != target["id"]:
			choices.append(entry)
	choices.shuffle()

	var shuffled_cols := RANDOM_SHAPE_COLORS.duplicate()
	shuffled_cols.shuffle()

	var card_sz := Vector2(196, 186) if count <= 4 else Vector2(185, 118)
	_target_render_color = target["color"]

	for i in range(choices.size()):
		var entry := choices[i]
		var card := StorybookCard.new()
		card.card_id = entry["id"]
		card.art_kind = "shape"
		card.art_key = entry["id"]
		card.label_text = entry["name"] if diff != "hard" else ""
		var col: Color = entry["color"] if diff == "easy" else shuffled_cols[i % shuffled_cols.size()]
		card.shape_color_override = col
		card.border_color = col if diff == "easy" else Color(0.86, 0.80, 0.70)
		if entry["id"] == target["id"]:
			_target_render_color = col
		card.custom_minimum_size = card_sz
		card.pressed.connect(_on_shape_pressed)
		_choices_grid.add_child(card)

	_puzzle_slot.shape_key = target["id"]
	_puzzle_slot.shape_color = _target_render_color
	_puzzle_slot.solved = false
	_puzzle_slot.queue_redraw()

	var prompt := "shape_find_" + str(target["id"])
	if with_intro:
		VoiceManager.speak_sequence(["intro_shapes", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_shape_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == str(_target_shape["id"]):
		card.dance()
		_puzzle_slot.solved = true
		_puzzle_slot.snap_anim()
		mark_round_won(["shape_yes_" + str(_target_shape["id"])], _puzzle_slot.global_position + _puzzle_slot.size * 0.5, 1.3)
	else:
		mark_wrong_tap(card)

class _PuzzleSlot extends Control:
	var shape_key: String = "star"
	var shape_color: Color = UiTheme.SUN_GOLD
	var solved: bool = false
	var _t: float = 0.0
	var _pop: float = 1.0

	func _ready() -> void:
		custom_minimum_size = Vector2(200, 155)

	func snap_anim() -> void:
		_pop = 1.25
		var tw := create_tween()
		tw.tween_property(self, "_pop", 1.0, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		if solved:
			StorybookArt.draw_shape(self, shape_key, c, 74.0 * _pop, shape_color, _t, false)
		else:
			StorybookArt.draw_shape(self, shape_key, c + Vector2(0, 4), 72.0, Color(0.45, 0.30, 0.16, 0.42), 0.0, true)
			var pulse := 0.5 + 0.5 * sin(_t * 4.0)
			draw_arc(c, 62.0, 0.0, TAU, 32, Color(1.0, 0.96, 0.72, 0.30 + 0.25 * pulse), 4.0, true)
