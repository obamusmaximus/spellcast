class_name SigilWindUp
extends Node
## `lego` on a sigil: the sigil winds up for `lego_wind_up_time` before it goes off. Starting cuts the player's
## momentum to `lego_momentum_share` and drops gravity to `lego_wind_up_gravity` (`BodyGravity.set_scale`) for as
## long as it winds up, under a rising charge sound. When it is done the gravity goes back (unless something else,
## aer, set its own meanwhile) and `released` hands the loadout the spell to cast. One wind-up at a time.
## Takes part in the rewind through the loadout (`rewind_capture`).

## The wind-up is done: cast `words`.
signal released(words: PackedStringArray)

var stats: RuneStats

var _body: Player
var _gravity: BodyGravity
var _words := PackedStringArray()
var _left: float = 0.0
## The gravity scale before the wind-up, put back after it.
var _gravity_before: float = 1.0
var _sound: AudioStreamPlayer
var _sound_length: float = 0.0


func setup(rune_stats: RuneStats, body: Player, gravity: BodyGravity) -> void:
	stats = rune_stats
	_body = body
	_gravity = gravity
	_sound = AudioStreamPlayer.new()
	_sound.volume_db = -8.0
	add_child(_sound)


func is_winding() -> bool:
	return not _words.is_empty()


## Share of the wind-up done, 0 when none.
func get_progress() -> float:
	if not is_winding():
		return 0.0
	return 1.0 - clampf(_left / maxf(stats.lego_wind_up_time, 0.001), 0.0, 1.0)


## Starts winding up the sigil spell `words`. Returns false (and does nothing) if one is already winding.
func start(words: PackedStringArray) -> bool:
	if is_winding():
		return false
	_words = words
	_left = stats.lego_wind_up_time
	_body.velocity *= stats.lego_momentum_share
	_body.stop_jump_rise()
	_body.keep_momentum()
	_hold_gravity(_gravity.get_scale())
	_play(0.0)
	return true


## Drops a wind-up without casting it (going down).
func cancel() -> void:
	if not is_winding():
		return
	_words = PackedStringArray()
	_let_gravity_go()
	_sound.stop()


func _physics_process(delta: float) -> void:
	if not is_winding():
		return
	_left -= delta
	if _left > 0.0:
		return
	var words: PackedStringArray = _words
	_words = PackedStringArray()
	_let_gravity_go()
	released.emit(words)


func rewind_capture() -> Dictionary:
	return {&"words": _words, &"left": _left, &"gravity_before": _gravity_before}


## Runs after aer's restore (which sets the gravity scale as captured, the wind-up's own while one was winding).
func rewind_restore(saved: Dictionary) -> void:
	_sound.stop()
	_words = saved.get(&"words", PackedStringArray())
	_left = saved.get(&"left", 0.0)
	if is_winding():
		_hold_gravity(saved.get(&"gravity_before", 1.0))
		_play(stats.lego_wind_up_time - _left)


func _hold_gravity(before: float) -> void:
	_gravity_before = before
	_gravity.set_scale(stats.lego_wind_up_gravity)


func _let_gravity_go() -> void:
	if is_equal_approx(_gravity.get_scale(), stats.lego_wind_up_gravity):
		_gravity.set_scale(_gravity_before)


## The charge: a tone rising over the whole wind-up, played from `from` seconds in.
func _play(from: float) -> void:
	var length: float = maxf(stats.lego_wind_up_time, 0.1)
	if _sound.stream == null or not is_equal_approx(_sound_length, length):
		_sound.stream = _charge_sound(length)
		_sound_length = length
	_sound.play(clampf(from, 0.0, length))


## A swelling tone that climbs and ends loud (the envelope rises instead of decaying).
static func _charge_sound(length: float) -> AudioStreamWAV:
	var count: int = int(length * Synth.MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / count
		phase += TAU * lerpf(110.0, 660.0, t * t) / Synth.MIX_RATE
		var envelope: float = lerpf(0.15, 0.8, t) * minf(1.0, (count - i) / (0.02 * Synth.MIX_RATE))
		var wobble: float = 1.0 + 0.3 * sin(TAU * lerpf(4.0, 14.0, t) * i / Synth.MIX_RATE)
		var sample: float = (sin(phase) * 0.7 + sin(phase * 2.0) * 0.3) * envelope * wobble * 0.6
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = Synth.MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream
