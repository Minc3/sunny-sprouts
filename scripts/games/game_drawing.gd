class_name GameDrawing
extends MiniGameBase
## Mini-Game 10: Shape Tracer — Trace the dotted outline of simple shapes with colorful crayons!
## Easy: Big forgiving guide dots + green start star (Circle, Square, Triangle, Oval).
## Medium: Dashed outline across 6 shapes.
## Hard: Fainter outline & tighter accuracy across all 8 shapes!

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

	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.custom_minimum_size = Vector2(116, 48)
	UiTheme.style_pill_button(clear_btn, UiTheme.CREAM_WARM, UiTheme.WOOD, UiTheme.INK, 18, 20)
	clear_btn.pressed.connect(func():
		SfxManager.play("tap")
		_canvas.clear_drawing()
	)
	tools_vb.add_child(clear_btn)

	# Center sketchbook easel panel
	var easel := PanelContainer.new()
	easel.custom_minimum_size = Vector2(680, 410)
	easel.add_theme_stylebox_override("panel", UiTheme.make_panel(Color(1.0, 0.995, 0.97), UiTheme.WOOD, 28, 7, 12))
	hb.add_child(easel)

	var easel_vb := VBoxContainer.new()
	easel_vb.add_theme_constant_override("separation", 4)
	easel.add_child(easel_vb)

	var header_hb := HBoxContainer.new()
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hb.add_theme_constant_override("separation", 18)
	easel_vb.add_child(header_hb)

	_shape_lbl = Label.new()
	_shape_lbl.add_theme_font_size_override("font_size", 24)
	_shape_lbl.add_theme_color_override("font_color", UiTheme.INK)
	header_hb.add_child(_shape_lbl)

	_progress_lbl = Label.new()
	_progress_lbl.add_theme_font_size_override("font_size", 20)
	_progress_lbl.add_theme_color_override("font_color", UiTheme.MINT_DARK)
	header_hb.add_child(_progress_lbl)

	_canvas = _TraceCanvas.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.progress_changed.connect(func(pct: int):
		_progress_lbl.text = "%d%% traced" % pct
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
	_canvas.setup_shape(target, shape_col, diff)

	var prompt := "draw_" + target
	if with_intro:
		VoiceManager.speak_sequence(["intro_drawing", prompt], prompt)
	else:
		VoiceManager.speak(prompt, true)

func _on_shape_completed() -> void:
	if input_locked:
		return
	mark_round_won(["draw_yay"], _canvas.global_position + _canvas.size * 0.5, 1.5)

class _TraceCanvas extends Control:
	signal progress_changed(pct: int)
	signal shape_completed

	var crayon_color: Color = Color(0.24, 0.60, 0.96)
	var _shape_key: String = "circle"
	var _shape_color: Color = UiTheme.SKY
	var _diff: String = "easy"
	var _guide_pts: PackedVector2Array = PackedVector2Array()
	var _hit_flags: Array[bool] = []
	var _strokes: Array[Dictionary] = [] # [{"color": Color, "pts": PackedVector2Array}]
	var _drawing: bool = false
	var _completed: bool = false
	var _t: float = 0.0
	var _hit_count: int = 0
	var _last_chime_step: int = -1

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_CROSS
		clip_contents = true
		resized.connect(_rebuild_guide_points)

	func setup_shape(key: String, col: Color, diff: String) -> void:
		_shape_key = key
		_shape_color = col
		_diff = diff
		_completed = false
		_drawing = false
		_strokes.clear()
		_last_chime_step = -1
		_rebuild_guide_points()
		queue_redraw()

	func clear_drawing() -> void:
		if _completed:
			return
		_strokes.clear()
		_hit_count = 0
		_last_chime_step = -1
		for i in range(_hit_flags.size()):
			_hit_flags[i] = false
		progress_changed.emit(0)
		queue_redraw()

	func _rebuild_guide_points() -> void:
		var w := maxf(300.0, size.x)
		var h := maxf(240.0, size.y)
		var c := Vector2(w * 0.5, h * 0.5)
		var s := minf(w, h) * 0.72
		var poly := _shape_outline_pts(_shape_key, c, s)
		_guide_pts = _resample_closed_path(poly, 24)
		_hit_flags.clear()
		_hit_count = 0
		for _i in range(_guide_pts.size()):
			_hit_flags.append(false)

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
		if _completed:
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_drawing = true
				var pts := PackedVector2Array([event.position])
				_strokes.append({"color": crayon_color, "pts": pts})
				_check_hit(event.position)
				queue_redraw()
			else:
				_drawing = false
		elif event is InputEventMouseMotion and _drawing and not _strokes.is_empty():
			var stroke: Dictionary = _strokes[_strokes.size() - 1]
			var pts: PackedVector2Array = stroke["pts"]
			if pts.is_empty() or pts[pts.size() - 1].distance_to(event.position) >= 5.0:
				pts.append(event.position)
				stroke["pts"] = pts
				_check_hit(event.position)
				queue_redraw()

	func _check_hit(pos: Vector2) -> void:
		if _guide_pts.is_empty():
			return
		var tol := 44.0 if _diff == "easy" else (34.0 if _diff == "medium" else 26.0)
		var newly_hit := false
		for i in range(_guide_pts.size()):
			if not _hit_flags[i] and pos.distance_to(_guide_pts[i]) <= tol:
				_hit_flags[i] = true
				_hit_count += 1
				newly_hit = true
		if newly_hit:
			var ratio := float(_hit_count) / float(_guide_pts.size())
			var pct := mini(100, int(round(ratio * 100.0)))
			progress_changed.emit(pct)
			var note_step := int(ratio * 8.0)
			if note_step > _last_chime_step:
				_last_chime_step = note_step
				SfxManager.play_marimba_note(note_step * 2)
			var needed := 0.72 if _diff == "easy" else (0.78 if _diff == "medium" else 0.84)
			if ratio >= needed and not _completed:
				_completed = true
				_drawing = false
				progress_changed.emit(100)
				shape_completed.emit()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var s := minf(size.x, size.y) * 0.72

		# Soft sketchbook paper grid dots
		for gx in range(36, int(size.x) - 20, 44):
			for gy in range(28, int(size.y) - 16, 44):
				draw_circle(Vector2(gx, gy), 2.0, Color(0.84, 0.80, 0.72, 0.45))

		if _completed:
			StorybookArt.draw_shape(self, _shape_key, c, s * 0.90, _shape_color, _t, false)
		else:
			# Dotted/dashed guide outline
			var guide_alpha := 0.75 if _diff == "easy" else (0.55 if _diff == "medium" else 0.36)
			for i in range(_guide_pts.size()):
				var a := _guide_pts[i]
				var b := _guide_pts[(i + 1) % _guide_pts.size()]
				var hit := _hit_flags[i]
				var col := UiTheme.SUN_GOLD if hit else Color(0.45, 0.42, 0.38, guide_alpha)
				draw_line(a, a.lerp(b, 0.58), col, 7.0 if hit else 5.0, true)
				if _diff == "easy" or hit:
					draw_circle(a, 7.0 if hit else 5.5, UiTheme.SUN_GOLD if hit else Color(0.55, 0.52, 0.48, guide_alpha))

			# Bouncing green START beacon on the first untraced dot!
			for i in range(_guide_pts.size()):
				if not _hit_flags[i]:
					var pulse := 1.0 + 0.16 * sin(_t * 6.0)
					draw_circle(_guide_pts[i], 13.0 * pulse, Color(0.28, 0.80, 0.46, 0.35))
					draw_circle(_guide_pts[i], 8.5, UiTheme.MINT)
					break

		# Draw child's colorful crayon strokes on top!
		for stroke in _strokes:
			var pts: PackedVector2Array = stroke["pts"]
			var col: Color = stroke["color"]
			if pts.size() == 1:
				draw_circle(pts[0], 7.0, col)
			elif pts.size() >= 2:
				draw_polyline(pts, col, 14.0, true)
				draw_circle(pts[0], 7.0, col)
				draw_circle(pts[pts.size() - 1], 7.0, col)
