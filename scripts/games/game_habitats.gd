class_name GameHabitats
extends MiniGameBase
## Mini-Game 11: Animal Homes — Shows an animal and 3 (or 4 on Hard) richly illustrated
## environments! Tap the correct home where the animal lives!

const HABITAT_META := {
	"farm": {"name": "Farm", "col": Color(0.86, 0.28, 0.24)},
	"ocean": {"name": "Ocean", "col": Color(0.20, 0.60, 0.92)},
	"pond": {"name": "Pond", "col": Color(0.26, 0.72, 0.86)},
	"jungle": {"name": "Jungle", "col": Color(0.22, 0.68, 0.34)},
	"savanna": {"name": "Savanna", "col": Color(0.94, 0.64, 0.20)},
	"ice": {"name": "Snowy Ice", "col": Color(0.40, 0.76, 0.96)},
	"forest": {"name": "Forest", "col": Color(0.20, 0.56, 0.30)},
}

# Every one of the 24 animals mapped to its primary home + any ambiguous homes to exclude from distractors
const ANIMAL_HABITATS: Array[Dictionary] = [
	{"animal": "cow", "home": "farm", "avoid": []},
	{"animal": "pig", "home": "farm", "avoid": []},
	{"animal": "sheep", "home": "farm", "avoid": []},
	{"animal": "horse", "home": "farm", "avoid": ["savanna"]},
	{"animal": "dog", "home": "farm", "avoid": []},
	{"animal": "cat", "home": "farm", "avoid": []},
	{"animal": "whale", "home": "ocean", "avoid": ["pond"]},
	{"animal": "duck", "home": "pond", "avoid": ["farm", "ocean"]},
	{"animal": "frog", "home": "pond", "avoid": ["jungle"]},
	{"animal": "turtle", "home": "pond", "avoid": ["ocean"]},
	{"animal": "monkey", "home": "jungle", "avoid": ["forest"]},
	{"animal": "tiger", "home": "jungle", "avoid": ["forest", "savanna"]},
	{"animal": "panda", "home": "jungle", "avoid": ["forest"]},
	{"animal": "lion", "home": "savanna", "avoid": ["jungle"]},
	{"animal": "giraffe", "home": "savanna", "avoid": ["jungle"]},
	{"animal": "zebra", "home": "savanna", "avoid": []},
	{"animal": "elephant", "home": "savanna", "avoid": ["jungle"]},
	{"animal": "penguin", "home": "ice", "avoid": ["ocean"]},
	{"animal": "bear", "home": "forest", "avoid": []},
	{"animal": "owl", "home": "forest", "avoid": []},
	{"animal": "fox", "home": "forest", "avoid": []},
	{"animal": "bunny", "home": "forest", "avoid": ["farm"]},
	{"animal": "koala", "home": "forest", "avoid": ["jungle"]},
	{"animal": "bee", "home": "forest", "avoid": ["farm"]},
]

var _animal_card: StorybookCard
var _choices_row: HBoxContainer
var _target_entry: Dictionary = {}
var _used_animals: Array[String] = []

func _setup_game() -> void:
	skill_id = "habitats"
	var vb := VBoxContainer.new()
	_stage_host.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 18)

	# Featured Animal Portrait on top
	var top_c := CenterContainer.new()
	vb.add_child(top_c)

	_animal_card = StorybookCard.new()
	_animal_card.custom_minimum_size = Vector2(230, 185)
	_animal_card.border_color = UiTheme.SUN_GOLD
	_animal_card.accent_color = UiTheme.CREAM
	_animal_card.pressed.connect(func(_c: StorybookCard):
		if not input_locked and not _target_entry.is_empty():
			_animal_card.celebrate()
			SfxManager.play("tap")
			VoiceManager.speak("habitat_where_" + str(_target_entry["animal"]), true)
	)
	top_c.add_child(_animal_card)

	# 3 (or 4 on Hard) Environment Choices below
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

	var diff := GameState.get_game_difficulty(skill_id)
	var choice_count := 3 if diff != "hard" else 4

	var pool := ANIMAL_HABITATS.duplicate()
	pool.shuffle()

	var target: Dictionary = {}
	for entry in pool:
		if not _used_animals.has(entry["animal"]):
			target = entry
			break
	if target.is_empty():
		_used_animals.clear()
		target = pool[0]
	_used_animals.append(target["animal"])
	_target_entry = target

	var animal_key := str(target["animal"])
	var home_key := str(target["home"])
	var avoid_list: Array = target["avoid"]

	_animal_card.card_id = animal_key
	_animal_card.art_kind = "animal"
	_animal_card.art_key = animal_key
	_animal_card.label_text = StorybookArt.ANIMAL_NAMES[animal_key]
	_animal_card.queue_redraw()

	# Pick unambiguous distractor habitats
	var all_habs := HABITAT_META.keys()
	all_habs.shuffle()
	var choices: Array[String] = [home_key]
	for h in all_habs:
		if choices.size() >= choice_count:
			break
		if h != home_key and not avoid_list.has(h):
			choices.append(h)
	choices.shuffle()

	var card_sz := Vector2(246, 204) if choice_count == 3 else Vector2(210, 194)
	for h in choices:
		var meta: Dictionary = HABITAT_META[h]
		var card := StorybookCard.new()
		card.card_id = h
		card.art_kind = "habitat"
		card.art_key = h
		card.label_text = str(meta["name"]) if diff == "easy" else ""
		card.border_color = meta["col"]
		card.custom_minimum_size = card_sz
		card.pressed.connect(_on_habitat_pressed)
		_choices_row.add_child(card)

	var prompt := "habitat_where_" + animal_key
	if with_intro:
		VoiceManager.speak_sequence(["intro_habitats", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_habitat_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	var home_key := str(_target_entry["home"])
	if card.card_id == home_key:
		card.dance()
		_animal_card.dance()
		mark_round_won(["habitat_yes_" + home_key], card.global_position + card.size * 0.5, 1.4)
	else:
		mark_wrong_tap(card)
