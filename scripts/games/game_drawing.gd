class_name GameDrawing
extends MiniGameBase
## Mini-Game 10: Shape Tracer — Strict, kid-friendly guided shape tracing!
## Enforces sequential tracing along the outline (clockwise OR counter-clockwise),
## strict on-path corridor tolerance, neatness/accuracy threshold, and anti-spam length limits.

const CRAYON_COLORS: Array[Color] = [
	Color(0.95, 0.28, 0.30),
	Color(0.98, 0.56, 0.16),
	Color(0.98, 0.80, 0.16),
	Color(0.26, 0.76, 0.42),
	Color(0.24, 0.60, 0.96),
	Color(0.66, 0.38, 0.94),
]

const EASY_SHAPES: Array[String] = ["circle", "square", "triangle", "oval"]
const MED_SHAPES: Array[String] = ["circle", "square", "triangle", "oval", "diamond", "heart"]
const HARD_SHAPES: Array[String] = ["circle", "square", "triangle", "star", "heart", "diamond", "oval", "moon"]

var _canvas: _TraceCanvas
var _shape_lbl: Label
var _progress_lbl: Label
var _neatness_lbl: Label
var _hint_lbl: Label
var _clear_btn: Button
var _target_shape: String = "circle"
var _used_shapes: Array[String] = []

func _setup_game() -> void:
	skill_id = "drawing"
	var hb := HBoxContainer.new()
	_stage_host.add_child(hb)
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 20)

	# Left crayon palette + Clear button
	var tools_vb := VBoxContainer.new()
	tools_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	tools_vb.add_theme_constant_override("separation", 10)
	hb.add_child(tools_vb)

	var pal_lbl := Label.new()
	pal_lbl.text = "Crayons"
	pal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pal_lbl.add_theme_font_size_override("font_size", 19)
	pal_lbl.add_theme_color_override("font_color", Color.WHITE)
	pal_lbl.add_theme_color_override("font_outline_color", UiTheme.INK)
	pal_lbl.add_theme_constant_override("outline_size", 5)
	tools_vb.add_child(pal_lbl)

	var pal_grid := GridContainer.new()
	pal_grid.columns = 2
	pal_grid.add_theme_constant_override("h_separation", 8)
	pal_grid.add_theme_constant_override("v_separation", 8)
	tools_vb.add_child(pal_grid)

	for i in range(CRAYON_COLORS.size()):
		var col := CRAYON_COLORS[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(54, 48)
		UiTheme.style_pill_button(btn, col, col.darkened(0.28), Color.WHITE, 16, 18)
		btn.pressed.connect(func():
			SfxManager.play("tap")
			_canvas.crayon_color = col
		)
		pal_grid.add_child(btn)

	_clear_btn = Button.new()
	_clear_btn.text = "Clear"
	_clear_btn.custom_minimum_size = Vector2(116, 48)
	UiTheme.style_pill_button(_clear_btn, UiTheme.CREAM_WARM, UiTheme.WOOD, UiTheme.INK, 18, 20)
	_clear_btn.pressed.connect(func():
		SfxManager.play("tap")
		_canvas.clear_drawing()
		_hint_lbl.text = "Start at the green dot and follow the line!"
		_hint_lbl.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	)
	tools_vb.add_child(_clear_btn)

	# Center sketchbook easel panel
	var easel := PanelContainer.new()
	easel.custom_minimum_size = Vector2(700, 420)
	easel.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1.0, 0.995, 0.97), UiTheme.WOOD, 28, 7, 12))
	hb.add_child(easel)

	var easel_vb := VBoxContainer.new()
	easel_vb.add_theme_constant_override("separation", 2)
	easel.add_child(easel_vb)

	var header_hb := HBoxContainer.new()
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hb.add_theme_constant_override("separation", 18)
	easel_vb.add_child(header_hb)

	_shape_lbl = Label.new()
	_shape_lbl.add_theme_font_size_override("font_size", 23)
	_shape_lbl.add_theme_color_override("font_color", UiTheme.INK)
	header_hb.add_child(_shape_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 19)
	_progress_lbl.add_theme_color_override("font_color", UiTheme.MINT_DARK)
	header_hb.add_child(_progress_lbl)

	_neatness_lbl = Label.new()
	_neatness_lbl.add_theme_font_size_override("font_size", 19)
	_neatness_lbl.add_theme_color_override("font_color", UiTheme.SKY_DARK)
	header_hb.add_child(_neatness_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_lbl.add_theme_font_size_override("font_size", 15)
	_hint_lbl.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	easel_vb.add_child(_hint_lbl)

	_canvas = _TraceCanvas.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.stats_changed.connect(func(pct: int, neat: int):
		_progress_lbl.text = "%d%% traced" % pct
		_neatness_lbl.text = "Neat: %d%%" % neat
		_neatness_lbl.add_theme_color_override("font_color", UiTheme.MINT_DARK if neat >= 80 else UiTheme.CORAL_DARK)
	)
	_canvas.feedback_message.connect(func(msg: String, is_warn: bool):
		_hint_lbl.text = msg
		_hint_lbl.add_theme_color_override("font_color", UiTheme.CORAL_DARK if is_warn else UiTheme.MINT_DARK)
		if is_warn:
			SfxManager.play("oops")
			nudge_pip.emit()
	)
	_canvas.shape_completed.connect(_on_shape_completed)
	easel_vb.add_child(_canvas)

	_start_next_round(true)

func _start_next_round(with_intro: bool = false) -> void:
	var diff := GameState.get_game_difficulty(skill_id)
	var pool: Array[String] = EASY_SHAPES.duplicate() if diff == "easy" else (MED_SHAPES.duplicate() if diff == "medium" else HARD_SHAPES.duplicate())
	pool.shuffle()

	var target := ""
	for s in pool:
		if not _used_shapes.has(s):
			target = s
			break
	if target == "":
		_used_shapes.clear()
		target = pool[0]
	_used_shapes.append(target)
	_target_shape = target

	var shape_name := target.capitalize()
	var shape_col := CRAYON_COLORS[current_round % CRAYON_COLORS.size()]
	for sd in StorybookArt.SHAPE_DATA:
		if sd["id"] == target:
			shape_name = sd["name"]
			shape_col = sd["color"]
			break

	_shape_lbl.text = "Trace the " + shape_name + "!"
	_progress_lbl.text = "0% traced"
	_neatness_lbl.text = "Neat: 100%"
	_neatness_lbl.add_theme_color_override("font_color", UiTheme.MINT_DARK)
	_hint_lbl.text = "Start at the green dot and follow the line!"
	_hint_lbl.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	_canvas.setup_shape(target, shape_col, diff)

	var prompt := "draw_" + target
	if with_intro:
		VoiceManager.speak_sequence(["intro_drawing", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_shape_completed() -> void:
	if input_locked:
		return
	_hint_lbl.text = "Awesome tracing!"
	_hint_lbl.add_theme_color_override("font_color", UiTheme.MINT_DARK)
	mark_round_won(["draw_yay"], _canvas.global_position + _canvas.size * 0.5, 1.5)

class _TraceCanvas extends Control:
	signal stats_changed(pct: int, neat: int)
	signal feedback_message(msg: String, is_warn: bool)
	signal shape_completed

	const CHECKPOINT_COUNT := 32

	var crayon_color: Color = Color(0.24, 0.60, 0.96)
	var _shape_key: String = "circle"
	var _shape_color: Color = UiTheme.SKY
	var _diff: String = "easy"
	var _outline_poly: PackedVector2Array = PackedVector2Array()
	var _guide_pts: PackedVector2Array = PackedVector2Array()
	var _perimeter: float = 600.0

	# Sequential tracing state (0 = not started, +1 = clockwise, -1 = counter-clockwise)
	var _direction: int = 0
	var _frontier_idx: int = 0
	var _hit_flags: Array[bool] = []
	var _hit_count: int = 0

	# Strict anti-spam & neatness metrics
	var _total_samples: int = 0
	var _on_path_samples: int = 0
	var _drawn_length: float = 0.0
	var _off_path_streak: int = 0
	var _warn_flash: float = 0.0
	var _warn_cooldown: float = 0.0

	var _strokes: Array[Dictionary] = [] # [{"color": Color, "pts": PackedVector2Array, "bad": bool}]
	var _drawing: bool = false
	var _completed: bool = false
	var _t: float = 0.0
	var _last_chime_step: int = -1

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_CROSS
		clip_contents = true
		resized.connect(_rebuild_guide_points)

	func _get_corridor_px() -> float:
		return 30.0 if _diff == "easy" else (23.0 if _diff == "medium" else 17.0)

	func _get_min_neatness() -> float:
		return 0.76 if _diff == "easy" else (0.83 if _diff == "medium" else 0.88)

	func _get_min_coverage() -> float:
		return 0.90 if _diff == "easy" else (0.94 if _diff == "medium" else 0.97)

	func _get_max_length_ratio() -> float:
		return 1.95 if _diff == "easy" else (1.65 if _diff == "medium" else 1.45)

	func setup_shape(key: String, col: Color, diff: String) -> void:
		_shape_key = key
		_shape_color = col
		_diff = diff
		_completed = false
		_drawing = false
		_reset_trace_state()
		_rebuild_guide_points()
		queue_redraw()

	func clear_drawing() -> void:
		if _completed:
			return
		_drawing = false
		_reset_trace_state()
		for i in range(_hit_flags.size()):
			_hit_flags[i] = false
		stats_changed.emit(0, 100)
		queue_redraw()

	func _reset_trace_state() -> void:
		_strokes.clear()
		_direction = 0
		_frontier_idx = 0
		_hit_count = 0
		_total_samples = 0
		_on_path_samples = 0
		_drawn_length = 0.0
		_off_path_streak = 0
		_warn_flash = 0.0
		_last_chime_step = -1

	func _rebuild_guide_points() -> void:
		var w := maxf(300.0, size.x)
		var h := maxf(220.0, size.y)
		var c := Vector2(w * 0.5, h * 0.5)
		var s := minf(w, h) * 0.72
		_outline_poly = _shape_outline_pts(_shape_key, c, s)
		_perimeter = _compute_perimeter(_outline_poly)
		_guide_pts = _resample_closed_path(_outline_poly, CHECKPOINT_COUNT)
		_hit_flags.clear()
		_hit_count = 0
		_direction = 0
		_frontier_idx = 0
		for _i in range(_guide_pts.size()):
			_hit_flags.append(false)

	func _compute_perimeter(poly: PackedVector2Array) -> float:
		var total := 0.0
		for i in range(poly.size()):
			total += poly[i].distance_to(poly[(i + 1) % poly.size()])
		return maxf(100.0, total)

	func _dist_to_outline(pos: Vector2) -> float:
		if _outline_poly.size() < 2:
			return 9999.0
		var best := 99999.0
		for i in range(_outline_poly.size()):
			var a := _outline_poly[i]
			var b := _outline_poly[(i + 1) % _outline_poly.size()]
			var closest := Geometry2D.get_closest_point_to_segment(pos, a, b)
			var d := pos.distance_to(closest)
			if d < best:
				best = d
		return best

	func _shape_outline_pts(key: String, p: Vector2, s: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		match key:
			"circle":
				for i in range(36):
					var a := -PI * 0.5 + TAU * float(i) / 36.0
					pts.append(p + Vector2(cos(a), sin(a)) * 0.52 * s)
			"oval":
				for i in range(36):
					var a := -PI * 0.5 + TAU * float(i) / 36.0
					pts.append(p + Vector2(cos(a) * 0.62, sin(a) * 0.40) * s)
			"square":
				var r := 0.44 * s
				pts = PackedVector2Array([
					p + Vector2(-r, -r), p + Vector2(r, -r),
					p + Vector2(r, r), p + Vector2(-r, r),
				])
			"triangle":
				pts = PackedVector2Array([
					p + Vector2(0, -0.50) * s,
					p + Vector2(0.52, 0.42) * s,
					p + Vector2(-0.52, 0.42) * s,
				])
			"diamond":
				pts = PackedVector2Array([
					p + Vector2(0, -0.54) * s,
					p + Vector2(0.42, 0) * s,
					p + Vector2(0, 0.54) * s,
					p + Vector2(-0.42, 0) * s,
				])
			"star":
				for i in range(10):
					var a := -PI * 0.5 + TAU * float(i) / 10.0
					var rad := (0.56 if i % 2 == 0 else 0.25) * s
					pts.append(p + Vector2(cos(a), sin(a)) * rad)
			"heart":
				for i in range(32):
					var a := TAU * float(i) / 32.0
					var x := 16.0 * pow(sin(a), 3.0)
					var y := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
					pts.append(p + Vector2(x, y) * (s * 0.032))
			"moon":
				var R := 0.50 * s
				var r := 0.40 * s
				var dx := 0.22 * s
				var ix := (R * R - r * r + dx * dx) / (2.0 * dx)
				var iy := sqrt(maxf(0.0001, R * R - ix * ix))
				var a_out := atan2(iy, ix)
				var a_in := atan2(iy, ix - dx)
				var steps := 14
				for i in range(steps + 1):
					var a := lerpf(a_out, TAU - a_out, float(i) / float(steps))
					pts.append(p + Vector2(cos(a), sin(a)) * R)
				for i in range(1, steps):
					var a := lerpf(TAU - a_in, a_in, float(i) / float(steps))
					pts.append(p + Vector2(dx, 0.0) + Vector2(cos(a), sin(a)) * r)
		return pts

	func _resample_closed_path(poly: PackedVector2Array, count: int) -> PackedVector2Array:
		var out := PackedVector2Array()
		if poly.size() < 3:
			return out
		var seg_lens: Array[float] = []
		var total := 0.0
		for i in range(poly.size()):
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			var d := a.distance_to(b)
			seg_lens.append(d)
			total += d
		if total < 1.0:
			return out
		var step := total / float(count)
		for k in range(count):
			var target_d := float(k) * step
			var acc := 0.0
			for i in range(poly.size()):
				var d := seg_lens[i]
				if acc + d >= target_d or i == poly.size() - 1:
					var t := clampf((target_d - acc) / maxf(0.001, d), 0.0, 1.0)
					out.append(poly[i].lerp(poly[(i + 1) % poly.size()], t))
					break
				acc += d
		return out

	func _gui_input(event: InputEvent) -> void:
		if _completed or _guide_pts.is_empty():
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var dist := _dist_to_outline(event.position)
				var corridor := _get_corridor_px()
				if dist > corridor * 1.45:
					# Reject starting a scribble far away from the shape outline!
					_total_samples += 2
					_warn_flash = 0.45
					_emit_warning("Start on the green dot and stay on the line!")
					_emit_stats()
					queue_redraw()
					return
				_drawing = true
				_off_path_streak = 0
				var pts := PackedVector2Array([event.position])
				_strokes.append({"color": crayon_color, "pts": pts, "bad": false})
				_record_sample(event.position, 0.0)
				queue_redraw()
			else:
				_drawing = false
		elif event is InputEventMouseMotion and _drawing and not _strokes.is_empty():
			var stroke: Dictionary = _strokes[_strokes.size() - 1]
			var pts: PackedVector2Array = stroke["pts"]
			var prev := pts[pts.size() - 1]
			var step_dist := prev.distance_to(event.position)
			if step_dist >= 5.0:
				# Subdivide fast mouse jumps so you can't teleport across the middle!
				var sub_steps := clampi(int(ceil(step_dist / 12.0)), 1, 16)
				for k in range(1, sub_steps + 1):
					var sample_p := prev.lerp(event.position, float(k) / float(sub_steps))
					pts.append(sample_p)
					if not _record_sample(sample_p, step_dist / float(sub_steps)):
						stroke["bad"] = true
						break
				stroke["pts"] = pts
				queue_redraw()

	func _emit_warning(msg: String) -> void:
		if _warn_cooldown <= 0.0:
			_warn_cooldown = 0.9
			feedback_message.emit(msg, true)

	func _emit_stats() -> void:
		var cov_pct := mini(100, int(round((float(_hit_count) / float(maxi(1, _guide_pts.size()))) * 100.0)))
		var neat_pct := 100 if _total_samples == 0 else clampi(int(round((float(_on_path_samples) / float(_total_samples)) * 100.0)), 0, 100)
		stats_changed.emit(cov_pct, neat_pct)

	func _record_sample(pos: Vector2, seg_len: float) -> bool:
		var corridor := _get_corridor_px()
		var dist := _dist_to_outline(pos)
		_total_samples += 1
		_drawn_length += seg_len

		if dist <= corridor:
			_on_path_samples += 1
			_off_path_streak = 0
			_advance_sequential_checkpoints(pos, corridor)
		else:
			_off_path_streak += 1
			if dist > corridor * 1.45 or _off_path_streak >= 3:
				# Went off the outline! Break the stroke immediately so spamming/zig-zagging is impossible!
				_drawing = false
				_warn_flash = 0.45
				_emit_warning("Oops! Stay on the dotted line!")
				_emit_stats()
				return false

		# Check anti-spam total drawn length
		if _drawn_length > _perimeter * _get_max_length_ratio():
			_drawing = false
			_warn_flash = 0.5
			_emit_warning("Too many extra lines! Tap Clear and trace neatly!")
			_emit_stats()
			return false

		_emit_stats()
		_check_completion()
		return true

	func _advance_sequential_checkpoints(pos: Vector2, corridor: float) -> void:
		var n := _guide_pts.size()
		var reach := corridor * 1.15
		if _hit_count == 0:
			# Must start at checkpoint 0 (the green beacon!)
			if pos.distance_to(_guide_pts[0]) <= reach:
				_hit_flags[0] = true
				_hit_count = 1
				_frontier_idx = 0
				_play_progress_chime()
			return

		if _direction == 0:
			# Lock direction cleanly based on whether child moves clockwise (+1/+2) or counter-clockwise (-1/-2)
			for step in [1, 2]:
				var cw := posmod(_frontier_idx + step, n)
				if not _hit_flags[cw] and pos.distance_to(_guide_pts[cw]) <= reach:
					_direction = 1
					_mark_through(step)
					return
				var ccw := posmod(_frontier_idx - step, n)
				if not _hit_flags[ccw] and pos.distance_to(_guide_pts[ccw]) <= reach:
					_direction = -1
					_mark_through(step)
					return
			return

		# Strict sequential advancement: ONLY allow 1 to 3 checkpoints ahead in the locked direction!
		for step in [1, 2, 3]:
			var idx := posmod(_frontier_idx + _direction * step, n)
			if not _hit_flags[idx] and pos.distance_to(_guide_pts[idx]) <= reach:
				_mark_through(step)
				return

	func _mark_through(steps_ahead: int) -> void:
		var n := _guide_pts.size()
		for k in range(1, steps_ahead + 1):
			var idx := posmod(_frontier_idx + _direction * k, n)
			if not _hit_flags[idx]:
				_hit_flags[idx] = true
				_hit_count += 1
		_frontier_idx = posmod(_frontier_idx + _direction * steps_ahead, n)
		_play_progress_chime()

	func _play_progress_chime() -> void:
		var ratio := float(_hit_count) / float(maxi(1, _guide_pts.size()))
		var note_step := int(ratio * 8.0)
		if note_step > _last_chime_step:
			_last_chime_step = note_step
			SfxManager.play_marimba_note(note_step * 2)

	func _check_completion() -> void:
		if _completed or _guide_pts.is_empty():
			return
		var coverage := float(_hit_count) / float(_guide_pts.size())
		if coverage < _get_min_coverage():
			return
		var neatness := float(_on_path_samples) / float(maxi(1, _total_samples))
		var len_ok := _drawn_length <= _perimeter * _get_max_length_ratio()
		if neatness >= _get_min_neatness() and len_ok:
			_completed = true
			_drawing = false
			stats_changed.emit(100, clampi(int(round(neatness * 100.0)), 0, 100))
			shape_completed.emit()
		else:
			_drawing = false
			_warn_flash = 0.5
			_emit_warning("Almost! Tap Clear and trace more neatly on the line!")

	func _get_next_beacon_idx() -> int:
		var n := _guide_pts.size()
		if n == 0:
			return -1
		if _hit_count == 0:
			return 0
		var dir := _direction if _direction != 0 else 1
		for k in range(1, n + 1):
			var idx := posmod(_frontier_idx + dir * k, n)
			if not _hit_flags[idx]:
				return idx
		return -1

	func _process(delta: float) -> void:
		_t += delta
		if _warn_flash > 0.0:
			_warn_flash = maxf(0.0, _warn_flash - delta)
		if _warn_cooldown > 0.0:
			_warn_cooldown = maxf(0.0, _warn_cooldown - delta)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var s := minf(size.x, size.y) * 0.72

		# Soft sketchbook paper grid dots
		for gx in range(36, int(size.x) - 20, 44):
			for gy in range(24, int(size.y) - 14, 44):
				draw_circle(Vector2(gx, gy), 2.0, Color(0.84, 0.80, 0.72, 0.45))

		if _completed:
			StorybookArt.draw_shape(self, _shape_key, c, s * 0.90, _shape_color, _t, false)
		else:
			# Subtle visual corridor band so children can clearly see the tracing track
			if _outline_poly.size() >= 3:
				var closed := _outline_poly.duplicate()
				closed.append(_outline_poly[0])
				var track_col := Color(0.98, 0.35, 0.32, 0.24) if _warn_flash > 0.0 else Color(0.32, 0.78, 0.56, 0.14 if _diff == "easy" else 0.08)
				draw_polyline(closed, track_col, _get_corridor_px() * 1.7, true)

			# Dotted/dashed guide outline
			var guide_alpha := 0.80 if _diff == "easy" else (0.58 if _diff == "medium" else 0.40)
			for i in range(_guide_pts.size()):
				var a := _guide_pts[i]
				var b := _guide_pts[(i + 1) % _guide_pts.size()]
				var hit := _hit_flags[i]
				var col := UiTheme.SUN_GOLD if hit else Color(0.45, 0.42, 0.38, guide_alpha)
				draw_line(a, a.lerp(b, 0.58), col, 7.0 if hit else 4.5, true)
				if _diff == "easy" or hit:
					draw_circle(a, 6.0 if hit else 4.5, UiTheme.SUN_GOLD if hit else Color(0.55, 0.52, 0.48, guide_alpha))

			# Bouncing green NEXT checkpoint beacon!
			var next_idx := _get_next_beacon_idx()
			if next_idx >= 0:
				var pulse := 1.0 + 0.18 * sin(_t * 6.5)
				draw_circle(_guide_pts[next_idx], 15.0 * pulse, Color(0.28, 0.80, 0.46, 0.35))
				draw_circle(_guide_pts[next_idx], 8.5, UiTheme.MINT)

		# Draw child's colorful crayon strokes on top
		for stroke in _strokes:
			var pts: PackedVector2Array = stroke["pts"]
			var col: Color = Color(0.92, 0.34, 0.32, 0.45) if bool(stroke["bad"]) else Color(stroke["color"])
			if pts.size() == 1:
				draw_circle(pts[0], 6.5, col)
			elif pts.size() >= 2:
				draw_polyline(pts, col, 13.0, true)
				draw_circle(pts[0], 6.5, col)
				draw_circle(pts[pts.size() - 1], 6.5, col)
