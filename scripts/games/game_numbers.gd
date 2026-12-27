class_name GameNumbers
extends MiniGameBase
## Mini-Game 9: Number Pop — Pip speaks a number aloud and you pick it from 3-4 big bouncy cards!
## Easy: 1-10 with 3 options & helpful counting dots.
## Medium: 1-15 with 3 options (pure numerals).
## Hard: 1-20 with 4 options (pure numerals).

var _row: HBoxContainer
var _target_num: int = 1
var _used_nums: Array[int] = []

func _setup_game() -> void:
	skill_id = "numbers"
	var center := CenterContainer.new()
	_stage_host.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 28)
	center.add_child(_row)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _row.get_children():
		c.queue_free()

	var diff := GameState.get_game_difficulty(skill_id)
	var max_n := 10 if diff == "easy" else (15 if diff == "medium" else 20)
	var count := 3 if diff != "hard" else 4

	var pool: Array[int] = []
	for n in range(1, max_n + 1):
		pool.append(n)
	pool.shuffle()

	var target := 1
	var found := false
	for n in pool:
		if not _used_nums.has(n):
			target = n
			found = true
			break
	if not found:
		_used_nums.clear()
		target = pool[0]
	_used_nums.append(target)
	_target_num = target

	var choices: Array[int] = [target]
	for n in pool:
		if choices.size() >= count:
			break
		if n != target:
			choices.append(n)
	choices.shuffle()

	var cols := [UiTheme.CORAL, UiTheme.SKY, UiTheme.MINT, UiTheme.LAVENDER]
	var card_sz := Vector2(240, 240) if count == 3 else Vector2(205, 220)
	for i in range(choices.size()):
		var n := choices[i]
		var card := StorybookCard.new()
		card.card_id = str(n)
		card.art_kind = "text"
		card.art_key = str(n)
		card.badge_color = cols[i % cols.size()]
		card.border_color = cols[i % cols.size()]
		card.font_size_override = 96 if count == 3 else 82
		# On Easy, show cute dot groups so toddlers connect numeral to quantity!
		if diff == "easy" and n <= 10:
			card.label_text = "•".repeat(n)
		card.custom_minimum_size = card_sz
		card.pressed.connect(_on_number_pressed)
		_row.add_child(card)

	var prompt := "number_find_" + str(_target_num)
	if with_intro:
		VoiceManager.speak_sequence(["intro_numbers", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_number_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if int(card.card_id) == _target_num:
		card.dance()
		var praise := "praise_" + str(randi_range(1, 6))
		mark_round_won(["num_" + str(_target_num), praise], card.global_position + card.size * 0.5, 1.2)
	else:
		mark_wrong_tap(card)
