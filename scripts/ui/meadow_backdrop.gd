class_name MeadowBackdrop
extends Control
## Living storybook meadow background with sunlit sky, smiling sun, drifting clouds,
## rolling green hills, swaying flowers, and fluttering pastel butterflies.

var _time: float = 0.0
var _clouds: Array[Dictionary] = [
	{"x": 0.12, "y": 0.14, "scale": 1.0, "speed": 0.011},
	{"x": 0.46, "y": 0.09, "scale": 0.78, "speed": 0.008},
	{"x": 0.78, "y": 0.17, "scale": 1.12, "speed": 0.013},
]
var _flowers: Array[Dictionary] = [
	{"x": 0.08, "y": 0.88, "col": Color(1.0, 0.48, 0.62), "p": 0.2},
	{"x": 0.16, "y": 0.92, "col": Color(1.0, 0.84, 0.24), "p": 1.1},
	{"x": 0.27, "y": 0.86, "col": Color(0.68, 0.50, 0.98), "p": 2.3},
	{"x": 0.41, "y": 0.93, "col": Color(1.0, 0.60, 0.30), "p": 0.7},
	{"x": 0.62, "y": 0.89, "col": Color(1.0, 0.48, 0.62), "p": 1.9},
	{"x": 0.76, "y": 0.93, "col": Color(1.0, 0.84, 0.24), "p": 2.9},
	{"x": 0.88, "y": 0.87, "col": Color(0.50, 0.80, 1.0), "p": 0.4},
	{"x": 0.95, "y": 0.92, "col": Color(1.0, 0.56, 0.74), "p": 1.6},
]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	_time += delta
	for cl in _clouds:
		cl["x"] = fmod(float(cl["x"]) + float(cl["speed"]) * delta, 1.24)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 1.0 or h <= 1.0:
		return

	# Soft warm sky gradient bands
	var top_col := Color(0.46, 0.81, 0.99)
	var mid_col := Color(0.74, 0.93, 1.0)
	var bot_col := Color(0.96, 0.98, 0.88)
	var bands := 14
	for i in range(bands):
		var f0 := float(i) / float(bands)
		var f1 := float(i + 1) / float(bands)
		var col := top_col.lerp(mid_col, f0 * 1.4) if f0 < 0.7 else mid_col.lerp(bot_col, (f0 - 0.7) / 0.3)
		draw_rect(Rect2(0, h * f0 * 0.80, w, h * (f1 - f0) * 0.80 + 2.0), col)

	# Glowing smiling sun in upper right
	var sun_pos := Vector2(w * 0.88, h * 0.16)
	var sun_r := minf(w, h) * 0.085
	draw_circle(sun_pos, sun_r * 1.55, Color(1.0, 0.94, 0.62, 0.22))
	draw_circle(sun_pos, sun_r * 1.25, Color(1.0, 0.90, 0.42, 0.32))
	for i in range(12):
		var a := TAU * float(i) / 12.0 + _time * 0.22
		var p1 := sun_pos + Vector2(cos(a), sin(a)) * (sun_r * 1.08)
		var p2 := sun_pos + Vector2(cos(a), sin(a)) * (sun_r * 1.42)
		draw_line(p1, p2, Color(1.0, 0.82, 0.24, 0.85), 5.0, true)
	draw_circle(sun_pos, sun_r, Color(1.0, 0.86, 0.24))
	# Cute sun eyes & smile
	draw_circle(sun_pos + Vector2(-sun_r * 0.28, -sun_r * 0.12), sun_r * 0.09, Color(0.45, 0.28, 0.06))
	draw_circle(sun_pos + Vector2(sun_r * 0.28, -sun_r * 0.12), sun_r * 0.09, Color(0.45, 0.28, 0.06))
	draw_arc(sun_pos + Vector2(0, sun_r * 0.06), sun_r * 0.24, 0.15 * PI, 0.85 * PI, 12, Color(0.45, 0.28, 0.06), 3.0, true)

	# Soft pastel rainbow arc peeking in background
	var rb_center := Vector2(w * 0.22, h * 0.78)
	var rb_r := minf(w, h) * 0.52
	var rb_cols := [
		Color(1.0, 0.42, 0.42, 0.20),
		Color(1.0, 0.68, 0.26, 0.20),
		Color(1.0, 0.90, 0.30, 0.20),
		Color(0.42, 0.86, 0.50, 0.20),
		Color(0.36, 0.72, 0.98, 0.20),
		Color(0.72, 0.50, 0.98, 0.20),
	]
	for idx in range(rb_cols.size()):
		draw_arc(rb_center, rb_r - float(idx) * 14.0, PI * 1.05, PI * 1.95, 36, rb_cols[idx], 13.0, true)

	# Fluffy drifting clouds (solid pure white so overlapping puffs merge seamlessly)
	for cl in _clouds:
		var cx := (float(cl["x"]) - 0.12) * w
		var cy := float(cl["y"]) * h
		var cs := float(cl["scale"]) * minf(w, h) * 0.055
		var cc := Color(1.0, 1.0, 1.0, 1.0)
		draw_circle(Vector2(cx - cs * 0.9, cy + cs * 0.15), cs * 0.65, cc)
		draw_circle(Vector2(cx, cy - cs * 0.15), cs * 0.88, cc)
		draw_circle(Vector2(cx + cs * 0.9, cy + cs * 0.12), cs * 0.68, cc)
		draw_rect(Rect2(cx - cs * 0.9, cy + cs * 0.1, cs * 1.8, cs * 0.68), cc)

	# Rolling layered green storybook hills
	StorybookArt.draw_ellipse(self, Vector2(w * 0.25, h * 0.98), w * 0.52, h * 0.27, Color(0.52, 0.84, 0.42))
	StorybookArt.draw_ellipse(self, Vector2(w * 0.80, h * 0.96), w * 0.54, h * 0.25, Color(0.44, 0.79, 0.38))
	StorybookArt.draw_ellipse(self, Vector2(w * 0.52, h * 1.05), w * 0.72, h * 0.24, Color(0.38, 0.74, 0.34))

	# Gently swaying meadow flowers
	for fl in _flowers:
		var fx := float(fl["x"]) * w
		var fy := float(fl["y"]) * h
		var sway := sin(_time * 2.2 + float(fl["p"])) * 4.5
		draw_line(Vector2(fx, fy + 16.0), Vector2(fx + sway, fy), Color(0.22, 0.56, 0.20), 3.0, true)
		var fpos := Vector2(fx + sway, fy)
		for k in range(5):
			var a := TAU * float(k) / 5.0
			draw_circle(fpos + Vector2(cos(a), sin(a)) * 6.5, 5.2, fl["col"])
		draw_circle(fpos, 4.5, Color(1.0, 0.90, 0.30))

	# Two tiny fluttering meadow butterflies
	for b in range(2):
		var bx := fmod(0.2 + _time * (0.045 + b * 0.015) + b * 0.55, 1.1) * w - w * 0.05
		var by := h * (0.28 + b * 0.14) + sin(_time * 3.4 + b * 2.0) * 18.0
		var wing := 5.0 + 4.5 * absf(sin(_time * 11.0 + b * 1.7))
		var bcol := Color(1.0, 0.72, 0.86, 0.85) if b == 0 else Color(1.0, 0.88, 0.42, 0.85)
		StorybookArt.draw_ellipse(self, Vector2(bx - wing * 0.6, by), wing, 6.0, bcol)
		StorybookArt.draw_ellipse(self, Vector2(bx + wing * 0.6, by), wing, 6.0, bcol)
