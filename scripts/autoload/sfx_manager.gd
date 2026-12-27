extends Node
## Warm procedural acoustic sound effects (wooden marimba, bubble pops, gentle boing,
## celebratory sparkle fanfare, train whistle) + soft marimba background lullaby.

const SAMPLE_RATE := 22050

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _music_player: AudioStreamPlayer
var _sounds: Dictionary = {}

func _ready() -> void:
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_sfx_players.append(p)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = &"Music"
	add_child(_music_player)

	_build_sounds()
	_update_music()
	GameState.settings_changed.connect(_update_music)

func _update_music() -> void:
	if GameState.music_enabled:
		if not _music_player.playing and _sounds.has("lullaby"):
			_music_player.stream = _sounds["lullaby"]
			_music_player.play()
	else:
		_music_player.stop()

func play(sound_name: String, pitch_variance: float = 0.04) -> void:
	if not GameState.sfx_enabled:
		return
	if not _sounds.has(sound_name):
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stop()
	p.stream = _sounds[sound_name]
	p.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance)
	p.play()

func play_marimba_note(semitone_offset: int) -> void:
	if not GameState.sfx_enabled:
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stop()
	p.stream = _sounds["marimba_c"]
	p.pitch_scale = pow(2.0, float(semitone_offset) / 12.0)
	p.play()

func _build_sounds() -> void:
	# Soft wooden tap click
	_sounds["tap"] = _make_marimba_chord([523.25], 0.14, 18.0, 0.45)
	# Base C5 marimba for counting scale
	_sounds["marimba_c"] = _make_marimba_chord([523.25], 0.34, 8.5, 0.55)
	# Cheerful rising 3-note chime (C5 - E5 - G5)
	_sounds["correct"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.07, 0.32, 0.55)
	# Celebratory fanfare when finishing a 5-round game
	_sounds["fanfare"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 987.77, 1046.5, 1318.5], 0.085, 0.42, 0.6)
	# Gentle friendly boing (never harsh!)
	_sounds["oops"] = _make_boing(260.0, 210.0, 0.24, 0.35)
	# Soap bubble pop
	_sounds["pop"] = _make_pop(0.11, 0.55)
	# Card flip soft whoosh
	_sounds["flip"] = _make_boing(360.0, 520.0, 0.12, 0.28)
	# Train whistle ("Choo-choo!")
	_sounds["train"] = _make_train_whistle()
	# Gentle looping marimba meadow melody (8 seconds seamless loop)
	_sounds["lullaby"] = _make_lullaby_loop()

func _samples_to_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(round(samples[i] * 32767.0)), -32768, 32767)
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.data = bytes
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = maxi(0, samples.size() - 1)
	return wav

func _make_marimba_chord(freqs: Array, duration: float, decay: float, amp: float) -> AudioStreamWAV:
	var n := int(duration * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var attack := clampf(t / 0.008, 0.0, 1.0)
		var env := attack * exp(-t * decay)
		var s := 0.0
		for f in freqs:
			s += sin(TAU * f * t) + 0.25 * sin(TAU * f * 2.0 * t) * exp(-t * 18.0)
		buf[i] = (s / maxf(1.0, float(freqs.size()))) * env * amp
	return _samples_to_wav(buf)

func _make_arpeggio(freqs: Array, step: float, note_dur: float, amp: float) -> AudioStreamWAV:
	var total_dur := step * float(freqs.size() - 1) + note_dur
	var n := int(total_dur * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for idx in range(freqs.size()):
		var f: float = freqs[idx]
		var start_i := int(idx * step * SAMPLE_RATE)
		var len_i := int(note_dur * SAMPLE_RATE)
		for j in range(len_i):
			var k := start_i + j
			if k >= n:
				break
			var t := float(j) / SAMPLE_RATE
			var attack := clampf(t / 0.006, 0.0, 1.0)
			var env := attack * exp(-t * 7.5)
			var tone := sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t) * exp(-t * 16.0) + 0.1 * sin(TAU * f * 3.0 * t) * exp(-t * 24.0)
			buf[k] += tone * env * amp * 0.65
	for i in range(n):
		buf[i] = clampf(buf[i], -0.95, 0.95)
	return _samples_to_wav(buf)

func _make_boing(f0: float, f1: float, duration: float, amp: float) -> AudioStreamWAV:
	var n := int(duration * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var frac := t / duration
		var freq := lerpf(f0, f1, frac) + sin(t * 28.0) * 14.0 * (1.0 - frac)
		phase += TAU * freq / SAMPLE_RATE
		var env := clampf(t / 0.01, 0.0, 1.0) * exp(-t * 8.0)
		buf[i] = sin(phase) * env * amp
	return _samples_to_wav(buf)

func _make_pop(duration: float, amp: float) -> AudioStreamWAV:
	var n := int(duration * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var frac := t / duration
		var freq := lerpf(320.0, 1400.0, frac * frac)
		phase += TAU * freq / SAMPLE_RATE
		var env := clampf(t / 0.004, 0.0, 1.0) * (1.0 - frac) * exp(-t * 14.0)
		buf[i] = sin(phase) * env * amp
	return _samples_to_wav(buf)

func _make_train_whistle() -> AudioStreamWAV:
	var duration := 0.72
	var n := int(duration * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for i in range(n):
		var t := float(i) / SAMPLE_RATE
		var env := 0.0
		if t < 0.25:
			env = clampf(t / 0.02, 0.0, 1.0) * clampf((0.25 - t) / 0.04, 0.0, 1.0)
		elif t > 0.34 and t < 0.68:
			var u := t - 0.34
			env = clampf(u / 0.02, 0.0, 1.0) * clampf((0.34 - u) / 0.06, 0.0, 1.0)
		var chord := sin(TAU * 587.33 * t) + 0.7 * sin(TAU * 739.99 * t) + 0.5 * sin(TAU * 880.0 * t)
		buf[i] = chord * env * 0.22
	return _samples_to_wav(buf)

func _make_lullaby_loop() -> AudioStreamWAV:
	# Gentle C-major pentatonic marimba background pattern (8.0 seconds)
	var melody := [
		[0.0, 523.25], [0.5, 659.25], [1.0, 783.99], [1.5, 659.25],
		[2.0, 587.33], [2.5, 659.25], [3.0, 523.25], [3.5, 392.00],
		[4.0, 440.00], [4.5, 523.25], [5.0, 659.25], [5.5, 587.33],
		[6.0, 523.25], [6.5, 659.25], [7.0, 783.99], [7.5, 659.25],
	]
	var bass := [
		[0.0, 261.63], [2.0, 196.00], [4.0, 220.00], [6.0, 196.00]
	]
	var duration := 8.0
	var n := int(duration * SAMPLE_RATE)
	var buf := PackedFloat32Array()
	buf.resize(n)
	for note in melody:
		var start_i := int(float(note[0]) * SAMPLE_RATE)
		var f: float = note[1]
		var len_i := int(0.65 * SAMPLE_RATE)
		for j in range(len_i):
			var k := (start_i + j) % n
			var t := float(j) / SAMPLE_RATE
			var env := clampf(t / 0.012, 0.0, 1.0) * exp(-t * 5.2)
			buf[k] += (sin(TAU * f * t) + 0.2 * sin(TAU * f * 2.0 * t) * exp(-t * 12.0)) * env * 0.22
	for note in bass:
		var start_i := int(float(note[0]) * SAMPLE_RATE)
		var f: float = note[1]
		var len_i := int(1.6 * SAMPLE_RATE)
		for j in range(len_i):
			var k := (start_i + j) % n
			var t := float(j) / SAMPLE_RATE
			var env := clampf(t / 0.03, 0.0, 1.0) * exp(-t * 2.1)
			buf[k] += sin(TAU * f * t) * env * 0.16
	return _samples_to_wav(buf, true)
