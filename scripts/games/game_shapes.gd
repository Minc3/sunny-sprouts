class_name GameShapes
extends MiniGameBase
## Mini-Game 5: Shape Workshop — Match the smiling shape to its wooden puzzle cutout!

var _puzzle_slot: _PuzzleSlot
var _choices_row: HBoxContainer
var _target_shape: Dictionary = {}
var _used_shapes: Array[String] = []

func _setup_game() -> void:
	skill_id = "shapes"
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 24)
	_stage_host.add_child(vb)

	# Warm wooden puzzle board with target silhouette cutout
	var board_c := CenterContainer.new()
	vb.add_child(board_c)

	var board := PanelContainer.new()
	board.custom_minimum_size = Vector2(360, 210)
	board.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(0.92, 0.78, 0.56), UiTheme.WOOD_DARK, 30, 6, 10))
	board_c.add_child(board)

	var slot_c := CenterContainer.new()
	board.add_child(slot_c)

	_puzzle_slot = _PuzzleSlot.new()
	slot_c.add_child(_puzzle_slot)

	# Shape pieces row
	var row_c := CenterContainer.new()
	vb.add_child(row_c)

	_choices_row = HBoxContainer.new()
	_choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_row.add_theme_constant_override("separation", 22)
	row_c.add_child(_choices_row)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _choices_row.get_children():
		c.queue_free()

	var count := GameState.get_choice_count(3, 4)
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

	_puzzle_slot.shape_key = target["id"]
	_puzzle_slot.shape_color = target["color"]
	_puzzle_slot.solved = false
	_puzzle_slot.queue_redraw()

	var choices: Array[Dictionary] = [target]
	for entry in pool:
		if choices.size() >= count:
			break
		if entry["id"] != target["id"]:
			choices.append(entry)
	choices.shuffle()

	for entry in choices:
		var card := StorybookCard.new()
		card.card_id = entry["id"]
		card.art_kind = "shape"
		card.art_key = entry["id"]
		card.label_text = entry["name"]
		card.border_color = entry["color"]
		card.custom_minimum_size = Vector2(196, 196)
		card.pressed.connect(_on_shape_pressed)
		_choices_row.add_child(card)

	var prompt := "shape_find_" + str(target["id"])
	if with_intro:
		VoiceManager.speak_sequence(["intro_shapes", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_shape_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == str(_target_shape["id"]):
		card.celebrate()
		_puzzle_slot.solved = true
		_puzzle_slot.snap_anim()
		mark_round_won(["shape_yes_" + str(_target_shape["id"])], _puzzle_slot.global_position + _puzzle_slot.size * 0.5, 2.2)
	else:
		mark_wrong_tap(card)

class _PuzzleSlot extends Control:
	var shape_key: String = "star"
	var shape_color: Color = UiTheme.SUN_GOLD
	var solved: bool = false
	var _t: float = 0.0
	var _pop: float = 1.0

	func _ready() -> void:
		custom_minimum_size = Vector2(210, 175)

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
			StorybookArt.draw_shape(self, shape_key, c, 82.0 * _pop, shape_color, _t, false)
		else:
			# Cutout wooden shadow recess
			StorybookArt.draw_shape(self, shape_key, c + Vector2(0, 4), 80.0, Color(0.45, 0.30, 0.16, 0.42), 0.0, true)
			var pulse := 0.5 + 0.5 * sin(_t * 4.0)
			draw_arc(c, 68.0, 0.0, TAU, 32, Color(1.0, 0.96, 0.72, 0.30 + 0.25 * pulse), 4.0, true)
