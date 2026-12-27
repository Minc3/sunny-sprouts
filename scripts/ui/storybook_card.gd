class_name StorybookCard
extends Control
## Chunky, tactile, bouncy storybook card button for mini-game choices,
## stickers, memory tiles, and hub tiles.

signal pressed(card: StorybookCard)

var card_id: String = ""
var art_kind: String = "" # "animal", "item", "shape", "color", "text", "silhouette"
var art_key: String = ""
var label_text: String = ""
var sub_label: String = ""
var accent_color: Color = UiTheme.CREAM
var border_color: Color = Color(0.90, 0.82, 0.68)
var badge_color: Color = Color.TRANSPARENT
var is_silhouette: bool = false
var is_face_down: bool = false
var is_matched: bool = false
var disabled: bool = false
var font_size_override: int = 0
var shape_color_override: Color = Color.TRANSPARENT

var _time: float = 0.0
var _phase: float = 0.0
var _hover: bool = false
var _down: bool = false
var _scale_anim: float = 1.0
var _shake_timer: float = 0.0
var _celebrate_timer: float = 0.0
var _dance_timer: float = 0.0
var _flip_scale_x: float = 1.0

var _shadow_sb: StyleBoxFlat
var _body_sb: StyleBoxFlat
var _hi_sb: StyleBoxFlat

func _ready() -> void:
	_phase = randf() * TAU
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(func(): _hover = true)
	mouse_exited.connect(func(): _hover = false; _down = false)

	_shadow_sb = StyleBoxFlat.new()
	_shadow_sb.bg_color = Color(0.16, 0.12, 0.08, 0.18)
	_shadow_sb.set_corner_radius_all(26)

	_body_sb = StyleBoxFlat.new()
	_body_sb.set_border_width_all(5)
	_body_sb.border_width_bottom = 9
	_body_sb.set_corner_radius_all(26)

	_hi_sb = StyleBoxFlat.new()
	_hi_sb.bg_color = Color(1.0, 1.0, 1.0, 0.32)
	_hi_sb.set_corner_radius_all(14)

func shake() -> void:
	_shake_timer = 0.42

func celebrate() -> void:
	_celebrate_timer = 0.65

func dance() -> void:
	_dance_timer = 2.4
	_celebrate_timer = 0.85

func animate_flip(face_down_after: bool) -> void:
	var tw := create_tween()
	tw.tween_property(self, "_flip_scale_x", 0.04, 0.12).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func(): is_face_down = face_down_after)
	tw.tween_property(self, "_flip_scale_x", 1.0, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_down = true
		else:
			if _down:
				_down = false
				pressed.emit(self)

func _process(delta: float) -> void:
	_time += delta
	if _shake_timer > 0.0:
		_shake_timer = maxf(0.0, _shake_timer - delta)
	if _celebrate_timer > 0.0:
		_celebrate_timer = maxf(0.0, _celebrate_timer - delta)
	if _dance_timer > 0.0:
		_dance_timer = maxf(0.0, _dance_timer - delta)

	var target_s := 1.0
	if _down:
		target_s = 0.93
	elif _dance_timer > 0.0:
		target_s = 1.06 + sin(_time * 16.0) * 0.06
	elif _celebrate_timer > 0.0:
		target_s = 1.0 + sin((_celebrate_timer / 0.65) * PI) * 0.12
	elif _hover and not disabled:
		target_s = 1.045
	_scale_anim = lerpf(_scale_anim, target_s, clampf(delta * 16.0, 0.0, 1.0))
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return

	var shake_x := sin(_shake_timer * 42.0) * 9.0 if _shake_timer > 0.0 else 0.0
	var dance_rot := 0.0
	var dance_hop := 0.0
	var dance_sx := 1.0
	var dance_sy := 1.0
	if _dance_timer > 0.0:
		var env := clampf(_dance_timer / 0.35, 0.0, 1.0)
		var beat := _time * 11.5
		dance_rot = sin(beat) * 0.16 * env
		dance_hop = -absf(sin(beat)) * 16.0 * env
		var squash := sin(beat * 2.0) * 0.08 * env
		dance_sx = 1.0 + squash
		dance_sy = 1.0 - squash

	var center := size * 0.5 + Vector2(shake_x, dance_hop)
	var sx := _scale_anim * _flip_scale_x * dance_sx
	var sy := _scale_anim * dance_sy

	draw_set_transform(center, dance_rot, Vector2(sx, sy))

	var half := size * 0.5
	var rect := Rect2(-half + Vector2(4, 4), size - Vector2(8, 12))

	# Soft card drop shadow (reusing pre-allocated StyleBoxFlat — zero per-frame allocations)
	draw_style_box(_shadow_sb, Rect2(rect.position + Vector2(0, 7), rect.size))

	# Main card body
	var bg := accent_color
	var bdr := border_color
	if is_face_down:
		bg = UiTheme.SKY
		bdr = UiTheme.SKY_DARK
	elif _celebrate_timer > 0.0 or is_matched:
		bdr = UiTheme.SUN_GOLD

	_body_sb.bg_color = bg
	_body_sb.border_color = bdr
	draw_style_box(_body_sb, rect)

	# Subtle glossy top highlight
	var hi_rect := Rect2(rect.position + Vector2(14, 8), Vector2(rect.size.x - 28, rect.size.y * 0.18))
	draw_style_box(_hi_sb, hi_rect)

	var font := ThemeDB.fallback_font

	if is_face_down:
		# Cute star pattern on card back
		StorybookArt.draw_shape(self, "star", Vector2(0, 0), minf(w, h) * 0.28, Color(1.0, 0.90, 0.36), _time, false)
	else:
		var has_lbl := label_text != ""
		var has_sub := sub_label != ""
		var art_y := -h * 0.14 if has_sub else (-h * 0.08 if has_lbl else 0.0)
		var art_r := minf(w, h) * (0.28 if has_sub else (0.31 if has_lbl else 0.38))

		if badge_color.a > 0.01:
			draw_circle(Vector2(0, art_y), art_r * 1.05, Color(badge_color.r, badge_color.g, badge_color.b, 0.22))

		if art_kind == "color":
			draw_circle(Vector2(0, art_y), art_r * 0.92, badge_color)
			draw_arc(Vector2(0, art_y), art_r * 0.92, 0.0, TAU, 32, badge_color.darkened(0.2), 4.0, true)
		elif art_kind == "text":
			var big_size := font_size_override if font_size_override > 0 else int(minf(w, h) * 0.44)
			var txt_col := badge_color if badge_color.a > 0.01 else UiTheme.INK
			var ts := font.get_string_size(art_key, HORIZONTAL_ALIGNMENT_CENTER, -1, big_size)
			draw_string(font, Vector2(-ts.x * 0.5, art_y + ts.y * 0.32), art_key, HORIZONTAL_ALIGNMENT_LEFT, -1, big_size, txt_col)
		elif art_kind == "shape" and shape_color_override.a > 0.01 and not is_silhouette:
			StorybookArt.draw_shape(self, art_key, Vector2(0, art_y), art_r, shape_color_override, _time, false)
		elif art_kind != "":
			StorybookArt.draw_illustration(self, art_kind, art_key, Vector2(0, art_y), art_r, _time, is_silhouette, _phase)
			if is_silhouette and art_kind != "shape":
				var qts := font.get_string_size("?", HORIZONTAL_ALIGNMENT_CENTER, -1, 36)
				draw_string(font, Vector2(-qts.x * 0.5, art_y + qts.y * 0.30), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(0.45, 0.40, 0.34, 0.65))

		if has_lbl:
			var lsize := clampi(int(minf(w, h) * (0.125 if has_sub else 0.135)), 16, 25)
			var ts := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, lsize)
			var ly := half.y - (39.0 if has_sub else 24.0)
			draw_string(font, Vector2(-ts.x * 0.5, ly), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, lsize, UiTheme.INK)

		if has_sub:
			var ssize := 14
			var ts2 := font.get_string_size(sub_label, HORIZONTAL_ALIGNMENT_CENTER, -1, ssize)
			draw_string(font, Vector2(-ts2.x * 0.5, half.y - 21.0), sub_label, HORIZONTAL_ALIGNMENT_LEFT, -1, ssize, UiTheme.INK_SOFT)

	# Dancing musical notes & joyful sparkles!
	if _dance_timer > 0.0:
		var env := clampf(_dance_timer / 0.4, 0.0, 1.0)
		var note_cols := [UiTheme.CORAL, UiTheme.SKY, UiTheme.SUN_GOLD, UiTheme.PINK]
		for i in range(4):
			var a := _time * 3.8 + float(i) * (PI * 0.5)
			var np := Vector2(cos(a) * w * 0.44, sin(a) * h * 0.40 - 10.0)
			var nc: Color = note_cols[i % note_cols.size()]
			nc.a = env
			# Cute musical eighth note!
			draw_circle(np, 6.0 * env, nc)
			draw_line(np + Vector2(5.0 * env, 0), np + Vector2(5.0 * env, -18.0 * env), nc, 3.0)
			draw_line(np + Vector2(5.0 * env, -18.0 * env), np + Vector2(14.0 * env, -14.0 * env), nc, 3.5)

	# Golden sparkle ring on celebrate (guarded against sub-pixel degenerate polygons)
	if _celebrate_timer > 0.0:
		var p := _celebrate_timer / 0.65
		var star_r := 14.0 * p
		if star_r >= 3.0:
			for i in range(6):
				var a := TAU * float(i) / 6.0 + _time * 4.0
				var sp := Vector2(cos(a) * w * 0.45, sin(a) * h * 0.45)
				StorybookArt.draw_shape(self, "star", sp, star_r, UiTheme.SUN_GOLD, 0.0, false)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
