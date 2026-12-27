extends Node
## Persistent player progress, settings, stars, collectible stickers,
## and global + per-game difficulty levels (easy / medium / hard).

signal stars_changed(new_total: int)
signal sticker_unlocked(sticker_id: String)
signal settings_changed

const SAVE_PATH := "user://sunny_sprouts_save.json"
const DIFFICULTIES: Array[String] = ["easy", "medium", "hard"]

const GAME_LABELS := {
	"animals": "Animal Meadow",
	"colors": "Rainbow Paint",
	"counting": "Counting Garden",
	"letters": "ABC Bubbles",
	"shapes": "Shape Workshop",
	"sounds": "Sound Detective",
	"memory": "Peek-a-Boo Pairs",
	"patterns": "Pattern Train",
	"numbers": "Number Pop",
	"drawing": "Shape Tracer",
	"habitats": "Animal Homes",
}

const STICKER_CATALOG: Array[Dictionary] = [
	{"id": "lion", "name": "Sunny Lion", "kind": "animal", "key": "lion", "stars_needed": 1},
	{"id": "panda", "name": "Cuddly Panda", "kind": "animal", "key": "panda", "stars_needed": 2},
	{"id": "bunny", "name": "Fluffy Bunny", "kind": "animal", "key": "bunny", "stars_needed": 3},
	{"id": "duck", "name": "Splashy Duck", "kind": "animal", "key": "duck", "stars_needed": 4},
	{"id": "frog", "name": "Bouncy Frog", "kind": "animal", "key": "frog", "stars_needed": 5},
	{"id": "star", "name": "Twinkle Star", "kind": "shape", "key": "star", "stars_needed": 6},
	{"id": "koala", "name": "Sleepy Koala", "kind": "animal", "key": "koala", "stars_needed": 7},
	{"id": "cat", "name": "Cozy Kitty", "kind": "animal", "key": "cat", "stars_needed": 8},
	{"id": "elephant", "name": "Gentle Ellie", "kind": "animal", "key": "elephant", "stars_needed": 9},
	{"id": "giraffe", "name": "Tall Giraffe", "kind": "animal", "key": "giraffe", "stars_needed": 10},
	{"id": "dog", "name": "Happy Puppy", "kind": "animal", "key": "dog", "stars_needed": 11},
	{"id": "tiger", "name": "Stripy Tiger", "kind": "animal", "key": "tiger", "stars_needed": 12},
	{"id": "owl", "name": "Wise Owl", "kind": "animal", "key": "owl", "stars_needed": 13},
	{"id": "bee", "name": "Buzzy Bee", "kind": "animal", "key": "bee", "stars_needed": 14},
	{"id": "turtle", "name": "Happy Turtle", "kind": "animal", "key": "turtle", "stars_needed": 15},
	{"id": "pig", "name": "Pink Piggy", "kind": "animal", "key": "pig", "stars_needed": 16},
	{"id": "zebra", "name": "Stripy Zebra", "kind": "animal", "key": "zebra", "stars_needed": 17},
	{"id": "sheep", "name": "Woolly Sheep", "kind": "animal", "key": "sheep", "stars_needed": 18},
	{"id": "cow", "name": "Farm Cow", "kind": "animal", "key": "cow", "stars_needed": 19},
	{"id": "horse", "name": "Fast Horse", "kind": "animal", "key": "horse", "stars_needed": 20},
	{"id": "bear", "name": "Honey Bear", "kind": "animal", "key": "bear", "stars_needed": 21},
	{"id": "monkey", "name": "Silly Monkey", "kind": "animal", "key": "monkey", "stars_needed": 22},
	{"id": "whale", "name": "Ocean Whale", "kind": "animal", "key": "whale", "stars_needed": 23},
	{"id": "penguin", "name": "Icy Penguin", "kind": "animal", "key": "penguin", "stars_needed": 24},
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
	"numbers": 0,
	"drawing": 0,
	"habitats": 0,
}

# Global default difficulty ("easy", "medium", "hard") + optional per-game overrides
var age_mode: String = "easy" # kept name for backwards save compatibility ("little"->"easy", "super"->"hard")
var game_difficulties: Dictionary = {} # skill_id -> "easy" | "medium" | "hard"
var show_captions: bool = true
var music_enabled: bool = true
var sfx_enabled: bool = true
var has_welcomed: bool = false

func _ready() -> void:
	load_progress()

func get_game_difficulty(skill_id: String) -> String:
	if game_difficulties.has(skill_id):
		var d := str(game_difficulties[skill_id])
		if DIFFICULTIES.has(d):
			return d
	return age_mode

func set_game_difficulty(skill_id: String, diff: String) -> void:
	if DIFFICULTIES.has(diff):
		game_difficulties[skill_id] = diff
		save_progress()
		settings_changed.emit()

func cycle_game_difficulty(skill_id: String) -> String:
	var cur := get_game_difficulty(skill_id)
	var idx := DIFFICULTIES.find(cur)
	var nxt := DIFFICULTIES[(idx + 1) % DIFFICULTIES.size()]
	set_game_difficulty(skill_id, nxt)
	return nxt

func get_choice_count_for(skill_id: String, easy_n: int = 3, med_n: int = 4, hard_n: int = 6) -> int:
	match get_game_difficulty(skill_id):
		"hard": return hard_n
		"medium": return med_n
		_: return easy_n

func get_choice_count(default_little: int = 3, default_super: int = 6) -> int:
	return default_little if age_mode == "easy" else default_super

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
	var normalized := _normalize_diff(mode)
	age_mode = normalized
	game_difficulties.clear()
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

func _normalize_diff(raw: String) -> String:
	match raw:
		"little", "easy": return "easy"
		"medium": return "medium"
		"super", "hard": return "hard"
		_: return "easy"

func save_progress() -> void:
	var data := {
		"stars": stars,
		"unlocked_stickers": unlocked_stickers,
		"skill_rounds": skill_rounds,
		"age_mode": age_mode,
		"game_difficulties": game_difficulties,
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
	age_mode = _normalize_diff(str(parsed.get("age_mode", "easy")))
	game_difficulties.clear()
	var saved_gd = parsed.get("game_difficulties", {})
	if typeof(saved_gd) == TYPE_DICTIONARY:
		for k in saved_gd.keys():
			game_difficulties[str(k)] = _normalize_diff(str(saved_gd[k]))
	show_captions = bool(parsed.get("show_captions", true))
	music_enabled = bool(parsed.get("music_enabled", true))
	sfx_enabled = bool(parsed.get("sfx_enabled", true))
