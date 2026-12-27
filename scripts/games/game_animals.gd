class_name GameAnimals
extends MiniGameBase
## Mini-Game 1: Animal Meadow — Find & tap the animal Pip asks for!
## Alternates between finding by name and playful clues, plus fun facts!

var _grid: GridContainer
var _target_key: String = ""
var _used_targets: Array[String] = []

func _setup_game() -> void:
	skill_id = "animals"
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage_host.add_child(center)

	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 22)
	center.add_child(_grid)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _grid.get_children():
		c.queue_free()

	var count := GameState.get_choice_count(3, 6)
	_grid.columns = 3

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

	var card_size := Vector2(250, 230) if count <= 3 else Vector2(220, 185)
	for key in choices:
		var card := StorybookCard.new()
		card.card_id = key
		card.art_kind = "animal"
		card.art_key = key
		card.label_text = StorybookArt.ANIMAL_NAMES[key]
		card.custom_minimum_size = card_size
		card.pressed.connect(_on_card_pressed)
		_grid.add_child(card)

	var prompt_clip := "animal_find_" + _target_key
	if with_intro:
		VoiceManager.speak_sequence(["intro_animals", prompt_clip], prompt_clip)
	else:
		VoiceManager.speak(prompt_clip, true)

func _on_card_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == _target_key:
		card.celebrate()
		mark_round_won(["animal_fact_" + _target_key], card.global_position + card.size * 0.5, 3.0)
	else:
		mark_wrong_tap(card)
