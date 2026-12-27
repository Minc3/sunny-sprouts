class_name StickerBookScreen
extends Control
## Collectible 16-Sticker Album — unlocked by earning Golden Stars across mini-games!
## Tap any unlocked sticker to make it DANCE with music notes, confetti, and Pip's voice!

signal confetti_burst(pos: Vector2)
signal celebrate_pip

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	VoiceManager.speak("sticker_intro", true)

func _build_ui() -> void:
	var vb := VBoxContainer.new()
	add_child(vb)
	vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 10)

	var header := Label.new()
	header.text = "My Sticker Book (" + str(GameState.unlocked_stickers.size()) + " / " + str(GameState.STICKER_CATALOG.size()) + ")"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 32)
	header.add_theme_color_override("font_color", Color.WHITE)
	header.add_theme_color_override("font_outline_color", UiTheme.LAVENDER_DARK)
	header.add_theme_constant_override("outline_size", 8)
	vb.add_child(header)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(960, 415)
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 16)
	center.add_child(grid)

	for entry in GameState.STICKER_CATALOG:
		var sid: String = entry["id"]
		var unlocked := GameState.is_sticker_unlocked(sid)
		var card := StorybookCard.new()
		card.card_id = sid
		card.art_kind = str(entry["kind"])
		card.art_key = str(entry["key"])
		card.is_silhouette = not unlocked
		var needed := int(entry["stars_needed"])
		card.label_text = str(entry["name"]) if unlocked else (str(needed) + (" Star" if needed == 1 else " Stars"))
		card.accent_color = UiTheme.CREAM if unlocked else Color(0.93, 0.90, 0.84, 0.85)
		card.border_color = UiTheme.SUN_GOLD if unlocked else Color(0.76, 0.72, 0.66)
		card.custom_minimum_size = Vector2(210, 170)
		card.pressed.connect(func(c: StorybookCard):
			if GameState.is_sticker_unlocked(sid):
				# Real joyful dance animation with rocking, hopping, squash-stretch, and musical notes!
				c.dance()
				SfxManager.play("fanfare")
				celebrate_pip.emit()
				confetti_burst.emit(c.global_position + c.size * 0.5)
				if str(entry["kind"]) == "animal":
					VoiceManager.speak("animal_name_" + str(entry["key"]), false)
				else:
					VoiceManager.speak_random(["praise_1", "praise_2", "praise_4"])
			else:
				c.shake()
				SfxManager.play("oops")
		)
		grid.add_child(card)
