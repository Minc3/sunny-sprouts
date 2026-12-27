class_name GamePatterns
extends MiniGameBase
## Mini-Game 8: Pattern Train — A cheerful chugging wooden train carries items in
## an ABAB or AABB pattern! Pick what goes in the mystery caboose to send it chugging!

const TRAIN_ITEMS: Array[Dictionary] = [
	{"kind": "item", "key": "apple", "name": "Apple"},
	{"kind": "item", "key": "banana", "name": "Banana"},
	{"kind": "item", "key": "strawberry", "name": "Strawberry"},
	{"kind": "shape", "key": "star", "name": "Star"},
	{"kind": "shape", "key": "heart", "name": "Heart"},
	{"kind": "item", "key": "flower", "name": "Flower"},
	{"kind": "item", "key": "butterfly", "name": "Butterfly"},
	{"kind": "item", "key": "fish", "name": "Fish"},
]

var _train: _PatternTrainView
var _choices_row: HBoxContainer
var _answer_item: Dictionary = {}

func _setup_game() -> void:
	skill_id = "patterns"
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 20)
	_stage_host.add_child(vb)

	var train_c := CenterContainer.new()
	vb.add_child(train_c)

	_train = _PatternTrainView.new()
	train_c.add_child(_train)

	var row_c := CenterContainer.new()
	vb.add_child(row_c)

	_choices_row = HBoxContainer.new()
	_choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_row.add_theme_constant_override("separation", 24)
	row_c.add_child(_choices_row)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _choices_row.get_children():
		c.queue_free()

	var pool := TRAIN_ITEMS.duplicate()
	pool.shuffle()
	var item_a: Dictionary = pool[0]
	var item_b: Dictionary = pool[1]
	var item_c: Dictionary = pool[2]

	# Little Explorer: ABAB? (-> A); Super Learner mixes ABAB? and AABB? (-> A or B)
	var seq: Array[Dictionary] = []
	if GameState.age_mode == "little" or current_round % 2 == 0:
		seq = [item_a, item_b, item_a, item_b]
		_answer_item = item_a
	else:
		seq = [item_a, item_a, item_b, item_b]
		_answer_item = item_a

	_train.set_sequence(seq)

	var choices: Array[Dictionary] = [item_a, item_b, item_c]
	if GameState.age_mode == "super":
		choices.append(pool[3])
	choices.shuffle()

	for entry in choices:
		var card := StorybookCard.new()
		card.card_id = str(entry["key"])
		card.art_kind = str(entry["kind"])
		card.art_key = str(entry["key"])
		card.label_text = str(entry["name"])
		card.custom_minimum_size = Vector2(180, 175)
		card.pressed.connect(_on_choice_pressed)
		_choices_row.add_child(card)

	if with_intro:
		VoiceManager.speak_sequence(["intro_patterns", "pattern_ask"], "pattern_ask")
	else:
		VoiceManager.speak("pattern_ask", true)

func _on_choice_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == str(_answer_item["key"]):
		card.celebrate()
		_train.solve_and_depart(_answer_item)
		SfxManager.play("train")
		mark_round_won(["pattern_yay"], _train.global_position + Vector2(_train.size.x * 0.78, _train.size.y * 0.45), 2.6)
	else:
		mark_wrong_tap(card)

class _PatternTrainView extends Control:
	var sequence: Array[Dictionary] = []
	var solved_item: Dictionary = {}
	var _t: float = 0.0
	var _offset_x: float = 0.0
	var _wheel_rot: float = 0.0
	var _car_sb: StyleBoxFlat

	func _ready() -> void:
		custom_minimum_size = Vector2(960, 220)
		_car_sb = StyleBoxFlat.new()
		_car_sb.set_border_width_all(5)
		_car_sb.set_corner_radius_all(18)

	func set_sequence(seq: Array[Dictionary]) -> void:
		sequence = seq
		solved_item = {}
		_offset_x = -260.0
		var tw := create_tween()
		tw.tween_property(self, "_offset_x", 0.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func solve_and_depart(ans: Dictionary) -> void:
		solved_item = ans
		var tw := create_tween()
		tw.tween_interval(0.75)
		tw.tween_property(self, "_offset_x", 320.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	func _process(delta: float) -> void:
		_t += delta
		_wheel_rot += delta * (6.0 if absf(_offset_x) > 1.0 else 1.2)
		queue_redraw()

	func _draw() -> void:
		var track_y := size.y - 26.0
		# Wooden railway track
		draw_line(Vector2(20, track_y), Vector2(size.x - 20, track_y), UiTheme.WOOD_DARK, 8.0)
		for i in range(26):
			var tx := 34.0 + float(i) * 36.0
			draw_rect(Rect2(tx, track_y - 3.0, 12.0, 14.0), UiTheme.WOOD)

		var base_x := 40.0 + _offset_x
		var car_y := track_y - 118.0

		# Cheerful red steam locomotive on the left
		var loco_x := base_x
		# Puffing white steam clouds
		for p in range(3):
			var age := fmod(_t * 0.9 + float(p) * 0.33, 1.0)
			var sx := loco_x + 30.0 - age * 45.0
			var sy := car_y - 32.0 - age * 55.0
			draw_circle(Vector2(sx, sy), 12.0 + age * 16.0, Color(1, 1, 1, (1.0 - age) * 0.8))

		# Chimney + boiler + cab
		draw_rect(Rect2(loco_x + 18, car_y - 24, 26, 38), Color(0.24, 0.24, 0.28))
		draw_rect(Rect2(loco_x + 10, car_y + 12, 74, 68), UiTheme.CORAL)
		draw_rect(Rect2(loco_x + 76, car_y - 16, 62, 96), UiTheme.CORAL_DARK)
		draw_rect(Rect2(loco_x + 88, car_y - 2, 38, 32), Color(0.84, 0.96, 1.0))
		draw_rect(Rect2(loco_x + 70, car_y - 24, 74, 12), UiTheme.SUN_GOLD)
		# Wheels
		for wx in [loco_x + 32.0, loco_x + 106.0]:
			draw_circle(Vector2(wx, track_y - 18.0), 22.0, Color(0.24, 0.24, 0.28))
			draw_circle(Vector2(wx, track_y - 18.0), 10.0, UiTheme.SUN_GOLD)

		# 5 pattern cars (4 shown + 1 mystery caboose!)
		var car_cols := [UiTheme.SKY, UiTheme.MINT, UiTheme.LAVENDER, UiTheme.PINK, UiTheme.SUN_GOLD]
		for i in range(5):
			var cx := base_x + 158.0 + float(i) * 144.0
			# Coupler link
			draw_line(Vector2(cx - 16.0, car_y + 72.0), Vector2(cx + 4.0, car_y + 72.0), Color(0.24, 0.24, 0.28), 6.0)
			var is_mystery := (i == 4)
			var col: Color = car_cols[i % car_cols.size()]
			_car_sb.bg_color = UiTheme.CREAM if is_mystery and solved_item.is_empty() else col.lightened(0.45)
			_car_sb.border_color = UiTheme.SUN_DARK if is_mystery else col
			draw_style_box(_car_sb, Rect2(cx, car_y - 6.0, 128.0, 96.0))

			# Car base bar & wheels
			draw_rect(Rect2(cx - 4.0, car_y + 84.0, 136.0, 12.0), col.darkened(0.2))
			for wx in [cx + 28.0, cx + 100.0]:
				draw_circle(Vector2(wx, track_y - 16.0), 18.0, Color(0.24, 0.24, 0.28))
				draw_circle(Vector2(wx, track_y - 16.0), 8.0, UiTheme.CREAM)

			var item_c := Vector2(cx + 64.0, car_y + 42.0)
			if i < sequence.size():
				var it: Dictionary = sequence[i]
				StorybookArt.draw_illustration(self, str(it["kind"]), str(it["key"]), item_c, 36.0, _t, false, float(i))
			elif not solved_item.is_empty():
				StorybookArt.draw_illustration(self, str(solved_item["kind"]), str(solved_item["key"]), item_c, 38.0, _t, false, 4.0)
			else:
				var pulse := 1.0 + 0.1 * sin(_t * 5.0)
				var font := ThemeDB.fallback_font
				var fsz := int(48.0 * pulse)
				var ts := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
				draw_string(font, item_c + Vector2(-ts.x * 0.5, ts.y * 0.32), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, UiTheme.CORAL_DARK)
