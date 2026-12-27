class_name GameLetters
extends MiniGameBase
## Mini-Game 4: ABC Bubbles — Iridescent floating soap bubbles with A-Z letters!
## Pop the phonics letter bubble Pip calls out!

const LETTERS_WORDS := [
	["a", "A", "Apple"], ["b", "B", "Bear"], ["c", "C", "Cat"], ["d", "D", "Duck"],
	["e", "E", "Elephant"], ["f", "F", "Frog"], ["g", "G", "Giraffe"], ["h", "H", "Hat"],
	["i", "I", "Ice Cream"], ["j", "J", "Jellyfish"], ["k", "K", "Kite"], ["l", "L", "Lion"],
	["m", "M", "Monkey"], ["n", "N", "Nest"], ["o", "O", "Owl"], ["p", "P", "Penguin"],
	["q", "Q", "Queen"], ["r", "R", "Rainbow"], ["s", "S", "Sun"], ["t", "T", "Turtle"],
	["u", "U", "Umbrella"], ["v", "V", "Violin"], ["w", "W", "Whale"], ["x", "X", "Xylophone"],
	["y", "Y", "Yo-yo"], ["z", "Z", "Zebra"],
]

var _playfield: Control
var _target_entry: Array = []
var _used_letters: Array[String] = []
var _bubbles: Array[_LetterBubble] = []

func _setup_game() -> void:
	skill_id = "letters"
	_playfield = Control.new()
	_stage_host.add_child(_playfield)
	_playfield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	call_deferred("_start_next_round", true)

func _start_next_round(with_intro: bool = false) -> void:
	for b in _bubbles:
		if is_instance_valid(b):
			b.queue_free()
	_bubbles.clear()

	var count := GameState.get_choice_count(4, 6)
	var pool := LETTERS_WORDS.duplicate()
	pool.shuffle()

	var target: Array = []
	for e in pool:
		if not _used_letters.has(e[0]):
			target = e
			break
	if target.is_empty():
		_used_letters.clear()
		target = pool[0]
	_used_letters.append(target[0])
	_target_entry = target

	var chosen: Array = [target]
	for e in pool:
		if chosen.size() >= count:
			break
		if e[0] != target[0]:
			chosen.append(e)
	chosen.shuffle()

	var area_w := maxf(860.0, _playfield.size.x)
	var area_h := maxf(380.0, _playfield.size.y)
	var bubble_cols := [
		Color(0.98, 0.48, 0.56),
		Color(0.32, 0.72, 0.98),
		Color(0.42, 0.84, 0.56),
		Color(0.98, 0.74, 0.24),
		Color(0.72, 0.50, 0.98),
		Color(0.98, 0.56, 0.30),
	]

	for i in range(chosen.size()):
		var entry: Array = chosen[i]
		var bub := _LetterBubble.new()
		bub.letter_id = entry[0]
		bub.letter_char = entry[1]
		bub.hint_word = entry[2]
		bub.tint = bubble_cols[i % bubble_cols.size()]
		bub.custom_minimum_size = Vector2(156, 156)
		bub.size = Vector2(156, 156)
		var cols_n := 3 if count > 4 else count
		var row := i / cols_n
		var col := i % cols_n
		var step_x := area_w / float(cols_n + 1)
		var base_x := step_x * float(col + 1) - 78.0 + randf_range(-20.0, 20.0)
		var base_y := (area_h * (0.28 if count > 4 else 0.42)) + float(row) * 185.0 - 78.0 + randf_range(-12.0, 12.0)
		bub.base_pos = Vector2(clampf(base_x, 40.0, area_w - 196.0), clampf(base_y, 14.0, area_h - 170.0))
		bub.position = bub.base_pos
		bub.popped.connect(_on_bubble_popped)
		_playfield.add_child(bub)
		_bubbles.append(bub)

	var prompt := "letter_" + str(target[0])
	if with_intro:
		VoiceManager.speak_sequence(["intro_letters", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_bubble_popped(bub: _LetterBubble) -> void:
	if input_locked:
		return
	if bub.letter_id == str(_target_entry[0]):
		SfxManager.play("pop")
		bub.pop_away()
		var praise := "praise_" + str(randi_range(1, 6))
		mark_round_won([praise], bub.global_position + bub.size * 0.5, 1.9)
	else:
		bub.wiggle()
		mark_wrong_tap(null)

class _LetterBubble extends Control:
	signal popped(b: _LetterBubble)
	var letter_id: String = ""
	var letter_char: String = "A"
	var hint_word: String = "Apple"
	var tint: Color = UiTheme.SKY
	var base_pos: Vector2 = Vector2.ZERO
	var _t: float = 0.0
	var _phase: float = 0.0
	var _wiggle: float = 0.0
	var _popping: bool = false
	var _pop_scale: float = 1.0

	func _ready() -> void:
		_phase = randf() * TAU
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func wiggle() -> void:
		_wiggle = 0.4

	func pop_away() -> void:
		_popping = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var tw := create_tween()
		tw.tween_property(self, "_pop_scale", 1.38, 0.14).set_trans(Tween.TRANS_BACK)
		tw.tween_property(self, "modulate:a", 0.0, 0.12)

	func _gui_input(event: InputEvent) -> void:
		if _popping:
			return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			popped.emit(self)

	func _process(delta: float) -> void:
		_t += delta
		if _wiggle > 0.0:
			_wiggle = maxf(0.0, _wiggle - delta)
		var bob := Vector2(sin(_t * 1.4 + _phase) * 10.0 + sin(_wiggle * 42.0) * 10.0 * (_wiggle / 0.4), cos(_t * 1.8 + _phase) * 12.0)
		position = base_pos + bob
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.46 * _pop_scale
		# Soft iridescent soap bubble body
		draw_circle(c, r, Color(tint.r, tint.g, tint.b, 0.28))
		draw_circle(c, r * 0.90, Color(1.0, 1.0, 1.0, 0.55))
		draw_arc(c, r, 0.0, TAU, 36, tint, 5.5, true)
		# Glossy curved specular highlight
		draw_arc(c, r * 0.76, -PI * 0.82, -PI * 0.42, 14, Color(1, 1, 1, 0.92), 6.0, true)
		draw_circle(c + Vector2(-r * 0.46, -r * 0.42), r * 0.10, Color(1, 1, 1, 0.92))

		var font := ThemeDB.fallback_font
		var big_sz := 64
		var ts := font.get_string_size(letter_char, HORIZONTAL_ALIGNMENT_CENTER, -1, big_sz)
		draw_string(font, c + Vector2(-ts.x * 0.5, ts.y * 0.22), letter_char, HORIZONTAL_ALIGNMENT_LEFT, -1, big_sz, tint.darkened(0.32))
		var sm_sz := 16
		var ts2 := font.get_string_size(hint_word, HORIZONTAL_ALIGNMENT_CENTER, -1, sm_sz)
		draw_string(font, c + Vector2(-ts2.x * 0.5, r * 0.62), hint_word, HORIZONTAL_ALIGNMENT_LEFT, -1, sm_sz, UiTheme.INK_SOFT)
