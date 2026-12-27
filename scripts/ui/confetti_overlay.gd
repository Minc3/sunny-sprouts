class_name ConfettiOverlay
extends Control
## Joyful confetti & golden stars burst overlay for celebrations!

var _particles: Array[Dictionary] = []

const COLORS := [
	Color(1.0, 0.42, 0.36),
	Color(1.0, 0.80, 0.18),
	Color(0.30, 0.82, 0.52),
	Color(0.32, 0.68, 0.98),
	Color(0.74, 0.46, 0.98),
	Color(1.0, 0.50, 0.76),
]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func burst(origin: Vector2, count: int = 34) -> void:
	for i in range(count):
		var angle := randf_range(-PI * 0.95, -PI * 0.05) + randf_range(-0.4, 0.4)
		var speed := randf_range(260.0, 680.0)
		_particles.append({
			"pos": origin,
			"vel": Vector2(cos(angle), sin(angle)) * speed,
			"rot": randf() * TAU,
			"vrot": randf_range(-9.0, 9.0),
			"size": randf_range(8.0, 15.0),
			"col": COLORS[i % COLORS.size()],
			"is_star": i % 4 == 0,
			"life": randf_range(1.1, 1.9),
			"age": 0.0,
		})

func burst_celebration() -> void:
	burst(Vector2(size.x * 0.25, size.y * 0.45), 32)
	burst(Vector2(size.x * 0.50, size.y * 0.35), 44)
	burst(Vector2(size.x * 0.75, size.y * 0.45), 32)

func _process(delta: float) -> void:
	if _particles.is_empty():
		return
	var keep: Array[Dictionary] = []
	for p in _particles:
		p["age"] = float(p["age"]) + delta
		if float(p["age"]) >= float(p["life"]):
			continue
		var vel: Vector2 = p["vel"]
		vel.y += 780.0 * delta
		vel.x *= (1.0 - 0.8 * delta)
		p["vel"] = vel
		p["pos"] = Vector2(p["pos"]) + vel * delta
		p["rot"] = float(p["rot"]) + float(p["vrot"]) * delta
		keep.append(p)
	_particles = keep
	queue_redraw()

func _draw() -> void:
	for p in _particles:
		var alpha := clampf(1.0 - (float(p["age"]) / float(p["life"])) * 0.9, 0.0, 1.0)
		var col: Color = p["col"]
		col.a = alpha
		var pos: Vector2 = p["pos"]
		var sz: float = p["size"]
		if bool(p["is_star"]):
			StorybookArt.draw_shape(self, "star", pos, sz * 1.1, col, 0.0, false)
		else:
			draw_set_transform(pos, float(p["rot"]), Vector2.ONE)
			draw_rect(Rect2(-sz * 0.5, -sz * 0.32, sz, sz * 0.64), col)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
