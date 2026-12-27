class_name HubScreen
extends Control
## Sunny Sprouts Storybook Hub — 8 colorful, tactile mini-game adventure cards!

signal launch_game(game_id: String)

const GAMES: Array[Dictionary] = [
	{"id": "animals", "title": "Animal Meadow", "sub": "Tap the animal!", "kind": "animal", "key": "lion", "col": UiTheme.SUN_GOLD},
	{"id": "colors", "title": "Rainbow Paint", "sub": "Find the color!", "kind": "item", "key": "strawberry", "col": UiTheme.CORAL},
	{"id": "counting", "title": "Counting Garden", "sub": "Count 1 to 10!", "kind": "item", "key": "apple", "col": UiTheme.MINT},
	{"id": "letters", "title": "ABC Bubbles", "sub": "Pop the letters!", "kind": "text", "key": "A", "col": UiTheme.SKY},
	{"id": "shapes", "title": "Shape Workshop", "sub": "Match shapes!", "kind": "shape", "key": "star", "col": UiTheme.LAVENDER},
	{"id": "sounds", "title": "Sound Detective", "sub": "Who said that?", "kind": "animal", "key": "frog", "col": Color(0.32, 0.78, 0.44)},
	{"id": "memory", "title": "Peek-a-Boo Pairs", "sub": "Match 2 cards!", "kind": "animal", "key": "cat", "col": UiTheme.PINK},
	{"id": "patterns", "title": "Pattern Train", "sub": "What comes next?", "kind": "item", "key": "butterfly", "col": Color(0.98, 0.58, 0.22)},
]

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)
	add_child(vb)

	var title := Label.new()
	title.text = "Sunny Sprouts"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color(0.22, 0.42, 0.62))
	title.add_theme_constant_override("outline_size", 10)
	vb.add_child(title)

	var center := CenterContainer.new()
	vb.add_child(center)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 18)
	center.add_child(grid)

	for g in GAMES:
		var card := StorybookCard.new()
		card.card_id = str(g["id"])
		card.art_kind = str(g["kind"])
		card.art_key = str(g["key"])
		card.label_text = str(g["title"])
		card.sub_label = str(g["sub"])
		var col: Color = g["col"]
		card.border_color = col
		card.badge_color = col
		card.accent_color = UiTheme.CREAM
		card.font_size_override = 66
		card.custom_minimum_size = Vector2(238, 178)
		card.pressed.connect(func(c: StorybookCard):
			SfxManager.play("tap")
			launch_game.emit(c.card_id)
		)
		grid.add_child(card)
