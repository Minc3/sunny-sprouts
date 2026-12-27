class_name HubScreen
extends Control
## Sunny Sprouts Storybook Hub — 11 colorful, tactile mini-game adventure cards (6 + 5 centered)!

signal launch_game(game_id: String)

const GAMES_ROW_1: Array[Dictionary] = [
	{"id": "animals", "title": "Animal Meadow", "sub": "24 Animals!", "kind": "animal", "key": "panda", "col": UiTheme.SUN_GOLD},
	{"id": "habitats", "title": "Animal Homes", "sub": "Where do I live?", "kind": "habitat", "key": "farm", "col": Color(0.88, 0.34, 0.28)},
	{"id": "colors", "title": "Rainbow Paint", "sub": "Find the color!", "kind": "item", "key": "strawberry", "col": UiTheme.CORAL},
	{"id": "counting", "title": "Counting Garden", "sub": "Count 1 to 10!", "kind": "item", "key": "apple", "col": UiTheme.MINT},
	{"id": "numbers", "title": "Number Pop", "sub": "Hear & tap!", "kind": "text", "key": "7", "col": Color(0.20, 0.72, 0.78)},
	{"id": "letters", "title": "ABC Bubbles", "sub": "Pop letters!", "kind": "text", "key": "A", "col": UiTheme.SKY},
]

const GAMES_ROW_2: Array[Dictionary] = [
	{"id": "shapes", "title": "Shape Workshop", "sub": "Match shapes!", "kind": "shape", "key": "star", "col": UiTheme.LAVENDER},
	{"id": "drawing", "title": "Shape Tracer", "sub": "Draw shapes!", "kind": "shape", "key": "heart", "col": Color(0.95, 0.36, 0.54)},
	{"id": "sounds", "title": "Sound Detective", "sub": "Who said that?", "kind": "animal", "key": "koala", "col": Color(0.32, 0.78, 0.44)},
	{"id": "memory", "title": "Peek-a-Boo", "sub": "Match pairs!", "kind": "animal", "key": "bunny", "col": UiTheme.PINK},
	{"id": "patterns", "title": "Pattern Train", "sub": "What's next?", "kind": "item", "key": "butterfly", "col": Color(0.98, 0.58, 0.22)},
]

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var vb := VBoxContainer.new()
	add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)

	var title := Label.new()
	title.text = "Sunny Sprouts"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.add_theme_color_override("font_outline_color", Color(0.22, 0.42, 0.62))
	title.add_theme_constant_override("outline_size", 10)
	vb.add_child(title)

	vb.add_child(_make_row(GAMES_ROW_1, Vector2(198, 170), 10))
	vb.add_child(_make_row(GAMES_ROW_2, Vector2(204, 170), 12))

func _make_row(games: Array[Dictionary], card_sz: Vector2, sep: int = 12) -> CenterContainer:
	var center := CenterContainer.new()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", sep)
	center.add_child(row)

	for g in games:
		var card := StorybookCard.new()
		card.card_id = str(g["id"])
		card.art_kind = str(g["kind"])
		card.art_key = str(g["key"])
		card.label_text = str(g["title"])
		card.sub_label = str(g["sub"])
		var col: Color = g["col"]
		card.border_color = col
		card.badge_color = col if str(g["kind"]) != "habitat" else Color.TRANSPARENT
		card.accent_color = UiTheme.CREAM
		card.font_size_override = 58
		card.custom_minimum_size = card_sz
		card.pressed.connect(func(c: StorybookCard):
			SfxManager.play("tap")
			launch_game.emit(c.card_id)
		)
		row.add_child(card)
	return center
