class_name GameSounds
extends MiniGameBase
## Mini-Game 6: Sound Detective — A mystery animal is hiding behind the
## wiggling storybook bush! Listen to Pip's animal sound clue and tap who's hiding!
## Easy: 3 animals. Medium: 4 animals. Hard: 6 animals (labels hidden).

var _bush: _MysteryBush
var _choices_grid: GridContainer
var _target_key: String = ""
var _used: Array[String] = []

func _setup_game() -> void:
	skill_id = "sounds"
	var vb := VBoxContainer.new()
	_stage_host.add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)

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

	var card_sz := Vector2(215, 195) if count <= 4 else Vector2(196, 118)
	for key in choices:
		var card := StorybookCard.new()
		card.card_id = key
		card.art_kind = "animal"
		card.art_key = key
		card.label_text = StorybookArt.ANIMAL_NAMES[key] if diff != "hard" else ""
		card.custom_minimum_size = card_sz
		card.pressed.connect(_on_animal_pressed)
		_choices_grid.add_child(card)

	var clue := "animal_sound_" + _target_key
	if with_intro:
		VoiceManager.speak_sequence(["intro_sounds", clue], clue)
	else:
		VoiceManager.speak(clue, true)

func _on_animal_pressed(card: StorybookCard) -> void:
	if input_locked:
		return
	if card.card_id == _target_key:
		card.dance()
		_bush.revealed_animal = _target_key
		_bush.shake_now()
		# Waits until Pip finishes telling the full animal fact!
		mark_round_won(["animal_fact_" + _target_key], _bush.global_position + _bush.size * 0.5, 1.4)
	else:
		mark_wrong_tap(card)

class _MysteryBush extends Control:
	signal tapped
	var revealed_animal: String = ""
	var _t: float = 0.0
	var _shake: float = 0.0
	var _hint_sb: StyleBoxFlat

	func _ready() -> void:
		custom_minimum_size = Vector2(380, 195)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_hint_sb = StyleBoxFlat.new()
		_hint_sb.bg_color = Color(1.0, 0.99, 0.94, 0.94)
		_hint_sb.border_color = UiTheme.MINT_DARK
		_hint_sb.set_border_width_all(2)
		_hint_sb.set_corner_radius_all(12)

	func shake_now() -> void:
		_shake = 0.85

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			tapped.emit()

	func _process(delta: float) -> void:
		_t += delta
		if _shake > 0.0:
			_shake = maxf(0.0, _shake - delta)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5 + Vector2(0, 6)
		var rustle := sin(_t * 4.0) * 3.0 + (sin(_shake * 36.0) * 10.0 * (_shake / 0.85) if _shake > 0.0 else 0.0)

		if revealed_animal != "":
			StorybookArt.draw_animal(self, revealed_animal, c + Vector2(0, -32), 70.0, _t)

		# Floating musical notes when shaking / giving clue
		if revealed_animal == "" and (_shake > 0.0 or VoiceManager.is_speaking):
			for i in range(2):
				var age := fmod(_t * 1.1 + float(i) * 0.5, 1.0)
				var side := -1.0 if i == 0 else 1.0
				var np := c + Vector2(side * (62.0 + age * 28.0), -26.0 - age * 44.0)
				var col := Color(1.0, 0.45, 0.36, 1.0 - age) if i == 0 else Color(0.32, 0.68, 0.98, 1.0 - age)
				draw_circle(np, 5.5, col)
				draw_line(np + Vector2(4.5, 0), np + Vector2(4.5, -16.0), col, 2.8)
				draw_line(np + Vector2(4.5, -16.0), np + Vector2(13.0, -12.0), col, 3.0)

		var g1 := Color(0.24, 0.66, 0.30)
		var g2 := Color(0.32, 0.76, 0.36)
		var g3 := Color(0.42, 0.84, 0.42)
		var bp := c + Vector2(rustle, 8)
		draw_circle(bp + Vector2(-84, 10), 48.0, g1)
		draw_circle(bp + Vector2(84, 10), 48.0, g1)
		draw_circle(bp + Vector2(-40, -10), 56.0, g2)
		draw_circle(bp + Vector2(40, -10), 56.0, g2)
		draw_circle(bp + Vector2(0, -18), 60.0, g3)
		for fp in [Vector2(-68, 8), Vector2(56, 12), Vector2(-10, 20)]:
			draw_circle(bp + fp, 7.5, Color(1.0, 0.88, 0.32))
			draw_circle(bp + fp, 3.2, Color(1.0, 0.52, 0.32))

		if revealed_animal == "":
			var q_y := -18.0 + sin(_t * 5.0) * 5.0
			draw_circle(bp + Vector2(0, q_y), 30.0, Color(1.0, 0.98, 0.90, 0.96))
			draw_arc(bp + Vector2(0, q_y), 30.0, 0.0, TAU, 28, UiTheme.SUN_GOLD, 4.5, true)
			var font := ThemeDB.fallback_font
			var ts := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, 40)
			draw_string(font, bp + Vector2(-ts.x * 0.5, q_y + ts.y * 0.32), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, UiTheme.CORAL_DARK)

			# Clean readable hint pill below the bush
			var hint := "Tap bush to hear again!"
			var hts := font.get_string_size(hint, HORIZONTAL_ALIGNMENT_CENTER, -1, 15)
			var pill_w := hts.x + 28.0
			var pill_rect := Rect2(size.x * 0.5 - pill_w * 0.5, size.y - 28.0, pill_w, 26.0)
			draw_style_box(_hint_sb, pill_rect)
			draw_string(font, Vector2(size.x * 0.5 - hts.x * 0.5, size.y - 10.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, UiTheme.MINT_DARK)
