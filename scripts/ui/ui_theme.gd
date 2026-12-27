class_name UiTheme
extends RefCounted
## Cohesive storybook gouache palette and reusable rounded StyleBox factories.

const CREAM := Color(1.0, 0.985, 0.94, 1.0)
const CREAM_WARM := Color(0.99, 0.95, 0.86, 1.0)
const INK := Color(0.22, 0.17, 0.14, 1.0)
const INK_SOFT := Color(0.42, 0.34, 0.28, 1.0)
const SUN_GOLD := Color(1.0, 0.80, 0.20, 1.0)
const SUN_DARK := Color(0.90, 0.58, 0.08, 1.0)
const CORAL := Color(0.98, 0.45, 0.36, 1.0)
const CORAL_DARK := Color(0.82, 0.28, 0.22, 1.0)
const MINT := Color(0.30, 0.78, 0.56, 1.0)
const MINT_DARK := Color(0.18, 0.58, 0.40, 1.0)
const SKY := Color(0.32, 0.68, 0.96, 1.0)
const SKY_DARK := Color(0.18, 0.48, 0.80, 1.0)
const LAVENDER := Color(0.64, 0.46, 0.94, 1.0)
const LAVENDER_DARK := Color(0.46, 0.28, 0.78, 1.0)
const PINK := Color(0.96, 0.50, 0.74, 1.0)
const PINK_DARK := Color(0.78, 0.30, 0.56, 1.0)
const WOOD := Color(0.76, 0.53, 0.32, 1.0)
const WOOD_DARK := Color(0.56, 0.36, 0.18, 1.0)

static func make_panel(bg: Color = CREAM, border: Color = Color(0.92, 0.85, 0.72), radius: int = 24, border_w: int = 4, shadow_size: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.18, 0.14, 0.10, 0.18)
	sb.shadow_size = shadow_size
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb

static func style_pill_button(btn: Button, bg: Color, border: Color, font_color: Color = Color.WHITE, font_size: int = 22, radius: int = 26) -> void:
	var normal := make_panel(bg, border, radius, 4, 6)
	normal.border_width_bottom = 7
	var hover := make_panel(bg.lightened(0.08), border, radius, 4, 7)
	hover.border_width_bottom = 7
	var pressed := make_panel(bg.darkened(0.06), border, radius, 4, 2)
	pressed.border_width_bottom = 3
	pressed.shadow_offset = Vector2(0, 2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_color_override("font_color", font_color)
	btn.add_theme_color_override("font_hover_color", font_color)
	btn.add_theme_color_override("font_pressed_color", font_color)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
