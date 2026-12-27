class_name StorybookArt
extends RefCounted
## High-craft procedural storybook vector illustration renderer for all 12 animals,
## 12 colorful learning items, and 8 friendly shapes with live blinking & animation.

const ANIMAL_NAMES := {
	"lion": "Lion",
	"elephant": "Elephant",
	"duck": "Duck",
	"frog": "Frog",
	"cow": "Cow",
	"cat": "Cat",
	"dog": "Dog",
	"pig": "Pig",
	"owl": "Owl",
	"monkey": "Monkey",
	"whale": "Whale",
	"penguin": "Penguin",
	"panda": "Panda",
	"bunny": "Bunny",
	"bear": "Bear",
	"giraffe": "Giraffe",
	"zebra": "Zebra",
	"tiger": "Tiger",
	"sheep": "Sheep",
	"horse": "Horse",
	"bee": "Bee",
	"turtle": "Turtle",
	"koala": "Koala",
	"fox": "Fox",
}

const ANIMAL_KEYS: Array[String] = [
	"lion", "elephant", "duck", "frog", "cow", "cat",
	"dog", "pig", "owl", "monkey", "whale", "penguin",
	"panda", "bunny", "bear", "giraffe", "zebra", "tiger",
	"sheep", "horse", "bee", "turtle", "koala", "fox",
]

const COLOR_DATA: Array[Dictionary] = [
	{"id": "red", "name": "Red", "color": Color(0.93, 0.25, 0.25), "item": "strawberry", "item_name": "Strawberry"},
	{"id": "orange", "name": "Orange", "color": Color(0.98, 0.55, 0.16), "item": "pumpkin", "item_name": "Pumpkin"},
	{"id": "yellow", "name": "Yellow", "color": Color(0.99, 0.82, 0.18), "item": "banana", "item_name": "Banana"},
	{"id": "green", "name": "Green", "color": Color(0.28, 0.74, 0.36), "item": "leaf", "item_name": "Leaf"},
	{"id": "blue", "name": "Blue", "color": Color(0.24, 0.56, 0.95), "item": "blueberry", "item_name": "Blueberry"},
	{"id": "purple", "name": "Purple", "color": Color(0.60, 0.34, 0.88), "item": "grapes", "item_name": "Grapes"},
	{"id": "pink", "name": "Pink", "color": Color(0.97, 0.48, 0.72), "item": "flower", "item_name": "Flower"},
	{"id": "brown", "name": "Brown", "color": Color(0.62, 0.40, 0.24), "item": "teddy", "item_name": "Teddy Bear"},
]

const SHAPE_DATA: Array[Dictionary] = [
	{"id": "circle", "name": "Circle", "color": Color(0.98, 0.44, 0.36)},
	{"id": "square", "name": "Square", "color": Color(0.28, 0.66, 0.96)},
	{"id": "triangle", "name": "Triangle", "color": Color(0.32, 0.78, 0.46)},
	{"id": "star", "name": "Star", "color": Color(1.0, 0.80, 0.18)},
	{"id": "heart", "name": "Heart", "color": Color(0.96, 0.38, 0.62)},
	{"id": "diamond", "name": "Diamond", "color": Color(0.64, 0.42, 0.94)},
	{"id": "oval", "name": "Oval", "color": Color(0.98, 0.60, 0.22)},
	{"id": "moon", "name": "Moon", "color": Color(0.96, 0.78, 0.28)},
]

static func _ellipse_pts(center: Vector2, rx: float, ry: float, segs: int = 28, rot: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segs)
	var c := cos(rot)
	var s := sin(rot)
	for i in range(segs):
		var a := TAU * float(i) / float(segs)
		var x := cos(a) * rx
		var y := sin(a) * ry
		pts[i] = center + Vector2(x * c - y * s, x * s + y * c)
	return pts

static func draw_ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, rot: float = 0.0) -> void:
	if rx < 1.0 or ry < 1.0:
		return
	ci.draw_colored_polygon(_ellipse_pts(center, rx, ry, 28, rot), color)

static func draw_ellipse_outline(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, width: float = 3.0, rot: float = 0.0) -> void:
	var pts := _ellipse_pts(center, rx, ry, 28, rot)
	pts.append(pts[0])
	ci.draw_polyline(pts, color, width, true)

static func _is_blinking(t: float, phase: float) -> bool:
	var cycle := fmod(t + phase, 3.6)
	return cycle > 3.44

static func _draw_cute_eyes(ci: CanvasItem, c: Vector2, s: float, spread: float, y_off: float, t: float, phase: float, eye_r: float = 0.075) -> void:
	var blink := _is_blinking(t, phase)
	var left := c + Vector2(-spread * s, y_off * s)
	var right := c + Vector2(spread * s, y_off * s)
	var dark := Color(0.14, 0.11, 0.10)
	if blink:
		ci.draw_arc(left, eye_r * s, 0.15 * PI, 0.85 * PI, 10, dark, maxf(2.4, s * 0.03), true)
		ci.draw_arc(right, eye_r * s, 0.15 * PI, 0.85 * PI, 10, dark, maxf(2.4, s * 0.03), true)
	else:
		ci.draw_circle(left, eye_r * s, dark)
		ci.draw_circle(right, eye_r * s, dark)
		ci.draw_circle(left + Vector2(-eye_r * 0.32, -eye_r * 0.32) * s, eye_r * 0.36 * s, Color.WHITE)
		ci.draw_circle(right + Vector2(-eye_r * 0.32, -eye_r * 0.32) * s, eye_r * 0.36 * s, Color.WHITE)
		ci.draw_circle(left + Vector2(eye_r * 0.28, eye_r * 0.28) * s, eye_r * 0.16 * s, Color(1, 1, 1, 0.7))
		ci.draw_circle(right + Vector2(eye_r * 0.28, eye_r * 0.28) * s, eye_r * 0.16 * s, Color(1, 1, 1, 0.7))

static func _draw_cheeks(ci: CanvasItem, c: Vector2, s: float, spread: float, y_off: float, col: Color = Color(1.0, 0.56, 0.62, 0.55)) -> void:
	draw_ellipse(ci, c + Vector2(-spread * s, y_off * s), 0.10 * s, 0.062 * s, col)
	draw_ellipse(ci, c + Vector2(spread * s, y_off * s), 0.10 * s, 0.062 * s, col)

static func _draw_smile(ci: CanvasItem, pos: Vector2, r: float, w: float, col: Color = Color(0.18, 0.13, 0.11)) -> void:
	ci.draw_arc(pos, r, 0.15 * PI, 0.85 * PI, 14, col, maxf(2.4, w), true)

static func draw_illustration(ci: CanvasItem, kind: String, key: String, center: Vector2, radius: float, t: float = 0.0, silhouette: bool = false, phase: float = 0.0) -> void:
	if silhouette:
		# Draw soft shadow silhouette for puzzles or locked stickers
		if kind == "shape":
			draw_shape(ci, key, center, radius, Color(0.28, 0.24, 0.22, 0.26), t, true)
			return
		draw_ellipse(ci, center, radius * 0.76, radius * 0.76, Color(0.25, 0.22, 0.20, 0.22))
		return
	match kind:
		"animal":
			draw_animal(ci, key, center, radius, t, phase)
		"item":
			draw_item(ci, key, center, radius, t, phase)
		"habitat":
			draw_habitat(ci, key, center, radius, t)
		"shape":
			var col := Color(0.98, 0.44, 0.36)
			for sd in SHAPE_DATA:
				if sd["id"] == key:
					col = sd["color"]
					break
			draw_shape(ci, key, center, radius, col, t, false)

static func draw_animal(ci: CanvasItem, key: String, c: Vector2, s: float, t: float = 0.0, phase: float = 0.0) -> void:
	var bob := Vector2(0, sin(t * 2.6 + phase) * s * 0.035)
	var p := c + bob
	var ink := Color(0.20, 0.15, 0.12)
	var lw := maxf(2.2, s * 0.028)

	# Soft ground shadow
	draw_ellipse(ci, c + Vector2(0, s * 0.76), s * 0.56, s * 0.12, Color(0.18, 0.15, 0.12, 0.13))

	match key:
		"lion":
			# Fluffy scalloped mane
			var mane_col := Color(0.84, 0.42, 0.12)
			var mane_hi := Color(0.92, 0.52, 0.16)
			for i in range(12):
				var a := TAU * float(i) / 12.0 + sin(t * 2.0 + phase) * 0.03
				var mp := p + Vector2(cos(a), sin(a)) * s * 0.54
				ci.draw_circle(mp, s * 0.25, mane_col if i % 2 == 0 else mane_hi)
			# Ears
			ci.draw_circle(p + Vector2(-0.36, -0.36) * s, 0.16 * s, Color(0.96, 0.72, 0.24))
			ci.draw_circle(p + Vector2(0.36, -0.36) * s, 0.16 * s, Color(0.96, 0.72, 0.24))
			ci.draw_circle(p + Vector2(-0.36, -0.36) * s, 0.09 * s, Color(0.98, 0.62, 0.62))
			ci.draw_circle(p + Vector2(0.36, -0.36) * s, 0.09 * s, Color(0.98, 0.62, 0.62))
			# Face
			ci.draw_circle(p, 0.48 * s, Color(0.98, 0.76, 0.28))
			draw_ellipse(ci, p + Vector2(0, 0.14 * s), 0.26 * s, 0.19 * s, Color(1.0, 0.92, 0.72))
			_draw_cute_eyes(ci, p, s, 0.18, -0.06, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.08)
			# Nose + smile
			var nose := PackedVector2Array([
				p + Vector2(-0.09, 0.04) * s,
				p + Vector2(0.09, 0.04) * s,
				p + Vector2(0.0, 0.13) * s,
			])
			ci.draw_colored_polygon(nose, Color(0.45, 0.22, 0.14))
			ci.draw_line(p + Vector2(0, 0.12) * s, p + Vector2(0, 0.20) * s, ink, lw)
			_draw_smile(ci, p + Vector2(-0.07, 0.17) * s, 0.08 * s, lw)
			_draw_smile(ci, p + Vector2(0.07, 0.17) * s, 0.08 * s, lw)

		"elephant":
			var ear_wiggle := sin(t * 3.0 + phase) * 0.08
			var grey := Color(0.62, 0.72, 0.82)
			var grey_d := Color(0.50, 0.60, 0.72)
			# Big floppy ears
			draw_ellipse(ci, p + Vector2(-0.52, -0.02) * s, 0.34 * s, 0.42 * s, grey_d, -0.18 + ear_wiggle)
			draw_ellipse(ci, p + Vector2(0.52, -0.02) * s, 0.34 * s, 0.42 * s, grey_d, 0.18 - ear_wiggle)
			draw_ellipse(ci, p + Vector2(-0.50, 0.02) * s, 0.22 * s, 0.28 * s, Color(0.95, 0.72, 0.78), -0.18 + ear_wiggle)
			draw_ellipse(ci, p + Vector2(0.50, 0.02) * s, 0.22 * s, 0.28 * s, Color(0.95, 0.72, 0.78), 0.18 - ear_wiggle)
			# Head
			ci.draw_circle(p + Vector2(0, -0.04) * s, 0.48 * s, grey)
			# Cute curved trunk
			var trunk_pts := PackedVector2Array([
				p + Vector2(-0.11, 0.08) * s,
				p + Vector2(0.11, 0.08) * s,
				p + Vector2(0.14, 0.46) * s,
				p + Vector2(0.28, 0.56) * s,
				p + Vector2(0.20, 0.68) * s,
				p + Vector2(0.02, 0.58) * s,
				p + Vector2(-0.08, 0.42) * s,
			])
			ci.draw_colored_polygon(trunk_pts, grey.lightened(0.06))
			# Little ivory tusks
			var tusk_l := PackedVector2Array([p + Vector2(-0.22, 0.18) * s, p + Vector2(-0.13, 0.22) * s, p + Vector2(-0.26, 0.36) * s])
			var tusk_r := PackedVector2Array([p + Vector2(0.22, 0.18) * s, p + Vector2(0.13, 0.22) * s, p + Vector2(0.26, 0.36) * s])
			ci.draw_colored_polygon(tusk_l, Color(1.0, 0.98, 0.90))
			ci.draw_colored_polygon(tusk_r, Color(1.0, 0.98, 0.90))
			_draw_cute_eyes(ci, p, s, 0.20, -0.10, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.30, 0.06)

		"duck":
			var yel := Color(1.0, 0.85, 0.20)
			var yel_d := Color(0.94, 0.74, 0.10)
			# Little wing flap
			var wing_r := sin(t * 5.0 + phase) * 0.16
			draw_ellipse(ci, p + Vector2(-0.46, 0.24) * s, 0.22 * s, 0.14 * s, yel_d, -0.3 + wing_r)
			draw_ellipse(ci, p + Vector2(0.46, 0.24) * s, 0.22 * s, 0.14 * s, yel_d, 0.3 - wing_r)
			# Body & head
			draw_ellipse(ci, p + Vector2(0, 0.28) * s, 0.46 * s, 0.36 * s, yel)
			ci.draw_circle(p + Vector2(0, -0.18) * s, 0.40 * s, yel)
			# Cute hair tuft
			draw_ellipse(ci, p + Vector2(-0.04, -0.60) * s, 0.08 * s, 0.13 * s, yel, -0.3)
			draw_ellipse(ci, p + Vector2(0.06, -0.58) * s, 0.07 * s, 0.11 * s, yel, 0.25)
			# Orange beak
			draw_ellipse(ci, p + Vector2(0, -0.04) * s, 0.22 * s, 0.11 * s, Color(0.98, 0.50, 0.12))
			ci.draw_arc(p + Vector2(0, -0.05) * s, 0.15 * s, 0.15 * PI, 0.85 * PI, 10, Color(0.68, 0.28, 0.04), lw, true)
			_draw_cute_eyes(ci, p, s, 0.16, -0.24, t, phase, 0.068)
			_draw_cheeks(ci, p, s, 0.26, -0.10)

		"frog":
			var grn := Color(0.36, 0.80, 0.34)
			var grn_l := Color(0.76, 0.94, 0.62)
			# Big pop-up eye bumps
			ci.draw_circle(p + Vector2(-0.28, -0.38) * s, 0.21 * s, grn)
			ci.draw_circle(p + Vector2(0.28, -0.38) * s, 0.21 * s, grn)
			ci.draw_circle(p + Vector2(-0.28, -0.38) * s, 0.15 * s, Color.WHITE)
			ci.draw_circle(p + Vector2(0.28, -0.38) * s, 0.15 * s, Color.WHITE)
			# Wide cheerful face & belly
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.58 * s, 0.44 * s, grn)
			draw_ellipse(ci, p + Vector2(0, 0.26) * s, 0.38 * s, 0.22 * s, grn_l)
			# Pupils inside big eyes
			_draw_cute_eyes(ci, p, s, 0.28, -0.38, t, phase, 0.085)
			_draw_cheeks(ci, p, s, 0.36, 0.04)
			# Big wide frog grin
			ci.draw_arc(p + Vector2(0, 0.02) * s, 0.28 * s, 0.12 * PI, 0.88 * PI, 16, Color(0.14, 0.34, 0.12), lw * 1.15, true)

		"cow":
			var white := Color(0.99, 0.98, 0.95)
			var spot := Color(0.24, 0.20, 0.19)
			# Little golden horns
			draw_ellipse(ci, p + Vector2(-0.28, -0.46) * s, 0.09 * s, 0.16 * s, Color(0.94, 0.80, 0.48), -0.35)
			draw_ellipse(ci, p + Vector2(0.28, -0.46) * s, 0.09 * s, 0.16 * s, Color(0.94, 0.80, 0.48), 0.35)
			# Floppy cow ears
			draw_ellipse(ci, p + Vector2(-0.50, -0.22) * s, 0.22 * s, 0.11 * s, white, -0.35)
			draw_ellipse(ci, p + Vector2(0.50, -0.22) * s, 0.22 * s, 0.11 * s, white, 0.35)
			draw_ellipse(ci, p + Vector2(-0.48, -0.22) * s, 0.14 * s, 0.06 * s, Color(0.98, 0.72, 0.78), -0.35)
			draw_ellipse(ci, p + Vector2(0.48, -0.22) * s, 0.14 * s, 0.06 * s, Color(0.98, 0.72, 0.78), 0.35)
			# Head + spots
			draw_ellipse(ci, p + Vector2(0, -0.02) * s, 0.48 * s, 0.46 * s, white)
			draw_ellipse(ci, p + Vector2(-0.22, -0.22) * s, 0.18 * s, 0.14 * s, spot, -0.3)
			draw_ellipse(ci, p + Vector2(0.26, -0.10) * s, 0.13 * s, 0.15 * s, spot, 0.4)
			# Big soft pink snout
			draw_ellipse(ci, p + Vector2(0, 0.22) * s, 0.38 * s, 0.24 * s, Color(0.99, 0.75, 0.78))
			draw_ellipse(ci, p + Vector2(-0.14, 0.18) * s, 0.06 * s, 0.045 * s, Color(0.62, 0.32, 0.38))
			draw_ellipse(ci, p + Vector2(0.14, 0.18) * s, 0.06 * s, 0.045 * s, Color(0.62, 0.32, 0.38))
			_draw_smile(ci, p + Vector2(0, 0.25) * s, 0.13 * s, lw)
			_draw_cute_eyes(ci, p, s, 0.18, -0.12, t, phase, 0.068)

		"cat":
			var peach := Color(0.98, 0.66, 0.34)
			var stripe := Color(0.84, 0.46, 0.16)
			# Pointy ears
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.44, -0.14) * s, p + Vector2(-0.36, -0.60) * s, p + Vector2(-0.08, -0.38) * s]), peach)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.44, -0.14) * s, p + Vector2(0.36, -0.60) * s, p + Vector2(0.08, -0.38) * s]), peach)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.38, -0.20) * s, p + Vector2(-0.33, -0.48) * s, p + Vector2(-0.15, -0.36) * s]), Color(0.99, 0.72, 0.78))
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.38, -0.20) * s, p + Vector2(0.33, -0.48) * s, p + Vector2(0.15, -0.36) * s]), Color(0.99, 0.72, 0.78))
			# Head
			draw_ellipse(ci, p + Vector2(0, 0.04) * s, 0.50 * s, 0.44 * s, peach)
			# Forehead tabby stripes
			draw_ellipse(ci, p + Vector2(0, -0.30) * s, 0.05 * s, 0.10 * s, stripe)
			draw_ellipse(ci, p + Vector2(-0.12, -0.28) * s, 0.04 * s, 0.08 * s, stripe, -0.2)
			draw_ellipse(ci, p + Vector2(0.12, -0.28) * s, 0.04 * s, 0.08 * s, stripe, 0.2)
			_draw_cute_eyes(ci, p, s, 0.18, -0.02, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.10)
			# Whiskers
			for side in [-1.0, 1.0]:
				ci.draw_line(p + Vector2(side * 0.26, 0.10) * s, p + Vector2(side * 0.56, 0.05) * s, ink, lw * 0.75)
				ci.draw_line(p + Vector2(side * 0.26, 0.16) * s, p + Vector2(side * 0.56, 0.18) * s, ink, lw * 0.75)
			# Pink triangle nose + cat smile
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.07, 0.08) * s, p + Vector2(0.07, 0.08) * s, p + Vector2(0, 0.15) * s]), Color(0.96, 0.48, 0.58))
			_draw_smile(ci, p + Vector2(-0.07, 0.16) * s, 0.07 * s, lw)
			_draw_smile(ci, p + Vector2(0.07, 0.16) * s, 0.07 * s, lw)

		"dog":
			var tan := Color(0.84, 0.62, 0.36)
			var ear_col := Color(0.56, 0.34, 0.18)
			var flop := sin(t * 3.5 + phase) * 0.08
			# Floppy puppy ears
			draw_ellipse(ci, p + Vector2(-0.48, 0.04) * s, 0.18 * s, 0.36 * s, ear_col, 0.22 + flop)
			draw_ellipse(ci, p + Vector2(0.48, 0.04) * s, 0.18 * s, 0.36 * s, ear_col, -0.22 - flop)
			# Head + cream muzzle + eye patch
			ci.draw_circle(p, 0.48 * s, tan)
			ci.draw_circle(p + Vector2(-0.18, -0.06) * s, 0.17 * s, ear_col)
			draw_ellipse(ci, p + Vector2(0, 0.18) * s, 0.28 * s, 0.22 * s, Color(0.99, 0.94, 0.84))
			# Happy pink tongue
			draw_ellipse(ci, p + Vector2(0, 0.34) * s, 0.09 * s, 0.12 * s, Color(0.98, 0.46, 0.56))
			_draw_cute_eyes(ci, p, s, 0.18, -0.06, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.10)
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.11 * s, 0.08 * s, ink)
			_draw_smile(ci, p + Vector2(-0.08, 0.18) * s, 0.08 * s, lw)
			_draw_smile(ci, p + Vector2(0.08, 0.18) * s, 0.08 * s, lw)

		"pig":
			var pnk := Color(0.99, 0.72, 0.80)
			var pnk_d := Color(0.94, 0.54, 0.68)
			# Floppy triangular ears
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.46, -0.20) * s, p + Vector2(-0.42, -0.58) * s, p + Vector2(-0.12, -0.40) * s]), pnk_d)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.46, -0.20) * s, p + Vector2(0.42, -0.58) * s, p + Vector2(0.12, -0.40) * s]), pnk_d)
			# Round piggy face
			ci.draw_circle(p + Vector2(0, 0.02) * s, 0.50 * s, pnk)
			# Big round snout
			draw_ellipse(ci, p + Vector2(0, 0.14) * s, 0.24 * s, 0.17 * s, pnk_d)
			draw_ellipse(ci, p + Vector2(-0.08, 0.14) * s, 0.045 * s, 0.065 * s, Color(0.58, 0.24, 0.36))
			draw_ellipse(ci, p + Vector2(0.08, 0.14) * s, 0.045 * s, 0.065 * s, Color(0.58, 0.24, 0.36))
			_draw_cute_eyes(ci, p, s, 0.20, -0.10, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.32, 0.08, Color(0.98, 0.46, 0.60, 0.5))
			_draw_smile(ci, p + Vector2(0, 0.30) * s, 0.12 * s, lw)

		"owl":
			var brn := Color(0.56, 0.38, 0.26)
			var cream := Color(0.96, 0.90, 0.76)
			# Ear tufts
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.42, -0.26) * s, p + Vector2(-0.46, -0.58) * s, p + Vector2(-0.18, -0.42) * s]), brn)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.42, -0.26) * s, p + Vector2(0.46, -0.58) * s, p + Vector2(0.18, -0.42) * s]), brn)
			# Plump oval body & wings
			draw_ellipse(ci, p + Vector2(-0.44, 0.16) * s, 0.18 * s, 0.30 * s, brn.darkened(0.14), 0.22)
			draw_ellipse(ci, p + Vector2(0.44, 0.16) * s, 0.18 * s, 0.30 * s, brn.darkened(0.14), -0.22)
			draw_ellipse(ci, p + Vector2(0, 0.04) * s, 0.46 * s, 0.52 * s, brn)
			draw_ellipse(ci, p + Vector2(0, 0.24) * s, 0.30 * s, 0.28 * s, cream)
			# Big white eye discs
			ci.draw_circle(p + Vector2(-0.19, -0.12) * s, 0.20 * s, Color.WHITE)
			ci.draw_circle(p + Vector2(0.19, -0.12) * s, 0.20 * s, Color.WHITE)
			_draw_cute_eyes(ci, p, s, 0.19, -0.12, t, phase, 0.095)
			# Golden diamond beak
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -0.04) * s, p + Vector2(0.10, 0.06) * s, p + Vector2(0, 0.16) * s, p + Vector2(-0.10, 0.06) * s]), Color(0.98, 0.72, 0.18))

		"monkey":
			var fur := Color(0.55, 0.34, 0.18)
			var face := Color(0.96, 0.80, 0.62)
			# Big round monkey ears
			ci.draw_circle(p + Vector2(-0.48, -0.02) * s, 0.18 * s, fur)
			ci.draw_circle(p + Vector2(0.48, -0.02) * s, 0.18 * s, fur)
			ci.draw_circle(p + Vector2(-0.48, -0.02) * s, 0.11 * s, face)
			ci.draw_circle(p + Vector2(0.48, -0.02) * s, 0.11 * s, face)
			# Head + hair swirl
			ci.draw_circle(p, 0.48 * s, fur)
			draw_ellipse(ci, p + Vector2(0, -0.50) * s, 0.10 * s, 0.14 * s, fur, 0.35)
			# Heart-shaped inner face mask
			ci.draw_circle(p + Vector2(-0.16, -0.10) * s, 0.22 * s, face)
			ci.draw_circle(p + Vector2(0.16, -0.10) * s, 0.22 * s, face)
			draw_ellipse(ci, p + Vector2(0, 0.16) * s, 0.36 * s, 0.26 * s, face)
			_draw_cute_eyes(ci, p, s, 0.17, -0.10, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.06)
			ci.draw_circle(p + Vector2(-0.04, 0.06) * s, 0.026 * s, ink)
			ci.draw_circle(p + Vector2(0.04, 0.06) * s, 0.026 * s, ink)
			_draw_smile(ci, p + Vector2(0, 0.12) * s, 0.18 * s, lw)

		"whale":
			var blue := Color(0.24, 0.62, 0.94)
			var belly := Color(0.84, 0.95, 1.0)
			# Water spout droplets on top!
			var spout_bob := sin(t * 4.5 + phase) * 0.05 * s
			ci.draw_line(p + Vector2(0, -0.44) * s, p + Vector2(0, -0.64) * s + Vector2(0, spout_bob), Color(0.55, 0.88, 1.0), lw * 1.4)
			ci.draw_circle(p + Vector2(-0.14, -0.66) * s + Vector2(0, spout_bob), 0.075 * s, Color(0.55, 0.88, 1.0))
			ci.draw_circle(p + Vector2(0.14, -0.66) * s + Vector2(0, spout_bob), 0.075 * s, Color(0.55, 0.88, 1.0))
			# Cute flippers + tail
			draw_ellipse(ci, p + Vector2(-0.54, 0.18) * s, 0.20 * s, 0.11 * s, blue.darkened(0.12), -0.4)
			draw_ellipse(ci, p + Vector2(0.54, 0.18) * s, 0.20 * s, 0.11 * s, blue.darkened(0.12), 0.4)
			# Plump whale body
			draw_ellipse(ci, p + Vector2(0, 0.04) * s, 0.56 * s, 0.46 * s, blue)
			draw_ellipse(ci, p + Vector2(0, 0.28) * s, 0.42 * s, 0.20 * s, belly)
			_draw_cute_eyes(ci, p, s, 0.24, -0.04, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.34, 0.10)
			_draw_smile(ci, p + Vector2(0, 0.12) * s, 0.18 * s, lw)

		"penguin":
			var navy := Color(0.18, 0.24, 0.34)
			var snow := Color(0.98, 0.99, 1.0)
			var flap := sin(t * 4.0 + phase) * 0.14
			# Little orange feet
			draw_ellipse(ci, p + Vector2(-0.20, 0.54) * s, 0.14 * s, 0.07 * s, Color(0.98, 0.54, 0.14))
			draw_ellipse(ci, p + Vector2(0.20, 0.54) * s, 0.14 * s, 0.07 * s, Color(0.98, 0.54, 0.14))
			# Wings
			draw_ellipse(ci, p + Vector2(-0.46, 0.12) * s, 0.15 * s, 0.30 * s, navy, 0.25 + flap)
			draw_ellipse(ci, p + Vector2(0.46, 0.12) * s, 0.15 * s, 0.30 * s, navy, -0.25 - flap)
			# Body + white face/belly
			draw_ellipse(ci, p + Vector2(0, 0.04) * s, 0.44 * s, 0.52 * s, navy)
			draw_ellipse(ci, p + Vector2(0, 0.16) * s, 0.32 * s, 0.36 * s, snow)
			ci.draw_circle(p + Vector2(-0.14, -0.14) * s, 0.18 * s, snow)
			ci.draw_circle(p + Vector2(0.14, -0.14) * s, 0.18 * s, snow)
			_draw_cute_eyes(ci, p, s, 0.16, -0.14, t, phase, 0.068)
			_draw_cheeks(ci, p, s, 0.26, -0.02)
			# Cute orange beak
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.12, -0.04) * s, p + Vector2(0.12, -0.04) * s, p + Vector2(0, 0.10) * s]), Color(0.98, 0.58, 0.12))

		"panda":
			var dark := Color(0.16, 0.16, 0.20)
			var snow := Color(0.99, 0.99, 0.98)
			ci.draw_circle(p + Vector2(-0.36, -0.38) * s, 0.19 * s, dark)
			ci.draw_circle(p + Vector2(0.36, -0.38) * s, 0.19 * s, dark)
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.52 * s, 0.46 * s, snow)
			draw_ellipse_outline(ci, p + Vector2(0, 0.02) * s, 0.52 * s, 0.46 * s, Color(0.84, 0.84, 0.86), lw * 0.7)
			draw_ellipse(ci, p + Vector2(-0.20, -0.04) * s, 0.15 * s, 0.18 * s, dark, -0.25)
			draw_ellipse(ci, p + Vector2(0.20, -0.04) * s, 0.15 * s, 0.18 * s, dark, 0.25)
			# Bright sparkle eyes on dark panda patches
			var blink := _is_blinking(t, phase)
			if blink:
				ci.draw_arc(p + Vector2(-0.20, -0.04) * s, 0.07 * s, 0.15 * PI, 0.85 * PI, 10, Color.WHITE, lw, true)
				ci.draw_arc(p + Vector2(0.20, -0.04) * s, 0.07 * s, 0.15 * PI, 0.85 * PI, 10, Color.WHITE, lw, true)
			else:
				ci.draw_circle(p + Vector2(-0.20, -0.04) * s, 0.075 * s, Color.WHITE)
				ci.draw_circle(p + Vector2(0.20, -0.04) * s, 0.075 * s, Color.WHITE)
				ci.draw_circle(p + Vector2(-0.19, -0.04) * s, 0.045 * s, dark)
				ci.draw_circle(p + Vector2(0.19, -0.04) * s, 0.045 * s, dark)
				ci.draw_circle(p + Vector2(-0.21, -0.06) * s, 0.02 * s, Color.WHITE)
				ci.draw_circle(p + Vector2(0.17, -0.06) * s, 0.02 * s, Color.WHITE)
			_draw_cheeks(ci, p, s, 0.30, 0.12)
			draw_ellipse(ci, p + Vector2(0, 0.10) * s, 0.10 * s, 0.068 * s, dark)
			_draw_smile(ci, p + Vector2(-0.07, 0.18) * s, 0.07 * s, lw)
			_draw_smile(ci, p + Vector2(0.07, 0.18) * s, 0.07 * s, lw)

		"bunny":
			var fur := Color(0.98, 0.96, 0.94)
			var pnk := Color(0.99, 0.72, 0.80)
			var ear_w := sin(t * 4.0 + phase) * 0.08
			draw_ellipse(ci, p + Vector2(-0.22, -0.46) * s, 0.14 * s, 0.36 * s, fur, -0.14 + ear_w)
			draw_ellipse(ci, p + Vector2(0.22, -0.46) * s, 0.14 * s, 0.36 * s, fur, 0.14 - ear_w)
			draw_ellipse(ci, p + Vector2(-0.22, -0.46) * s, 0.08 * s, 0.25 * s, pnk, -0.14 + ear_w)
			draw_ellipse(ci, p + Vector2(0.22, -0.46) * s, 0.08 * s, 0.25 * s, pnk, 0.14 - ear_w)
			draw_ellipse(ci, p + Vector2(0, 0.10) * s, 0.48 * s, 0.42 * s, fur)
			draw_ellipse_outline(ci, p + Vector2(0, 0.10) * s, 0.48 * s, 0.42 * s, Color(0.84, 0.80, 0.76), lw * 0.7)
			_draw_cute_eyes(ci, p, s, 0.18, 0.04, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.16)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.07, 0.12) * s, p + Vector2(0.07, 0.12) * s, p + Vector2(0, 0.19) * s]), Color(0.96, 0.52, 0.64))
			_draw_smile(ci, p + Vector2(-0.07, 0.22) * s, 0.07 * s, lw)
			_draw_smile(ci, p + Vector2(0.07, 0.22) * s, 0.07 * s, lw)

		"bear":
			var brn := Color(0.54, 0.34, 0.20)
			var tan := Color(0.88, 0.72, 0.54)
			ci.draw_circle(p + Vector2(-0.38, -0.36) * s, 0.18 * s, brn)
			ci.draw_circle(p + Vector2(0.38, -0.36) * s, 0.18 * s, brn)
			ci.draw_circle(p + Vector2(-0.38, -0.36) * s, 0.10 * s, tan)
			ci.draw_circle(p + Vector2(0.38, -0.36) * s, 0.10 * s, tan)
			ci.draw_circle(p + Vector2(0, 0.02) * s, 0.50 * s, brn)
			draw_ellipse(ci, p + Vector2(0, 0.16) * s, 0.26 * s, 0.20 * s, tan)
			_draw_cute_eyes(ci, p, s, 0.18, -0.06, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.30, 0.08)
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.11 * s, 0.075 * s, ink)
			_draw_smile(ci, p + Vector2(0, 0.18) * s, 0.12 * s, lw)

		"giraffe":
			var gold := Color(0.98, 0.78, 0.26)
			var spot := Color(0.76, 0.42, 0.14)
			# Little giraffe ossicones (horns)
			ci.draw_line(p + Vector2(-0.18, -0.36) * s, p + Vector2(-0.22, -0.60) * s, gold, lw * 2.0)
			ci.draw_line(p + Vector2(0.18, -0.36) * s, p + Vector2(0.22, -0.60) * s, gold, lw * 2.0)
			ci.draw_circle(p + Vector2(-0.22, -0.62) * s, 0.085 * s, spot)
			ci.draw_circle(p + Vector2(0.22, -0.62) * s, 0.085 * s, spot)
			# Ears
			draw_ellipse(ci, p + Vector2(-0.46, -0.26) * s, 0.20 * s, 0.10 * s, gold, -0.3)
			draw_ellipse(ci, p + Vector2(0.46, -0.26) * s, 0.20 * s, 0.10 * s, gold, 0.3)
			# Neck & head
			draw_ellipse(ci, p + Vector2(0, 0.42) * s, 0.26 * s, 0.30 * s, gold)
			draw_ellipse(ci, p + Vector2(0, -0.02) * s, 0.42 * s, 0.44 * s, gold)
			# Cute giraffe spots
			ci.draw_circle(p + Vector2(-0.20, -0.26) * s, 0.08 * s, spot)
			ci.draw_circle(p + Vector2(0.22, -0.20) * s, 0.07 * s, spot)
			ci.draw_circle(p + Vector2(-0.08, 0.46) * s, 0.07 * s, spot)
			ci.draw_circle(p + Vector2(0.12, 0.52) * s, 0.06 * s, spot)
			# Snout
			draw_ellipse(ci, p + Vector2(0, 0.20) * s, 0.30 * s, 0.20 * s, Color(1.0, 0.90, 0.66))
			_draw_cute_eyes(ci, p, s, 0.18, -0.06, t, phase, 0.068)
			_draw_cheeks(ci, p, s, 0.28, 0.08)
			ci.draw_circle(p + Vector2(-0.09, 0.16) * s, 0.032 * s, spot)
			ci.draw_circle(p + Vector2(0.09, 0.16) * s, 0.032 * s, spot)
			_draw_smile(ci, p + Vector2(0, 0.22) * s, 0.12 * s, lw)

		"zebra":
			var white := Color(0.99, 0.99, 0.99)
			var dark := Color(0.16, 0.16, 0.20)
			# Tufty mane on top
			for mx in [-0.14, -0.05, 0.05, 0.14]:
				draw_ellipse(ci, p + Vector2(mx, -0.52) * s, 0.05 * s, 0.12 * s, dark, mx * 1.4)
			# Ears
			draw_ellipse(ci, p + Vector2(-0.38, -0.38) * s, 0.12 * s, 0.20 * s, white, -0.35)
			draw_ellipse(ci, p + Vector2(0.38, -0.38) * s, 0.12 * s, 0.20 * s, white, 0.35)
			# Face oval
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.44 * s, 0.48 * s, white)
			draw_ellipse_outline(ci, p + Vector2(0, 0.02) * s, 0.44 * s, 0.48 * s, Color(0.80, 0.80, 0.84), lw * 0.7)
			# Bold zebra stripes on forehead & cheeks
			draw_ellipse(ci, p + Vector2(0, -0.32) * s, 0.05 * s, 0.14 * s, dark)
			draw_ellipse(ci, p + Vector2(-0.34, -0.10) * s, 0.12 * s, 0.045 * s, dark, 0.2)
			draw_ellipse(ci, p + Vector2(0.34, -0.10) * s, 0.12 * s, 0.045 * s, dark, -0.2)
			draw_ellipse(ci, p + Vector2(-0.34, 0.05) * s, 0.12 * s, 0.045 * s, dark, -0.1)
			draw_ellipse(ci, p + Vector2(0.34, 0.05) * s, 0.12 * s, 0.045 * s, dark, 0.1)
			# Dark grey muzzle
			draw_ellipse(ci, p + Vector2(0, 0.26) * s, 0.30 * s, 0.20 * s, Color(0.34, 0.34, 0.38))
			_draw_cute_eyes(ci, p, s, 0.17, -0.06, t, phase, 0.068)
			ci.draw_circle(p + Vector2(-0.10, 0.22) * s, 0.036 * s, dark)
			ci.draw_circle(p + Vector2(0.10, 0.22) * s, 0.036 * s, dark)
			_draw_smile(ci, p + Vector2(0, 0.27) * s, 0.12 * s, lw, Color.WHITE)

		"tiger":
			var org := Color(0.98, 0.56, 0.14)
			var dark := Color(0.18, 0.13, 0.10)
			ci.draw_circle(p + Vector2(-0.38, -0.36) * s, 0.16 * s, org)
			ci.draw_circle(p + Vector2(0.38, -0.36) * s, 0.16 * s, org)
			ci.draw_circle(p + Vector2(-0.38, -0.36) * s, 0.09 * s, Color(0.99, 0.78, 0.76))
			ci.draw_circle(p + Vector2(0.38, -0.36) * s, 0.09 * s, Color(0.99, 0.78, 0.76))
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.52 * s, 0.45 * s, org)
			# White tiger chin/muzzle
			draw_ellipse(ci, p + Vector2(0, 0.18) * s, 0.30 * s, 0.22 * s, Color(1.0, 0.96, 0.90))
			# Bold tiger stripes
			draw_ellipse(ci, p + Vector2(0, -0.32) * s, 0.045 * s, 0.12 * s, dark)
			draw_ellipse(ci, p + Vector2(-0.13, -0.30) * s, 0.04 * s, 0.10 * s, dark, -0.25)
			draw_ellipse(ci, p + Vector2(0.13, -0.30) * s, 0.04 * s, 0.10 * s, dark, 0.25)
			for side in [-1.0, 1.0]:
				draw_ellipse(ci, p + Vector2(side * 0.40, -0.02) * s, 0.12 * s, 0.04 * s, dark)
				draw_ellipse(ci, p + Vector2(side * 0.38, 0.12) * s, 0.12 * s, 0.04 * s, dark)
			_draw_cute_eyes(ci, p, s, 0.18, -0.05, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.28, 0.10)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.09, 0.07) * s, p + Vector2(0.09, 0.07) * s, p + Vector2(0, 0.16) * s]), Color(0.92, 0.42, 0.48))
			_draw_smile(ci, p + Vector2(-0.07, 0.18) * s, 0.075 * s, lw)
			_draw_smile(ci, p + Vector2(0.07, 0.18) * s, 0.075 * s, lw)

		"sheep":
			var wool := Color(0.99, 0.98, 0.96)
			var wool_o := Color(0.86, 0.84, 0.80)
			var face := Color(0.96, 0.84, 0.72)
			# Fluffy cloud of wool puffs
			for i in range(10):
				var a := TAU * float(i) / 10.0
				var wp := p + Vector2(cos(a), sin(a)) * 0.46 * s
				ci.draw_circle(wp, 0.24 * s, wool_o)
			for i in range(10):
				var a := TAU * float(i) / 10.0
				var wp := p + Vector2(cos(a), sin(a)) * 0.44 * s
				ci.draw_circle(wp, 0.22 * s, wool)
			# Floppy ears
			draw_ellipse(ci, p + Vector2(-0.46, 0.02) * s, 0.18 * s, 0.10 * s, face, -0.3)
			draw_ellipse(ci, p + Vector2(0.46, 0.02) * s, 0.18 * s, 0.10 * s, face, 0.3)
			# Sweet face + wool tuft on forehead
			draw_ellipse(ci, p + Vector2(0, 0.06) * s, 0.36 * s, 0.38 * s, face)
			ci.draw_circle(p + Vector2(-0.14, -0.28) * s, 0.16 * s, wool)
			ci.draw_circle(p + Vector2(0.0, -0.32) * s, 0.18 * s, wool)
			ci.draw_circle(p + Vector2(0.14, -0.28) * s, 0.16 * s, wool)
			_draw_cute_eyes(ci, p, s, 0.15, 0.02, t, phase, 0.066)
			_draw_cheeks(ci, p, s, 0.24, 0.14)
			_draw_smile(ci, p + Vector2(0, 0.16) * s, 0.11 * s, lw)

		"horse":
			var brn := Color(0.66, 0.38, 0.20)
			var mane := Color(0.32, 0.18, 0.10)
			var blaze := Color(0.98, 0.94, 0.86)
			# Pointy horse ears + swooping dark mane
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.34, -0.24) * s, p + Vector2(-0.30, -0.60) * s, p + Vector2(-0.10, -0.40) * s]), brn)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.34, -0.24) * s, p + Vector2(0.30, -0.60) * s, p + Vector2(0.10, -0.40) * s]), brn)
			draw_ellipse(ci, p + Vector2(-0.04, -0.44) * s, 0.18 * s, 0.14 * s, mane, -0.3)
			# Head + white forehead blaze + soft muzzle
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.42 * s, 0.48 * s, brn)
			draw_ellipse(ci, p + Vector2(0, -0.14) * s, 0.10 * s, 0.24 * s, blaze)
			draw_ellipse(ci, p + Vector2(0, 0.26) * s, 0.34 * s, 0.24 * s, Color(0.88, 0.70, 0.54))
			_draw_cute_eyes(ci, p, s, 0.18, -0.08, t, phase, 0.068)
			_draw_cheeks(ci, p, s, 0.28, 0.06)
			ci.draw_circle(p + Vector2(-0.11, 0.22) * s, 0.04 * s, mane)
			ci.draw_circle(p + Vector2(0.11, 0.22) * s, 0.04 * s, mane)
			_draw_smile(ci, p + Vector2(0, 0.29) * s, 0.13 * s, lw)

		"bee":
			var yel := Color(1.0, 0.84, 0.16)
			var dark := Color(0.18, 0.15, 0.14)
			var wing_flap := sin(t * 14.0 + phase) * 0.18
			# Fluttering translucent wings
			draw_ellipse(ci, p + Vector2(-0.30, -0.34) * s, 0.24 * s, 0.16 * s, Color(0.84, 0.96, 1.0, 0.85), -0.4 + wing_flap)
			draw_ellipse(ci, p + Vector2(0.30, -0.34) * s, 0.24 * s, 0.16 * s, Color(0.84, 0.96, 1.0, 0.85), 0.4 - wing_flap)
			# Cute antennae
			ci.draw_line(p + Vector2(-0.14, -0.34) * s, p + Vector2(-0.26, -0.56) * s, dark, lw)
			ci.draw_line(p + Vector2(0.14, -0.34) * s, p + Vector2(0.26, -0.56) * s, dark, lw)
			ci.draw_circle(p + Vector2(-0.26, -0.58) * s, 0.055 * s, dark)
			ci.draw_circle(p + Vector2(0.26, -0.58) * s, 0.055 * s, dark)
			# Plump striped bee body
			draw_ellipse(ci, p + Vector2(0, 0.06) * s, 0.48 * s, 0.40 * s, yel)
			draw_ellipse(ci, p + Vector2(0, 0.18) * s, 0.42 * s, 0.08 * s, dark)
			draw_ellipse(ci, p + Vector2(0, 0.34) * s, 0.30 * s, 0.07 * s, dark)
			_draw_cute_eyes(ci, p, s, 0.16, -0.06, t, phase, 0.068)
			_draw_cheeks(ci, p, s, 0.28, 0.04)
			_draw_smile(ci, p + Vector2(0, 0.03) * s, 0.11 * s, lw)

		"turtle":
			var shell := Color(0.22, 0.60, 0.32)
			var shell_hi := Color(0.34, 0.76, 0.42)
			var skin := Color(0.56, 0.86, 0.44)
			# Little feet
			draw_ellipse(ci, p + Vector2(-0.36, 0.44) * s, 0.16 * s, 0.11 * s, skin)
			draw_ellipse(ci, p + Vector2(0.36, 0.44) * s, 0.16 * s, 0.11 * s, skin)
			# Domed patterned green shell
			draw_ellipse(ci, p + Vector2(0, 0.16) * s, 0.56 * s, 0.38 * s, shell)
			draw_ellipse(ci, p + Vector2(0, 0.10) * s, 0.32 * s, 0.22 * s, shell_hi)
			draw_ellipse(ci, p + Vector2(0, 0.34) * s, 0.52 * s, 0.12 * s, Color(0.92, 0.84, 0.52))
			# Smiling turtle head peeking happily on top!
			ci.draw_circle(p + Vector2(0, -0.26) * s, 0.32 * s, skin)
			_draw_cute_eyes(ci, p + Vector2(0, -0.26) * s, s, 0.13, -0.03, t, phase, 0.062)
			_draw_cheeks(ci, p + Vector2(0, -0.26) * s, s, 0.22, 0.07)
			_draw_smile(ci, p + Vector2(0, -0.19) * s, 0.10 * s, lw)

		"koala":
			var grey := Color(0.64, 0.68, 0.72)
			var fuzzy := Color(0.94, 0.95, 0.96)
			# Big round fuzzy koala ears
			ci.draw_circle(p + Vector2(-0.46, -0.14) * s, 0.24 * s, grey)
			ci.draw_circle(p + Vector2(0.46, -0.14) * s, 0.24 * s, grey)
			ci.draw_circle(p + Vector2(-0.46, -0.14) * s, 0.15 * s, fuzzy)
			ci.draw_circle(p + Vector2(0.46, -0.14) * s, 0.15 * s, fuzzy)
			# Round koala head
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.46 * s, 0.44 * s, grey)
			_draw_cute_eyes(ci, p, s, 0.20, -0.06, t, phase, 0.066)
			_draw_cheeks(ci, p, s, 0.30, 0.10)
			# Iconic big oval dark koala nose!
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.12 * s, 0.17 * s, Color(0.22, 0.22, 0.26))
			ci.draw_circle(p + Vector2(-0.04, 0.02) * s, 0.03 * s, Color(1, 1, 1, 0.45))
			_draw_smile(ci, p + Vector2(0, 0.26) * s, 0.10 * s, lw)

		"fox":
			var orange := Color(0.95, 0.46, 0.16)
			var dark := Color(0.74, 0.30, 0.08)
			var cream := Color(1.0, 0.95, 0.86)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.44, -0.14) * s, p + Vector2(-0.38, -0.62) * s, p + Vector2(-0.08, -0.38) * s]), orange)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.44, -0.14) * s, p + Vector2(0.38, -0.62) * s, p + Vector2(0.08, -0.38) * s]), orange)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.36, -0.20) * s, p + Vector2(-0.33, -0.50) * s, p + Vector2(-0.14, -0.36) * s]), cream)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(0.36, -0.20) * s, p + Vector2(0.33, -0.50) * s, p + Vector2(0.14, -0.36) * s]), cream)
			draw_ellipse(ci, p + Vector2(0, 0.02) * s, 0.52 * s, 0.42 * s, orange)
			draw_ellipse(ci, p + Vector2(-0.24, 0.16) * s, 0.28 * s, 0.20 * s, cream, -0.15)
			draw_ellipse(ci, p + Vector2(0.24, 0.16) * s, 0.28 * s, 0.20 * s, cream, 0.15)
			draw_ellipse(ci, p + Vector2(0, 0.22) * s, 0.24 * s, 0.16 * s, cream)
			_draw_cute_eyes(ci, p, s, 0.20, -0.02, t, phase, 0.072)
			_draw_cheeks(ci, p, s, 0.30, 0.10)
			draw_ellipse(ci, p + Vector2(0, 0.12) * s, 0.095 * s, 0.068 * s, dark)
			_draw_smile(ci, p + Vector2(0, 0.20) * s, 0.11 * s, lw)

static func draw_item(ci: CanvasItem, key: String, c: Vector2, s: float, t: float = 0.0, phase: float = 0.0) -> void:
	var bob := Vector2(0, sin(t * 2.8 + phase) * s * 0.03)
	var p := c + bob
	var lw := maxf(2.0, s * 0.026)

	match key:
		"strawberry":
			var red := Color(0.94, 0.22, 0.26)
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.42 * s, 0.48 * s, red)
			# Green leafy crown
			for off in [-0.24, 0.0, 0.24]:
				draw_ellipse(ci, p + Vector2(off, -0.36) * s, 0.16 * s, 0.10 * s, Color(0.24, 0.72, 0.30), off * 1.4)
			# Golden seeds
			for sp in [Vector2(-0.18, -0.08), Vector2(0.18, -0.08), Vector2(0, 0.04), Vector2(-0.20, 0.18), Vector2(0.20, 0.18), Vector2(0, 0.30)]:
				draw_ellipse(ci, p + sp * s, 0.032 * s, 0.048 * s, Color(1.0, 0.88, 0.40))
			_draw_cute_eyes(ci, p, s, 0.14, 0.06, t, phase, 0.055)
			_draw_smile(ci, p + Vector2(0, 0.16) * s, 0.10 * s, lw)

		"pumpkin":
			var org := Color(0.98, 0.52, 0.14)
			var org_d := Color(0.88, 0.42, 0.08)
			draw_ellipse(ci, p + Vector2(0, -0.44) * s, 0.08 * s, 0.16 * s, Color(0.32, 0.64, 0.26), 0.18)
			draw_ellipse(ci, p + Vector2(-0.26, 0.08) * s, 0.30 * s, 0.42 * s, org_d)
			draw_ellipse(ci, p + Vector2(0.26, 0.08) * s, 0.30 * s, 0.42 * s, org_d)
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.32 * s, 0.44 * s, org)
			_draw_cute_eyes(ci, p, s, 0.16, 0.04, t, phase, 0.058)
			_draw_smile(ci, p + Vector2(0, 0.16) * s, 0.12 * s, lw)

		"banana":
			var yel := Color(1.0, 0.86, 0.18)
			var pts := PackedVector2Array([
				p + Vector2(-0.42, -0.36) * s,
				p + Vector2(-0.12, -0.18) * s,
				p + Vector2(0.14, 0.04) * s,
				p + Vector2(0.46, 0.16) * s,
				p + Vector2(0.32, 0.42) * s,
				p + Vector2(-0.08, 0.38) * s,
				p + Vector2(-0.38, 0.12) * s,
				p + Vector2(-0.48, -0.22) * s,
			])
			ci.draw_colored_polygon(pts, yel)
			ci.draw_circle(p + Vector2(-0.44, -0.34) * s, 0.06 * s, Color(0.45, 0.30, 0.14))
			ci.draw_circle(p + Vector2(0.44, 0.18) * s, 0.05 * s, Color(0.45, 0.30, 0.14))
			_draw_cute_eyes(ci, p + Vector2(-0.04, 0.12) * s, s, 0.12, 0.0, t, phase, 0.05)
			_draw_smile(ci, p + Vector2(-0.04, 0.20) * s, 0.08 * s, lw)

		"leaf":
			var grn := Color(0.26, 0.76, 0.34)
			var grn_d := Color(0.16, 0.54, 0.22)
			draw_ellipse(ci, p, 0.44 * s, 0.32 * s, grn, -0.55)
			ci.draw_line(p + Vector2(-0.46, 0.38) * s, p + Vector2(0.30, -0.26) * s, grn_d, lw * 1.4)
			_draw_cute_eyes(ci, p, s, 0.12, -0.02, t, phase, 0.052)
			_draw_smile(ci, p + Vector2(0, 0.08) * s, 0.08 * s, lw)

		"blueberry":
			var blu := Color(0.22, 0.50, 0.94)
			ci.draw_circle(p + Vector2(-0.18, 0.10) * s, 0.34 * s, blu.darkened(0.08))
			ci.draw_circle(p + Vector2(0.18, 0.10) * s, 0.34 * s, blu)
			ci.draw_circle(p + Vector2(0, -0.14) * s, 0.36 * s, blu.lightened(0.06))
			ci.draw_circle(p + Vector2(-0.12, -0.26) * s, 0.08 * s, Color(1, 1, 1, 0.45))
			_draw_cute_eyes(ci, p + Vector2(0, -0.12) * s, s, 0.13, 0.0, t, phase, 0.052)
			_draw_smile(ci, p + Vector2(0, -0.02) * s, 0.08 * s, lw)

		"grapes":
			var pur := Color(0.58, 0.30, 0.86)
			draw_ellipse(ci, p + Vector2(0.08, -0.46) * s, 0.18 * s, 0.09 * s, Color(0.26, 0.72, 0.34), -0.3)
			for gp in [
				Vector2(-0.22, -0.22), Vector2(0.0, -0.24), Vector2(0.22, -0.22),
				Vector2(-0.14, 0.02), Vector2(0.14, 0.02),
				Vector2(0.0, 0.26)
			]:
				ci.draw_circle(p + gp * s, 0.18 * s, pur)
				ci.draw_circle(p + (gp + Vector2(-0.05, -0.05)) * s, 0.05 * s, Color(1, 1, 1, 0.35))

		"flower":
			var pnk := Color(0.97, 0.46, 0.72)
			for i in range(6):
				var a := TAU * float(i) / 6.0 + t * 0.4
				ci.draw_circle(p + Vector2(cos(a), sin(a)) * 0.30 * s, 0.22 * s, pnk)
			ci.draw_circle(p, 0.24 * s, Color(1.0, 0.84, 0.22))
			_draw_cute_eyes(ci, p, s, 0.09, -0.03, t, phase, 0.042)
			_draw_smile(ci, p + Vector2(0, 0.05) * s, 0.07 * s, lw)

		"teddy":
			var brn := Color(0.62, 0.40, 0.24)
			var tan := Color(0.86, 0.68, 0.50)
			ci.draw_circle(p + Vector2(-0.34, -0.34) * s, 0.18 * s, brn)
			ci.draw_circle(p + Vector2(0.34, -0.34) * s, 0.18 * s, brn)
			ci.draw_circle(p + Vector2(-0.34, -0.34) * s, 0.10 * s, tan)
			ci.draw_circle(p + Vector2(0.34, -0.34) * s, 0.10 * s, tan)
			ci.draw_circle(p + Vector2(0, 0.02) * s, 0.46 * s, brn)
			draw_ellipse(ci, p + Vector2(0, 0.14) * s, 0.22 * s, 0.17 * s, tan)
			_draw_cute_eyes(ci, p, s, 0.16, -0.06, t, phase, 0.062)
			draw_ellipse(ci, p + Vector2(0, 0.08) * s, 0.08 * s, 0.06 * s, Color(0.22, 0.14, 0.10))
			_draw_smile(ci, p + Vector2(0, 0.16) * s, 0.09 * s, lw)

		"apple":
			var red := Color(0.92, 0.22, 0.24)
			ci.draw_line(p + Vector2(0, -0.36) * s, p + Vector2(0.06, -0.56) * s, Color(0.45, 0.28, 0.14), lw * 1.4)
			draw_ellipse(ci, p + Vector2(0.18, -0.46) * s, 0.16 * s, 0.08 * s, Color(0.28, 0.76, 0.34), -0.4)
			ci.draw_circle(p + Vector2(-0.14, 0.06) * s, 0.36 * s, red)
			ci.draw_circle(p + Vector2(0.14, 0.06) * s, 0.36 * s, red)
			ci.draw_circle(p + Vector2(-0.22, -0.06) * s, 0.08 * s, Color(1, 1, 1, 0.38))
			_draw_cute_eyes(ci, p, s, 0.14, 0.04, t, phase, 0.052)
			_draw_smile(ci, p + Vector2(0, 0.15) * s, 0.09 * s, lw)

		"butterfly":
			var flap := 0.85 + 0.15 * sin(t * 9.0 + phase)
			var w1 := Color(0.98, 0.56, 0.24)
			var w2 := Color(0.98, 0.80, 0.26)
			draw_ellipse(ci, p + Vector2(-0.28 * flap, -0.14) * s, 0.28 * flap * s, 0.24 * s, w1, -0.2)
			draw_ellipse(ci, p + Vector2(0.28 * flap, -0.14) * s, 0.28 * flap * s, 0.24 * s, w1, 0.2)
			draw_ellipse(ci, p + Vector2(-0.24 * flap, 0.18) * s, 0.22 * flap * s, 0.18 * s, w2, 0.2)
			draw_ellipse(ci, p + Vector2(0.24 * flap, 0.18) * s, 0.22 * flap * s, 0.18 * s, w2, -0.2)
			draw_ellipse(ci, p, 0.09 * s, 0.34 * s, Color(0.32, 0.22, 0.36))
			ci.draw_circle(p + Vector2(0, -0.34) * s, 0.10 * s, Color(0.32, 0.22, 0.36))

		"fish":
			var col := Color(0.24, 0.72, 0.96)
			ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.26, 0) * s, p + Vector2(-0.58, -0.28) * s, p + Vector2(-0.58, 0.28) * s]), Color(0.98, 0.60, 0.20))
			draw_ellipse(ci, p + Vector2(0.06, 0) * s, 0.42 * s, 0.30 * s, col)
			draw_ellipse(ci, p + Vector2(0.04, 0.08) * s, 0.14 * s, 0.08 * s, Color(0.98, 0.60, 0.20), 0.3)
			ci.draw_circle(p + Vector2(0.26, -0.06) * s, 0.085 * s, Color.WHITE)
			ci.draw_circle(p + Vector2(0.28, -0.06) * s, 0.048 * s, Color(0.14, 0.11, 0.10))

		"star_item":
			draw_shape(ci, "star", p, s, Color(1.0, 0.82, 0.20), t, false)

static func draw_shape(ci: CanvasItem, key: String, c: Vector2, s: float, col: Color, t: float = 0.0, silhouette: bool = false) -> void:
	if s < 2.5:
		return
	var p := c + Vector2(0, sin(t * 2.4) * s * 0.025) if not silhouette else c
	var outline := col.darkened(0.25) if not silhouette else Color(0.22, 0.18, 0.16, 0.45)
	var lw := maxf(2.5, s * 0.04)

	match key:
		"circle":
			ci.draw_circle(p, 0.56 * s, col)
			ci.draw_arc(p, 0.56 * s, 0.0, TAU, 36, outline, lw, true)
		"square":
			var r := Rect2(p - Vector2(0.50, 0.50) * s, Vector2(1.0, 1.0) * s)
			ci.draw_rect(r, col, true)
			ci.draw_rect(r, outline, false, lw)
		"triangle":
			var pts := PackedVector2Array([
				p + Vector2(0, -0.58) * s,
				p + Vector2(0.58, 0.46) * s,
				p + Vector2(-0.58, 0.46) * s,
			])
			ci.draw_colored_polygon(pts, col)
			var out := PackedVector2Array([pts[0], pts[1], pts[2], pts[0]])
			ci.draw_polyline(out, outline, lw, true)
		"star":
			var pts := PackedVector2Array()
			for i in range(10):
				var a := -PI * 0.5 + TAU * float(i) / 10.0
				var rad := (0.62 if i % 2 == 0 else 0.28) * s
				pts.append(p + Vector2(cos(a), sin(a)) * rad)
			ci.draw_colored_polygon(pts, col)
			pts.append(pts[0])
			ci.draw_polyline(pts, outline, lw, true)
		"heart":
			var pts := PackedVector2Array()
			for i in range(32):
				var a := TAU * float(i) / 32.0
				var x := 16.0 * pow(sin(a), 3.0)
				var y := -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))
				pts.append(p + Vector2(x, y) * (s * 0.036))
			ci.draw_colored_polygon(pts, col)
			pts.append(pts[0])
			ci.draw_polyline(pts, outline, lw, true)
		"diamond":
			var pts := PackedVector2Array([
				p + Vector2(0, -0.62) * s,
				p + Vector2(0.46, 0) * s,
				p + Vector2(0, 0.62) * s,
				p + Vector2(-0.46, 0) * s,
			])
			ci.draw_colored_polygon(pts, col)
			pts.append(pts[0])
			ci.draw_polyline(pts, outline, lw, true)
		"oval":
			draw_ellipse(ci, p, 0.62 * s, 0.42 * s, col)
			draw_ellipse_outline(ci, p, 0.62 * s, 0.42 * s, outline, lw)
		"moon":
			var R := 0.54 * s
			var r := 0.44 * s
			var dx := 0.24 * s
			var ix := (R * R - r * r + dx * dx) / (2.0 * dx)
			var iy := sqrt(maxf(0.0001, R * R - ix * ix))
			var a_out := atan2(iy, ix)
			var a_in := atan2(iy, ix - dx)
			var pts := PackedVector2Array()
			var steps := 18
			for i in range(steps + 1):
				var a := lerpf(a_out, TAU - a_out, float(i) / float(steps))
				pts.append(p + Vector2(cos(a), sin(a)) * R)
			for i in range(1, steps):
				var a := lerpf(TAU - a_in, a_in, float(i) / float(steps))
				pts.append(p + Vector2(dx, 0.0) + Vector2(cos(a), sin(a)) * r)
			ci.draw_colored_polygon(pts, col)
			var out_pts := pts.duplicate()
			out_pts.append(pts[0])
			ci.draw_polyline(out_pts, outline, lw, true)

	if not silhouette:
		var face_offset := Vector2(0, 0.10 * s) if key == "triangle" else (Vector2(-0.14 * s, 0.0) if key == "moon" else Vector2.ZERO)
		_draw_cute_eyes(ci, p + face_offset, s * 0.78, 0.18, -0.06, t, 0.4, 0.068)
		_draw_smile(ci, p + face_offset + Vector2(0, 0.08 * s), 0.11 * s, lw * 0.85)

static func draw_habitat(ci: CanvasItem, key: String, c: Vector2, s: float, t: float = 0.0) -> void:
	if s < 4.0:
		return
	var r := s * 0.88
	var lw := maxf(2.0, s * 0.032)

	match key:
		"farm":
			# Sunny blue sky medallion + green pasture + red barn + fence!
			ci.draw_circle(c, r, Color(0.58, 0.86, 1.0))
			ci.draw_circle(c + Vector2(0.46, -0.46) * r, 0.22 * r, Color(1.0, 0.86, 0.24))
			draw_ellipse(ci, c + Vector2(0, 0.44) * r, 0.90 * r, 0.44 * r, Color(0.42, 0.78, 0.36))
			# Classic red barn with gambrel roof & white X-door
			var bx := c.x - 0.44 * r
			var by := c.y - 0.10 * r
			var bw := 0.76 * r
			var bh := 0.56 * r
			ci.draw_rect(Rect2(bx, by, bw, bh), Color(0.86, 0.22, 0.20))
			ci.draw_colored_polygon(PackedVector2Array([
				Vector2(bx - 0.08 * r, by + 0.04 * r),
				Vector2(bx + bw * 0.20, by - 0.28 * r),
				Vector2(bx + bw * 0.50, by - 0.40 * r),
				Vector2(bx + bw * 0.80, by - 0.28 * r),
				Vector2(bx + bw + 0.08 * r, by + 0.04 * r),
			]), Color(0.56, 0.16, 0.14))
			# White X barn door
			var dr := Rect2(bx + bw * 0.26, by + bh * 0.32, bw * 0.48, bh * 0.68)
			ci.draw_rect(dr, Color(0.72, 0.16, 0.14))
			ci.draw_rect(dr, Color.WHITE, false, lw)
			ci.draw_line(dr.position, dr.position + dr.size, Color.WHITE, lw * 0.85)
			ci.draw_line(dr.position + Vector2(dr.size.x, 0), dr.position + Vector2(0, dr.size.y), Color.WHITE, lw * 0.85)
			# Wooden fence posts on right
			for fx in [0.42, 0.62]:
				ci.draw_rect(Rect2(c.x + fx * r, c.y + 0.20 * r, 0.08 * r, 0.34 * r), Color(0.95, 0.90, 0.80))
			ci.draw_rect(Rect2(c.x + 0.36 * r, c.y + 0.28 * r, 0.42 * r, 0.07 * r), Color(0.95, 0.90, 0.80))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.86, 0.22, 0.20), lw * 1.1, true)

		"ocean":
			# Deep sparkling turquoise ocean + sandy floor + bubbles + coral!
			ci.draw_circle(c, r, Color(0.18, 0.62, 0.92))
			draw_ellipse(ci, c + Vector2(0, 0.56) * r, 0.78 * r, 0.30 * r, Color(0.96, 0.84, 0.54))
			# Animated ocean surface waves
			var wave_off := sin(t * 3.0) * 0.06 * r
			for wy_i in range(3):
				var wy := c.y - 0.36 * r + float(wy_i) * 0.24 * r
				for wx_i in range(-2, 3):
					var wx := c.x + float(wx_i) * 0.34 * r + (wave_off if wy_i % 2 == 0 else -wave_off)
					ci.draw_arc(Vector2(wx, wy), 0.17 * r, 0.1 * PI, 0.9 * PI, 10, Color(0.76, 0.96, 1.0, 0.78), lw, true)
			# Coral & rising bubbles
			draw_ellipse(ci, c + Vector2(-0.34, 0.36) * r, 0.12 * r, 0.24 * r, Color(0.98, 0.46, 0.52), -0.2)
			draw_ellipse(ci, c + Vector2(-0.20, 0.40) * r, 0.10 * r, 0.18 * r, Color(0.98, 0.58, 0.34), 0.25)
			for b in range(3):
				var by := fmod(0.2 - t * 0.22 + float(b) * 0.33 + 10.0, 0.9) - 0.45
				ci.draw_circle(c + Vector2(0.28 + float(b) * 0.12, by) * r, (0.07 - float(b) * 0.012) * r, Color(0.86, 0.98, 1.0, 0.75))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.14, 0.48, 0.80), lw * 1.1, true)

		"pond":
			# Calm sky-blue pond + green lily pads + blooming pink lotus + reeds!
			ci.draw_circle(c, r, Color(0.46, 0.84, 0.98))
			draw_ellipse(ci, c + Vector2(0, 0.44) * r, 0.86 * r, 0.42 * r, Color(0.24, 0.66, 0.86))
			# Cattail reeds tucked cleanly inside the left side of the medallion
			for rx_off in [-0.42, -0.28]:
				var sway := sin(t * 2.5 + rx_off * 4.0) * 0.04
				ci.draw_line(c + Vector2(rx_off, 0.40) * r, c + Vector2(rx_off + sway, -0.34) * r, Color(0.22, 0.58, 0.24), lw * 1.2)
				draw_ellipse(ci, c + Vector2(rx_off + sway, -0.24) * r, 0.055 * r, 0.13 * r, Color(0.46, 0.26, 0.12))
			# Two cheerful floating lily pads + pink lotus flower
			var bob := sin(t * 2.6) * 0.03
			draw_ellipse(ci, c + Vector2(0.06, 0.34 + bob) * r, 0.32 * r, 0.14 * r, Color(0.28, 0.74, 0.32))
			draw_ellipse(ci, c + Vector2(0.38, 0.12 - bob) * r, 0.24 * r, 0.12 * r, Color(0.34, 0.80, 0.38))
			for k in range(5):
				var a := -PI + PI * float(k) / 4.0
				draw_ellipse(ci, c + Vector2(0.06, 0.24 + bob) * r + Vector2(cos(a) * 0.10, sin(a) * 0.05) * r, 0.075 * r, 0.12 * r, Color(0.99, 0.54, 0.76), a * 0.45)
			ci.draw_circle(c + Vector2(0.06, 0.26 + bob) * r, 0.065 * r, Color(1.0, 0.86, 0.26))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.22, 0.62, 0.78), lw * 1.1, true)

		"jungle":
			# Lush emerald rainforest + bamboo stalks + hanging vine + tropical flower!
			ci.draw_circle(c, r, Color(0.24, 0.68, 0.36))
			# Bamboo stalks tucked neatly inside medallion
			for bx_off in [-0.42, -0.22, 0.38]:
				var h_lim := sqrt(maxf(0.05, 0.94 - bx_off * bx_off))
				ci.draw_line(c + Vector2(bx_off, h_lim * 0.92) * r, c + Vector2(bx_off, -h_lim * 0.86) * r, Color(0.46, 0.82, 0.36), lw * 2.2)
			# Lush hanging canopy & gently swaying vine
			for lx in [-0.42, -0.14, 0.14, 0.42]:
				ci.draw_circle(c + Vector2(lx, -0.52) * r, 0.28 * r, Color(0.14, 0.50, 0.24))
			var vsway := sin(t * 2.8) * 0.08
			ci.draw_line(c + Vector2(0.08, -0.52) * r, c + Vector2(0.08 + vsway, 0.36) * r, Color(0.18, 0.44, 0.16), lw * 1.4)
			# Big tropical leaves at bottom + bright hibiscus flower
			draw_ellipse(ci, c + Vector2(-0.36, 0.44) * r, 0.32 * r, 0.16 * r, Color(0.16, 0.56, 0.26), -0.35)
			draw_ellipse(ci, c + Vector2(0.36, 0.44) * r, 0.32 * r, 0.16 * r, Color(0.16, 0.56, 0.26), 0.35)
			for k in range(5):
				var a := TAU * float(k) / 5.0
				ci.draw_circle(c + Vector2(0.26, 0.28) * r + Vector2(cos(a), sin(a)) * 0.11 * r, 0.085 * r, Color(1.0, 0.42, 0.48))
			ci.draw_circle(c + Vector2(0.26, 0.28) * r, 0.055 * r, Color(1.0, 0.88, 0.26))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.14, 0.46, 0.22), lw * 1.1, true)

		"savanna":
			# Warm golden sunset sky + glowing sun + golden grass + iconic flat-top acacia tree!
			ci.draw_circle(c, r, Color(1.0, 0.74, 0.34))
			ci.draw_circle(c + Vector2(-0.34, -0.30) * r, 0.28 * r, Color(1.0, 0.94, 0.56))
			draw_ellipse(ci, c + Vector2(0, 0.52) * r, 0.88 * r, 0.40 * r, Color(0.86, 0.64, 0.20))
			# Iconic flat-topped African acacia tree on right!
			ci.draw_line(c + Vector2(0.24, 0.42) * r, c + Vector2(0.22, -0.10) * r, Color(0.42, 0.26, 0.14), lw * 2.4)
			ci.draw_line(c + Vector2(0.22, 0.04) * r, c + Vector2(-0.04, -0.12) * r, Color(0.42, 0.26, 0.14), lw * 1.5)
			ci.draw_line(c + Vector2(0.22, 0.02) * r, c + Vector2(0.46, -0.14) * r, Color(0.42, 0.26, 0.14), lw * 1.5)
			draw_ellipse(ci, c + Vector2(0.20, -0.18) * r, 0.56 * r, 0.16 * r, Color(0.32, 0.56, 0.22))
			draw_ellipse(ci, c + Vector2(0.26, -0.26) * r, 0.38 * r, 0.12 * r, Color(0.40, 0.66, 0.26))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.84, 0.52, 0.14), lw * 1.1, true)

		"ice":
			# Crisp arctic sky + glittering iceberg + icy water + falling snowflakes!
			ci.draw_circle(c, r, Color(0.72, 0.92, 1.0))
			draw_ellipse(ci, c + Vector2(0, 0.56) * r, 0.86 * r, 0.36 * r, Color(0.28, 0.64, 0.90))
			# Sparkling white/cyan iceberg
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(-0.62, 0.38) * r,
				c + Vector2(-0.34, -0.24) * r,
				c + Vector2(-0.08, 0.02) * r,
				c + Vector2(0.24, -0.44) * r,
				c + Vector2(0.62, 0.38) * r,
			]), Color(0.96, 0.99, 1.0))
			ci.draw_colored_polygon(PackedVector2Array([
				c + Vector2(0.24, -0.44) * r,
				c + Vector2(0.14, 0.38) * r,
				c + Vector2(0.62, 0.38) * r,
			]), Color(0.82, 0.94, 1.0))
			# Gently falling snowflakes
			for f in range(5):
				var fx := -0.52 + float(f) * 0.26 + sin(t * 2.0 + float(f)) * 0.05
				var fy := fmod(t * 0.24 + float(f) * 0.23, 0.9) - 0.55
				ci.draw_circle(c + Vector2(fx, fy) * r, 0.055 * r, Color.WHITE)
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.40, 0.76, 0.96), lw * 1.1, true)

		"forest":
			# Cozy woodland clearing + tall layered pine trees + mossy floor!
			ci.draw_circle(c, r, Color(0.64, 0.88, 0.96))
			draw_ellipse(ci, c + Vector2(0, 0.54) * r, 0.88 * r, 0.38 * r, Color(0.36, 0.68, 0.30))
			# 3 cozy pine trees (left, right, tall center)
			for tree in [[-0.44, 0.16, 0.72], [0.44, 0.18, 0.70], [0.0, 0.10, 0.95]]:
				var tx := c.x + float(tree[0]) * r
				var ty := c.y + float(tree[1]) * r
				var ts := float(tree[2]) * r
				ci.draw_rect(Rect2(tx - 0.06 * ts, ty + 0.14 * ts, 0.12 * ts, 0.26 * ts), Color(0.48, 0.30, 0.16))
				for tier in range(3):
					var tw := (0.34 - float(tier) * 0.07) * ts
					var top_y := ty - (0.14 + float(tier) * 0.22) * ts
					var bot_y := top_y + 0.34 * ts
					ci.draw_colored_polygon(PackedVector2Array([
						Vector2(tx, top_y),
						Vector2(tx + tw, bot_y),
						Vector2(tx - tw, bot_y),
					]), Color(0.18, 0.54, 0.28) if tier % 2 == 0 else Color(0.24, 0.64, 0.32))
			ci.draw_arc(c, r, 0.0, TAU, 36, Color(0.20, 0.54, 0.28), lw * 1.1, true)
