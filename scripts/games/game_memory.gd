class_name GameMemory
extends MiniGameBase
## Mini-Game 7: Peek-a-Boo Pairs — Kid-friendly memory flip!
## Easy: 3 pairs (6 cards). Medium: 4 pairs (8 cards). Hard: 6 pairs (12 cards)!
## Pip names every animal revealed and finishes speaking before victory!

var _grid: GridContainer
var _first_card: StorybookCard = null
var _second_card: StorybookCard = null
var _pairs_total: int = 3
var _pairs_found: int = 0
var _flip_timer: Timer
var _pending_action: String = ""

func _setup_game() -> void:
	skill_id = "memory"
	_flip_timer = Timer.new()
	_flip_timer.one_shot = true
	_flip_timer.timeout.connect(_on_flip_timer_timeout)
	add_child(_flip_timer)

	var center := CenterContainer.new()
	_stage_host.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 18)
	_grid.add_theme_constant_override("v_separation", 16)
	center.add_child(_grid)

	_rebuild_pair_dots()
	_start_next_round(true)

func _on_difficulty_changed() -> void:
	_rebuild_pair_dots()
	_start_next_round(false)

func _rebuild_pair_dots() -> void:
	var diff := GameState.get_game_difficulty(skill_id)
	total_rounds = 3 if diff == "easy" else (4 if diff == "medium" else 6)
	for c in _progress_row.get_children():
		c.queue_free()
	_star_dots.clear()
	for i in range(total_rounds):
		var dot := _StarDot.new()
		_progress_row.add_child(dot)
		_star_dots.append(dot)

func _start_next_round(with_intro: bool = false) -> void:
	if _flip_timer:
		_flip_timer.stop()
	_pending_action = ""
	for c in _grid.get_children():
		c.queue_free()
	_first_card = null
	_second_card = null
	_pairs_total = total_rounds
	_pairs_found = 0
	current_round = 0
	_update_star_dots()

	_grid.columns = 3 if _pairs_total == 3 else 4

	var pool := StorybookArt.ANIMAL_KEYS.duplicate()
	pool.shuffle()
	var deck: Array[String] = []
	for i in range(_pairs_total):
		deck.append(pool[i])
		deck.append(pool[i])
	deck.shuffle()

	var card_sz := Vector2(210, 190) if _pairs_total == 3 else (Vector2(182, 180) if _pairs_total == 4 else Vector2(168, 126))
	for key in deck:
		var card := StorybookCard.new()
		card.card_id = key
		card.art_kind = "animal"
		card.art_key = key
		card.label_text = StorybookArt.ANIMAL_NAMES[key] if _pairs_total <= 4 else ""
		card.is_face_down = true
		card.custom_minimum_size = card_sz
		card.pressed.connect(_on_card_pressed)
		_grid.add_child(card)

	if with_intro:
		VoiceManager.speak("intro_memory", true)

func _on_card_pressed(card: StorybookCard) -> void:
	if input_locked or card.is_matched or not card.is_face_down:
		return

	SfxManager.play("flip")
	card.animate_flip(false)

	if _first_card == null:
		_first_card = card
		VoiceManager.speak("animal_name_" + card.card_id, false)
		return

	_second_card = card
	input_locked = true

	if _first_card.card_id == _second_card.card_id:
		_first_card.is_matched = true
		_second_card.is_matched = true
		_first_card.dance()
		_second_card.dance()
		_pairs_found += 1
		current_round = _pairs_found
		_update_star_dots()
		SfxManager.play("correct")
		celebrate_pip.emit()
		confetti_burst.emit(_second_card.global_position + _second_card.size * 0.5)
		VoiceManager.speak_sequence(["animal_name_" + card.card_id, "memory_match"])

		var is_all_done := _pairs_found >= _pairs_total
		_pending_action = "match_done" if is_all_done else "match_continue"
		_flip_timer.stop()
		_flip_timer.start(1.6 if not is_all_done else 2.4)
	else:
		VoiceManager.speak_sequence(["animal_name_" + card.card_id, "memory_try"])
		_pending_action = "mismatch"
		_flip_timer.stop()
		_flip_timer.start(1.45)

func _on_flip_timer_timeout() -> void:
	if not is_inside_tree():
		return
	# Don't cut off Pip's final match celebration before showing Victory!
	if _pending_action == "match_done" and VoiceManager.is_speaking:
		_flip_timer.start(0.4)
		return
	var action := _pending_action
	_pending_action = ""
	if action == "mismatch":
		if is_instance_valid(_first_card):
			_first_card.animate_flip(true)
		if is_instance_valid(_second_card):
			_second_card.animate_flip(true)
		_first_card = null
		_second_card = null
		input_locked = false
	elif action == "match_done":
		_first_card = null
		_second_card = null
		_show_victory_banner()
	elif action == "match_continue":
		_first_card = null
		_second_card = null
		input_locked = false
