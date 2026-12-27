class_name GameSounds
extends MiniGameBase
## Mini-Game 6: Who Made That Sound? — A mystery animal is hiding behind the
## wiggling storybook bush! Listen to Pip's animal sound clue and tap who's hiding!

var _bush: _MysteryBush
var _choices_row: HBoxContainer
var _target_key: String = ""
var _used: Array[String] = []

func _setup_game() -> void:
	skill_id = "sounds"
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 20)
	_stage_host.add_child(vb)

	var bush_c := CenterContainer.new()
	vb.add_child(bush_c)

	_bush = _MysteryBush.new()
	_bush.tapped.connect(func():
		if not input_locked and _target_key != "":
			_bush.shake_now()
			SfxManager.play("tap")
			VoiceManager.speak("animal_sound_" + _target_key, true)
	)
	bush_c.add_child(_bush)

	var row_c := CenterContainer.new()
	vb.add_child(row_c)

	_choices_row = HBoxContainer.new()
	_choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_choices_row.add_theme_constant_override("separation", 20)
	row_c.add_child(_choices_row)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	for c in _choices_row.get_children():
		c.queue_free()

	var count := GameState.get_choice_count(3, 4)
	var pool := StorybookArt.ANIMAL_KEYS.duplicate()
	pool.shuffle()

	var target := ""
	for k in pool:
		if not _used.has(k):
			target = k
			break
	if target == "":
		_used.clear()
		target = pool[0]
	_used.append(target)
	_target_key = target

	_bush.revealed_animal = ""
	_bush.shake_now()

	var choices: Array[String] = [target]
	for k in pool:
		if choices.size() >= count:
			break
		if k != target:
			choices.append(k)
	choices.shuffle()

	for key in choices:
		var card := StorybookCard.new()
		card.card_id = key
		card.art_kind = "animal"
		card.art_key = key
		card.label_text = StorybookArt.ANIMAL_NAMES[key]
		card.custom_minimum_size = Vector2(215, 200)
		card.pressed.connect(_on_animal_pressed)
		_choices_row.add_child(card)

	var clue := "animal_sound_" + _target_key
	if with_intro:
		VoiceManager.speak_sequence(["intro_sounds", clue], clue)
	else:
		VoiceManager.speak(clue, true)

func _on_animal_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == _target_key:
		card.celebrate()
		_bush.revealed_animal = _target_key
		_bush.shake_now()
		mark_round_won(["animal_fact_" + _target_key], _bush.global_position + _bush.size * 0.5, 3.0)
	else:
		mark_wrong_tap(card)

class _MysteryBush extends Control:
	signal tapped
	var revealed_animal: String = ""
	var _t: float = 0.0
	var _shake: float = 0.0

	func _ready() -> void:
		custom_minimum_size = Vector2(360, 185)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func shake_now() -> void:
		_shake = 0.7

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			tapped.emit()

	func _process(delta: float) -> void:
		_t += delta
		if _shake > 0.0:
			_shake = maxf(0.0, _shake - delta)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, 14)
		var rustle := sin(_t * 4.0) * 3.0 + (sin(_shake * 36.0) * 10.0 * (_shake / 0.7) if _shake > 0.0 else 0.0)

		if revealed_animal != "":
			# Revealed animal pops cheerfully above the bush!
			StorybookArt.draw_animal(self, revealed_animal, c + Vector2(0, -24), 76.0, _t)

		# Lush storybook leafy bush
		var g1 := Color(0.24, 0.66, 0.30)
		var g2 := Color(0.32, 0.76, 0.36)
		var g3 := Color(0.42, 0.84, 0.42)
		var bp := c + Vector2(rustle, 18)
		draw_circle(bp + Vector2(-88, 12), 54.0, g1)
		draw_circle(bp + Vector2(88, 12), 54.0, g1)
		draw_circle(bp + Vector2(-42, -10), 62.0, g2)
		draw_circle(bp + Vector2(42, -10), 62.0, g2)
		draw_circle(bp + Vector2(0, -18), 66.0, g3)
		# Cute wildflowers on bush
		for fp in [Vector2(-72, 10), Vector2(58, 14), Vector2(-12, 24)]:
			draw_circle(bp + fp, 8.0, Color(1.0, 0.88, 0.32))
			draw_circle(bp + fp, 3.5, Color(1.0, 0.52, 0.32))

		if revealed_animal == "":
			# Bouncing question mark + tap-to-hear badge
			var q_y := -18.0 + sin(_t * 5.0) * 6.0
			draw_circle(bp + Vector2(0, q_y), 32.0, Color(1.0, 0.98, 0.90, 0.96))
			draw_arc(bp + Vector2(0, q_y), 32.0, 0.0, TAU, 28, UiTheme.SUN_GOLD, 4.5, true)
			var font := ThemeDB.fallback_font
			var ts := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, 42)
			draw_string(font, bp + Vector2(-ts.x * 0.5, q_y + ts.y * 0.32), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, UiTheme.CORAL_DARK)
			var hint := "Tap bush to hear again!"
			var hts := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_CENTER, -1, 16)
			draw_string(font, Vector2(size.x * 0.5 - hts.x * 0.5, size.y - 4.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.18, 0.36, 0.16))
