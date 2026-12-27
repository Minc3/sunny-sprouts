class_name GameAnimals
extends MiniGameBase
## Mini-Game 1: Animal Meadow — Find & tap the animal Pip asks for!
## Easy: 3 animals by name.
## Medium: 4 animals, mixing name prompts and sound clues!
## Hard: 6 animals, mixing name & sound clues with labels hidden!

var _grid: GridContainer
var _target_key: String = ""
var _used_targets: Array[String] = []

func _setup_game() -> void:
	skill_id = "animals"
	var center := CenterContainer.new()
	_stage_host.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 20)
	center.add_child(_grid)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _grid.get_children():
		c.queue_free()

	var diff := GameState.get_game_difficulty(skill_id)
	var count := GameState.get_choice_count_for(skill_id, 3, 4, 6)
	_grid.columns = 4 if count == 4 else 3

	var pool := StorybookArt.ANIMAL_KEYS.duplicate()
	pool.shuffle()

	var target := ""
	for k in pool:
		if not _used_targets.has(k):
			target = k
			break
	if target == "":
		_used_targets.clear()
		target = pool[0]
	_used_targets.append(target)
	_target_key = target

	var choices: Array[String] = [target]
	for k in pool:
		if choices.size() >= count:
			break
		if k != target:
			choices.append(k)
	choices.shuffle()

	var card_size := Vector2(250, 230) if count <= 3 else (Vector2(215, 205) if count == 4 else Vector2(215, 178))
	var show_names := (diff != "hard")
	for key in choices:
		var card := StorybookCard.new()
		card.card_id = key
		card.art_kind = "animal"
		card.art_key = key
		card.label_text = StorybookArt.ANIMAL_NAMES[key] if show_names else ""
		card.custom_minimum_size = card_size
		card.pressed.connect(_on_card_pressed)
		_grid.add_child(card)

	# Mix name prompts and playful sound clues on Medium & Hard!
	var use_clue := (diff != "easy") and (current_round % 2 == 1)
	var prompt_clip := ("animal_sound_" if use_clue else "animal_find_") + _target_key
	if with_intro:
		VoiceManager.speak_sequence(["intro_animals", prompt_clip], prompt_clip)
	else:
		VoiceManager.speak(prompt_clip, true)

func _on_card_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == _target_key:
		card.dance()
		# Waits until Pip finishes telling the full animal fact!
		mark_round_won(["animal_fact_" + _target_key], card.global_position + card.size * 0.5, 1.4)
	else:
		mark_wrong_tap(card)
