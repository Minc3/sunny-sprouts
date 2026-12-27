extends Node
## Persistent player progress, settings, stars, and collectible stickers.

signal stars_changed(new_total: int)
signal sticker_unlocked(sticker_id: String)
signal settings_changed

const SAVE_PATH := "user://sunny_sprouts_save.json"

const STICKER_CATALOG: Array[Dictionary] = [
	{"id": "lion", "name": "Sunny Lion", "kind": "animal", "key": "lion", "stars_needed": 1},
	{"id": "duck", "name": "Splashy Duck", "kind": "animal", "key": "duck", "stars_needed": 2},
	{"id": "frog", "name": "Bouncy Frog", "kind": "animal", "key": "frog", "stars_needed": 3},
	{"id": "star", "name": "Twinkle Star", "kind": "shape", "key": "star", "stars_needed": 4},
	{"id": "cat", "name": "Cozy Kitty", "kind": "animal", "key": "cat", "stars_needed": 5},
	{"id": "elephant", "name": "Gentle Ellie", "kind": "animal", "key": "elephant", "stars_needed": 6},
	{"id": "strawberry", "name": "Sweet Berry", "kind": "item", "key": "strawberry", "stars_needed": 7},
	{"id": "dog", "name": "Happy Puppy", "kind": "animal", "key": "dog", "stars_needed": 8},
	{"id": "owl", "name": "Wise Owl", "kind": "animal", "key": "owl", "stars_needed": 9},
	{"id": "heart", "name": "Super Heart", "kind": "shape", "key": "heart", "stars_needed": 10},
	{"id": "pig", "name": "Pink Piggy", "kind": "animal", "key": "pig", "stars_needed": 11},
	{"id": "cow", "name": "Farm Cow", "kind": "animal", "key": "cow", "stars_needed": 12},
	{"id": "monkey", "name": "Silly Monkey", "kind": "animal", "key": "monkey", "stars_needed": 13},
	{"id": "whale", "name": "Ocean Whale", "kind": "animal", "key": "whale", "stars_needed": 14},
	{"id": "penguin", "name": "Icy Penguin", "kind": "animal", "key": "penguin", "stars_needed": 15},
	{"id": "moon", "name": "Dreamy Moon", "kind": "shape", "key": "moon", "stars_needed": 16},
]

var stars: int = 0
var unlocked_stickers: Array[String] = []
var skill_rounds: Dictionary = {
	"animals": 0,
	"colors": 0,
	"counting": 0,
	"letters": 0,
	"shapes": 0,
	"sounds": 0,
	"memory": 0,
	"patterns": 0,
}

# Settings
var age_mode: String = "little" # "little" (ages 2-4, 3-4 options) or "super" (ages 5-7, 4-6 options)
var show_captions: bool = true
var music_enabled: bool = true
var sfx_enabled: bool = true
var has_welcomed: bool = false

func _ready() -> void:
	load_progress()

func get_choice_count(default_little: int = 3, default_super: int = 6) -> int:
	return default_little if age_mode == "little" else default_super

func award_star(skill_id: String) -> String:
	stars += 1
	if skill_rounds.has(skill_id):
		skill_rounds[skill_id] = int(skill_rounds[skill_id]) + 1
	var newly_unlocked := ""
	for entry in STICKER_CATALOG:
		var sid: String = entry["id"]
		if stars >= int(entry["stars_needed"]) and not unlocked_stickers.has(sid):
			unlocked_stickers.append(sid)
			newly_unlocked = sid
			sticker_unlocked.emit(sid)
			break
	save_progress()
	stars_changed.emit(stars)
	return newly_unlocked

func is_sticker_unlocked(sticker_id: String) -> bool:
	return unlocked_stickers.has(sticker_id)

func set_age_mode(mode: String) -> void:
	age_mode = mode
	save_progress()
	settings_changed.emit()

func set_show_captions(enabled: bool) -> void:
	show_captions = enabled
	save_progress()
	settings_changed.emit()

func set_music_enabled(enabled: bool) -> void:
	music_enabled = enabled
	save_progress()
	settings_changed.emit()

func set_sfx_enabled(enabled: bool) -> void:
	sfx_enabled = enabled
	save_progress()
	settings_changed.emit()

func reset_progress() -> void:
	stars = 0
	unlocked_stickers.clear()
	for k in skill_rounds.keys():
		skill_rounds[k] = 0
	save_progress()
	stars_changed.emit(stars)
	settings_changed.emit()

func save_progress() -> void:
	var data := {
		"stars": stars,
		"unlocked_stickers": unlocked_stickers,
		"skill_rounds": skill_rounds,
		"age_mode": age_mode,
		"show_captions": show_captions,
		"music_enabled": music_enabled,
		"sfx_enabled": sfx_enabled,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	stars = int(parsed.get("stars", 0))
	unlocked_stickers.clear()
	for s in parsed.get("unlocked_stickers", []):
		unlocked_stickers.append(str(s))
	var saved_skills = parsed.get("skill_rounds", {})
	if typeof(saved_skills) == TYPE_DICTIONARY:
		for k in skill_rounds.keys():
			skill_rounds[k] = int(saved_skills.get(k, 0))
	age_mode = str(parsed.get("age_mode", "little"))
	show_captions = bool(parsed.get("show_captions", true))
	music_enabled = bool(parsed.get("music_enabled", true))
	sfx_enabled = bool(parsed.get("sfx_enabled", true))
