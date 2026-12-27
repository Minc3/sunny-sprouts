class_name GameCounting
extends MiniGameBase
## Mini-Game 3: Counting Garden — Tap each glowing garden item to count aloud
## with Pip (1 to 10), then tap the matching bouncy number bubble!
## Easy: 1-5 items (3 numbers). Medium: 2-8 items (4 numbers). Hard: 4-10 items (5 numbers).

const GARDEN_ITEMS: Array[String] = ["apple", "butterfly", "fish", "star_item", "flower"]
const SCALE_SEMITONES: Array[int] = [0, 2, 4, 5, 7, 9, 11, 12, 14, 16]

var _items_grid: GridContainer
var _numbers_box: HBoxContainer
var _counter_label: Label
var _target_count: int = 3
var _last_target: int = -1
var _counted_so_far: int = 0
var _item_buttons: Array[StorybookCard] = []

func _setup_game() -> void:
	skill_id = "counting"
	var vb := VBoxContainer.new()
	_stage_host.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)

	var tray_c := CenterContainer.new()
	vb.add_child(tray_c)

	var tray := PanelContainer.new()
	tray.custom_minimum_size = Vector2(880, 232)
	tray.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(0.96, 1.0, 0.92, 0.92), UiTheme.MINT, 30, 5, 8))
	tray_c.add_child(tray)

	var tray_vb := VBoxContainer.new()
	tray_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_vb.add_theme_constant_override("separation", 8)
	tray.add_child(tray_vb)

	_counter_label = Label.new()
	_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_counter_label.add_theme_font_size_override("font_size", 24)
	_counter_label.add_theme_color_override("font_color", UiTheme.MINT_DARK)
	tray_vb.add_child(_counter_label)

	var items_c := CenterContainer.new()
	tray_vb.add_child(items_c)

	_items_grid = GridContainer.new()
	_items_grid.add_theme_constant_override("h_separation", 14)
	_items_grid.add_theme_constant_override("v_separation", 10)
	items_c.add_child(_items_grid)

	var num_c := CenterContainer.new()
	vb.add_child(num_c)

	_numbers_box = HBoxContainer.new()
	_numbers_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_numbers_box.add_theme_constant_override("separation", 20)
	num_c.add_child(_numbers_box)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _items_grid.get_children():
		c.queue_free()
	for c in _numbers_box.get_children():
		c.queue_free()
	_item_buttons.clear()

	var diff := GameState.get_game_difficulty(skill_id)
	var min_n := 1 if diff == "easy" else (2 if diff == "medium" else 4)
	var max_n := 5 if diff == "easy" else (8 if diff == "medium" else 10)
	var choice_total := 3 if diff == "easy" else (4 if diff == "medium" else 5)

	var pick := randi_range(min_n, max_n)
	if pick == _last_target:
		pick = min_n + ((pick - min_n + 1) % (max_n - min_n + 1))
	_last_target = pick
	_target_count = pick
	_counted_so_far = 0
	var item_key: String = GARDEN_ITEMS[current_round % GARDEN_ITEMS.size()]

	_counter_label.text = "Tap each one to count!"

	# 1 row for 1-5 items; crisp 2 rows for 6-10 items so nothing ever overflows the tray!
	_items_grid.columns = _target_count if _target_count <= 5 else int(ceil(float(_target_count) / 2.0))
	var tile_sz := Vector2(124, 130) if _target_count <= 5 else Vector2(104, 86)

	for i in range(_target_count):
		var item_card := StorybookCard.new()
		item_card.card_id = "item_" + str(i)
		item_card.art_kind = "item"
		item_card.art_key = item_key
		item_card.accent_color = Color(1, 1, 1, 0.94)
		item_card.border_color = Color(0.84, 0.90, 0.76)
		item_card.custom_minimum_size = tile_sz
		item_card.pressed.connect(_on_item_tapped)
		_items_grid.add_child(item_card)
		_item_buttons.append(item_card)

	var num_choices: Array[int] = [_target_count]
	while num_choices.size() < choice_total:
		var cand := randi_range(1, maxi(max_n, 5))
		if not num_choices.has(cand):
			num_choices.append(cand)
	num_choices.sort()

	var cols := [UiTheme.CORAL, UiTheme.SKY, UiTheme.LAVENDER, UiTheme.MINT, UiTheme.SUN_DARK]
	var btn_w := 145 if choice_total <= 4 else 128
	for idx in range(num_choices.size()):
		var n := num_choices[idx]
		var btn := StorybookCard.new()
		btn.card_id = str(n)
		btn.art_kind = "text"
		btn.art_key = str(n)
		btn.badge_color = cols[idx % cols.size()]
		btn.border_color = cols[idx % cols.size()]
		btn.font_size_override = 60 if choice_total <= 4 else 52
		btn.custom_minimum_size = Vector2(btn_w, 122)
		btn.pressed.connect(_on_number_pressed)
		_numbers_box.add_child(btn)

	if with_intro:
		VoiceManager.speak_sequence(["intro_counting"], "count_prompt")
	else:
		VoiceManager.speak("count_prompt", true)

func _on_item_tapped(card: StorybookCard) -> void:
	if input_locked or card.is_matched:
		return
	card.is_matched = true
	card.celebrate()
	_counted_so_far += 1
	card.label_text = str(_counted_so_far)
	SfxManager.play_marimba_note(SCALE_SEMITONES[mini(_counted_so_far - 1, SCALE_SEMITONES.size() - 1)])
	_counter_label.text = "Counted: " + str(_counted_so_far)
	var num_clip := "num_" + str(clampi(_counted_so_far, 1, 10))
	if _counted_so_far >= _target_count:
		_counter_label.text = "How many? Tap the number!"
		VoiceManager.speak_sequence([num_clip, "count_how_many"], "count_how_many")
	else:
		VoiceManager.speak(num_clip, false)

func _on_number_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if int(card.card_id) == _target_count:
		card.dance()
		var praise := "praise_" + str(randi_range(1, 6))
		mark_round_won(["num_" + str(_target_count), praise], card.global_position + card.size * 0.5, 1.3)
	else:
		mark_wrong_tap(card)
