class_name PipFox
extends Control
## Animated mascot Pip the Little Fox with real-time neural voice lip-sync,
## blinking eyes, wagging tail, celebration jump, and tap-to-giggle interaction.

signal tapped

var _time: float = 0.0
var _jump_timer: float = 0.0
var _wiggle_timer: float = 0.0

func _ready() -> void:
	custom_minimum_size = Vector2(150, 160)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_filter = Control.MOUSE_FILTER_STOP

func celebrate() -> void:
	_jump_timer = 0.75

func nudge() -> void:
	_wiggle_timer = 0.45

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_jump_timer = 0.5
		SfxManager.play("tap")
		tapped.emit()

func _process(delta: float) -> void:
	_time += delta
	if _jump_timer > 0.0:
		_jump_timer = maxf(0.0, _jump_timer - delta)
	if _wiggle_timer > 0.0:
		_wiggle_timer = maxf(0.0, _wiggle_timer - delta)
	queue_redraw()

func _draw() -> void:
	var s := minf(size.x, size.y) * 0.44
	var jump_off := -sin((_jump_timer / 0.75) * PI) * s * 0.36 if _jump_timer > 0.0 else 0.0
	var wiggle_x := sin(_wiggle_timer * 32.0) * s * 0.12 if _wiggle_timer > 0.0 else 0.0
	var breathe := sin(_time * 2.8) * s * 0.035
	var c := size * 0.5 + Vector2(wiggle_x, s * 0.10 + jump_off + breathe)

	var fox := Color(0.95, 0.46, 0.16)
	var fox_d := Color(0.80, 0.34, 0.08)
	var cream := Color(1.0, 0.95, 0.84)
	var ink := Color(0.18, 0.13, 0.10)
	var lw := maxf(2.2, s * 0.036)

	# Ground shadow
	StorybookArt.draw_ellipse(self, Vector2(size.x * 0.5, size.y * 0.90), s * 0.65, s * 0.14, Color(0.15, 0.12, 0.10, 0.18))

	# Wagging fluffy fox tail
	var wag := sin(_time * (8.0 if _jump_timer > 0.0 else 3.8)) * 0.22
	var tail_c := c + Vector2(0.56, 0.42) * s
	StorybookArt.draw_ellipse(self, tail_c, 0.38 * s, 0.22 * s, fox, -0.45 + wag)
	StorybookArt.draw_ellipse(self, tail_c + Vector2(0.22, -0.10) * s, 0.18 * s, 0.13 * s, cream, -0.45 + wag)

	# Body & cozy cream tummy
	StorybookArt.draw_ellipse(self, c + Vector2(0, 0.42) * s, 0.42 * s, 0.40 * s, fox)
	StorybookArt.draw_ellipse(self, c + Vector2(0, 0.46) * s, 0.25 * s, 0.28 * s, cream)
	# Cute scarf (bright teal!)
	StorybookArt.draw_ellipse(self, c + Vector2(0, 0.20) * s, 0.34 * s, 0.11 * s, Color(0.22, 0.74, 0.66))

	# Big expressive fox ears
	var ear_l := PackedVector2Array([c + Vector2(-0.46, -0.22) * s, c + Vector2(-0.44, -0.82) * s, c + Vector2(-0.08, -0.48) * s])
	var ear_r := PackedVector2Array([c + Vector2(0.46, -0.22) * s, c + Vector2(0.44, -0.82) * s, c + Vector2(0.08, -0.48) * s])
	draw_colored_polygon(ear_l, fox)
	draw_colored_polygon(ear_r, fox)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-0.38, -0.28) * s, c + Vector2(-0.38, -0.68) * s, c + Vector2(-0.16, -0.44) * s]), cream)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0.38, -0.28) * s, c + Vector2(0.38, -0.68) * s, c + Vector2(0.16, -0.44) * s]), cream)
	# Dark ear tips
	draw_colored_polygon(PackedVector2Array([c + Vector2(-0.44, -0.82) * s, c + Vector2(-0.45, -0.66) * s, c + Vector2(-0.33, -0.71) * s]), fox_d)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0.44, -0.82) * s, c + Vector2(0.45, -0.66) * s, c + Vector2(0.33, -0.71) * s]), fox_d)

	# Head & fluffy white cheek tufts
	StorybookArt.draw_ellipse(self, c + Vector2(0, -0.14) * s, 0.56 * s, 0.44 * s, fox)
	StorybookArt.draw_ellipse(self, c + Vector2(-0.28, 0.02) * s, 0.30 * s, 0.22 * s, cream, -0.15)
	StorybookArt.draw_ellipse(self, c + Vector2(0.28, 0.02) * s, 0.30 * s, 0.22 * s, cream, 0.15)
	StorybookArt.draw_ellipse(self, c + Vector2(0, 0.08) * s, 0.26 * s, 0.18 * s, cream)

	# Sparkly blinking eyes
	StorybookArt._draw_cute_eyes(self, c + Vector2(0, -0.14) * s, s, 0.22, -0.02, _time, 0.9, 0.082)
	StorybookArt._draw_cheeks(self, c, s, 0.34, 0.01, Color(1.0, 0.52, 0.58, 0.50))

	# Cute dark button nose
	StorybookArt.draw_ellipse(self, c + Vector2(0, -0.02) * s, 0.095 * s, 0.068 * s, ink)
	draw_circle(c + Vector2(-0.025, -0.04) * s, 0.024 * s, Color(1, 1, 1, 0.7))

	# Real-time neural voice lip-sync mouth!
	var open := VoiceManager.mouth_openness
	if open > 0.08:
		var mouth_h := lerpf(0.05, 0.16, open) * s
		var mouth_w := lerpf(0.11, 0.16, open) * s
		StorybookArt.draw_ellipse(self, c + Vector2(0, 0.10) * s, mouth_w, mouth_h, Color(0.55, 0.14, 0.18))
		StorybookArt.draw_ellipse(self, c + Vector2(0, 0.10) * s + Vector2(0, mouth_h * 0.35), mouth_w * 0.62, mouth_h * 0.45, Color(0.98, 0.48, 0.56))
	else:
		StorybookArt._draw_smile(self, c + Vector2(0, 0.06) * s, 0.12 * s, lw)

	# Soft speech glow aura when Pip is talking
	if VoiceManager.is_speaking:
		var pulse := 0.5 + 0.5 * sin(_time * 8.0)
		draw_arc(c + Vector2(0, -0.08) * s, 0.74 * s, 0.0, TAU, 36, Color(1.0, 0.92, 0.40, 0.24 + 0.20 * pulse), 4.0, true)
