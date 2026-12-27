extends Node
## Plays pre-rendered human-like Kokoro-82M neural voice clips with queueing,
## live captions, music ducking, and real-time lip-sync amplitude tracking.

signal caption_changed(text: String)
signal speaking_changed(is_speaking: bool)
signal queue_finished

const VOICE_DIR := "res://assets/audio/voice/"
const MANIFEST_PATH := "res://assets/audio/voice/manifest.json"

var _player: AudioStreamPlayer
var _fallback_timer: Timer
var _manifest: Dictionary = {}
var _stream_cache: Dictionary = {}
var _queue: Array[String] = []
var _last_prompt_id: String = ""
var _current_id: String = ""
var _voice_bus_idx: int = -1
var _music_bus_idx: int = -1

var is_speaking: bool = false
var mouth_openness: float = 0.0
var current_caption: String = ""

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = &"Voice"
	add_child(_player)
	_player.finished.connect(_on_clip_finished)

	_fallback_timer = Timer.new()
	_fallback_timer.one_shot = true
	_fallback_timer.timeout.connect(_on_clip_finished)
	add_child(_fallback_timer)

	_voice_bus_idx = AudioServer.get_bus_index(&"Voice")
	_music_bus_idx = AudioServer.get_bus_index(&"Music")
	_load_manifest()

func _load_manifest() -> void:
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_manifest = parsed

func _process(delta: float) -> void:
	# Smooth real-time lip-sync amplitude from the Voice audio bus
	var target_open := 0.0
	if _player.playing and _voice_bus_idx >= 0:
		var db := AudioServer.get_bus_peak_volume_left_db(_voice_bus_idx, 0)
		var linear := db_to_linear(db)
		if is_finite(linear):
			target_open = clampf(linear * 3.8, 0.0, 1.0)
	mouth_openness = lerpf(mouth_openness, target_open, clampf(delta * 24.0, 0.0, 1.0))

	# Gentle music ducking while Pip speaks
	if _music_bus_idx >= 0:
		var target_db := -21.0 if is_speaking else -14.0
		var cur_db := AudioServer.get_bus_volume_db(_music_bus_idx)
		AudioServer.set_bus_volume_db(_music_bus_idx, lerpf(cur_db, target_db, clampf(delta * 6.0, 0.0, 1.0)))

func get_caption(clip_id: String) -> String:
	return str(_manifest.get(clip_id, ""))

func speak(clip_id: String, remember_as_prompt: bool = false, fallback_caption: String = "") -> void:
	_queue.clear()
	if remember_as_prompt:
		_last_prompt_id = clip_id
	_play_now(clip_id, fallback_caption)

func speak_sequence(clip_ids: Array[String], prompt_id_to_remember: String = "") -> void:
	_queue.clear()
	if clip_ids.is_empty():
		return
	if prompt_id_to_remember != "":
		_last_prompt_id = prompt_id_to_remember
	for i in range(1, clip_ids.size()):
		_queue.append(clip_ids[i])
	_play_now(clip_ids[0])

func speak_random(clip_ids: Array[String]) -> void:
	if clip_ids.is_empty():
		return
	speak(clip_ids[randi() % clip_ids.size()], false)

func repeat_last_prompt() -> void:
	if _last_prompt_id != "":
		speak(_last_prompt_id, true)
	elif _current_id != "":
		speak(_current_id, false)

func stop_voice() -> void:
	_queue.clear()
	_fallback_timer.stop()
	_player.stop()
	if is_speaking:
		is_speaking = false
		speaking_changed.emit(false)

func _load_stream(clip_id: String) -> AudioStream:
	if _stream_cache.has(clip_id):
		return _stream_cache[clip_id]
	var path := VOICE_DIR + clip_id + ".wav"
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if stream:
		_stream_cache[clip_id] = stream
	return stream

func _play_now(clip_id: String, fallback_caption: String = "") -> void:
	_current_id = clip_id
	var caption := get_caption(clip_id)
	if caption == "" and fallback_caption != "":
		caption = fallback_caption
	current_caption = caption
	caption_changed.emit(current_caption)

	_fallback_timer.stop()
	_player.stop()
	var stream := _load_stream(clip_id)
	if stream:
		_player.stream = stream
		_player.play()
		if not is_speaking:
			is_speaking = true
			speaking_changed.emit(true)
	else:
		# Graceful timer fallback if clip isn't loaded yet
		if not is_speaking:
			is_speaking = true
			speaking_changed.emit(true)
		_fallback_timer.start(1.2)

func _on_clip_finished() -> void:
	if not _queue.is_empty():
		var next_id: String = _queue.pop_front()
		_play_now(next_id)
		return
	is_speaking = false
	speaking_changed.emit(false)
	queue_finished.emit()
