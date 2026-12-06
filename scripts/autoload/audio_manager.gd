extends Node
## Audio prosedural: semua SFX disintesis jadi AudioStreamWAV saat game mulai.
## Tidak butuh file audio eksternal.

const RATE := 22050

## SFX dari paket Kenney RPG Audio (CC0). Procedural tetap dipakai untuk combat.
const FILE_SFX := {
	"ui": "res://assets/audio/ui_click.ogg",
	"pickup": "res://assets/audio/pickup.ogg",
	"menu_open": "res://assets/audio/menu_open.ogg",
	"menu_close": "res://assets/audio/menu_close.ogg",
	"slash": "res://assets/audio/slash.ogg",
	"hit_metal": "res://assets/audio/hit_metal.ogg",
	"step_0": "res://assets/audio/step_0.ogg",
	"step_1": "res://assets/audio/step_1.ogg",
	"step_2": "res://assets/audio/step_2.ogg",
	"step_3": "res://assets/audio/step_3.ogg",
}

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _cache := {}
var _music: AudioStreamPlayer
var _music_pitch := 1.0


func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_build_sfx()
	_load_file_sfx()

	_music = AudioStreamPlayer.new()
	_music.volume_db = -18.0
	add_child(_music)
	_music.stream = _make_music_loop()


## Putar musik latar. pitch 1.0 = desa/judul, lebih tinggi = suasana berburu.
func play_music(pitch := 1.0) -> void:
	if _music == null:
		return
	if _music.playing and is_equal_approx(_music_pitch, pitch):
		return
	_music_pitch = pitch
	_music.pitch_scale = pitch
	_music.play()


func _exit_tree() -> void:
	if _music:
		_music.stop()
		_music.stream = null
	for p in _players:
		p.stop()
		p.stream = null
	_cache.clear()


func _load_file_sfx() -> void:
	for key in FILE_SFX:
		var stream = load(FILE_SFX[key])
		if stream:
			_cache[key] = stream


func play(sfx_name: String, pitch := 1.0) -> void:
	if not _cache.has(sfx_name):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _cache[sfx_name]
	p.pitch_scale = pitch * randf_range(0.95, 1.06)
	p.play()


func _build_sfx() -> void:
	_cache["swing"] = _sweep(620.0, 190.0, 0.09, 0.16, "sine", 0.55)
	_cache["hit"] = _sweep(190.0, 55.0, 0.12, 0.34, "square", 0.35)
	_cache["hit_heavy"] = _sweep(140.0, 40.0, 0.18, 0.38, "square", 0.45)
	_cache["dodge"] = _sweep(300.0, 760.0, 0.15, 0.14, "sine", 0.25)
	_cache["hurt"] = _sweep(240.0, 80.0, 0.22, 0.30, "saw", 0.15)
	_cache["roar"] = _sweep(130.0, 65.0, 0.55, 0.30, "saw", 0.18)
	_cache["pickup"] = _seq([[660.0, 0.06], [880.0, 0.09]], "square", 0.16)
	_cache["ui"] = _seq([[520.0, 0.04]], "square", 0.12)
	_cache["death"] = _seq([[300.0, 0.14], [220.0, 0.14], [140.0, 0.30]], "square", 0.20)
	_cache["complete"] = _seq([[523.0, 0.09], [659.0, 0.09], [784.0, 0.09], [1046.0, 0.28]], "square", 0.20)
	_cache["fail"] = _seq([[300.0, 0.15], [240.0, 0.15], [180.0, 0.30]], "square", 0.18)
	_cache["heal"] = _seq([[440.0, 0.05], [660.0, 0.11]], "sine", 0.20)


## Nada tunggal dengan sweep frekuensi dan opsi noise.
func _sweep(f0: float, f1: float, dur: float, vol: float, wave: String, noise := 0.0) -> AudioStreamWAV:
	var count := int(RATE * dur)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in count:
		var t := float(i) / count
		var f := lerpf(f0, f1, t)
		phase += TAU * f / RATE
		var s := _wave_sample(wave, phase, rng)
		if noise > 0.0:
			s = lerpf(s, rng.randf_range(-1.0, 1.0), noise)
		var env := pow(1.0 - t, 1.6)
		data.encode_s16(i * 2, int(clampf(s * env * vol, -1.0, 1.0) * 32767.0))
	return _make_stream(data)


## Rangkaian nada sederhana (melodi pendek).
func _seq(notes: Array, wave := "square", vol := 0.25) -> AudioStreamWAV:
	var all := PackedByteArray()
	for n in notes:
		var freq: float = n[0]
		var dur: float = n[1]
		var count := int(RATE * dur)
		var data := PackedByteArray()
		data.resize(count * 2)
		for i in count:
			var t := float(i) / count
			var phase := TAU * freq * (float(i) / RATE)
			var s := _wave_sample(wave, phase, null)
			var env := minf(1.0, t * 24.0) * pow(1.0 - t, 1.2)
			data.encode_s16(i * 2, int(clampf(s * env * vol, -1.0, 1.0) * 32767.0))
		all.append_array(data)
	return _make_stream(all)


func _wave_sample(wave: String, phase: float, rng) -> float:
	match wave:
		"square":
			return 1.0 if sin(phase) >= 0.0 else -1.0
		"saw":
			return fmod(phase / TAU, 1.0) * 2.0 - 1.0
		"noise":
			return rng.randf_range(-1.0, 1.0) if rng else 0.0
		_:
			return sin(phase)


func _midi_to_freq(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)


## Loop ambient sederhana: pad akor + arpeggio pluck, 8 bar.
func _make_music_loop() -> AudioStreamWAV:
	var bpm := 92.0
	var beat := 60.0 / bpm
	var bars := 8
	var dur := beat * 4.0 * bars
	var count := int(RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var chords := [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]]
	for bar in bars:
		var chord: Array = chords[bar % 4]
		var start := int(bar * 4.0 * beat * RATE)
		var seg := int(4.0 * beat * RATE)
		for note in chord:
			var f := _midi_to_freq(note)
			for i in seg:
				var t := float(i) / RATE
				var env := minf(1.0, t / 0.7) * minf(1.0, float(seg - i) / (0.9 * RATE))
				var idx := start + i
				if idx < count:
					buf[idx] += sin(TAU * f * t) * env * 0.05
	var melody := [69, 72, 76, 72, 65, 69, 72, 69, 67, 72, 76, 79, 67, 71, 74, 71]
	for i in melody.size():
		var f := _midi_to_freq(melody[i])
		var start := int(i * 2.0 * beat * RATE)
		var seg := int(0.5 * RATE)
		for j in seg:
			var t := float(j) / RATE
			var env := pow(1.0 - float(j) / seg, 2.0)
			var idx := start + j
			if idx < count:
				buf[idx] += (sin(TAU * f * t) + 0.3 * sin(TAU * f * 2.0 * t)) * env * 0.035
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var stream := _make_stream(data)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	return stream


func _make_stream(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
