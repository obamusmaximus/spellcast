class_name ConjureTime
extends Node
## The conjuring slow: while the console is open, time runs at `conjure_time_scale` (`Engine.time_scale`), eased in
## and out over `conjure_time_ease` real seconds. A PvE crutch for conjuring's exposure, likely temporary.
## It writes the time scale only while it is easing or held slow, so it leaves it to the rewind (`RewindSequence`,
## which starts from whatever pace it finds) once `let_go` is called, and puts it back to 1 if it leaves the tree.
## The pace is the world's and is restored by the rewind, so it keeps no rewind state of its own.

var stats: RuneStats

var _slow: bool = false
## True while this node owns the time scale (slow, or easing back to 1).
var _owning: bool = false
var _scale: float = 1.0


func setup(rune_stats: RuneStats) -> void:
	stats = rune_stats


## Starts (true) or ends (false) the slow, eased.
func set_slow(slow: bool) -> void:
	_slow = slow
	if slow:
		_scale = Engine.time_scale
		_owning = true


## Stops touching the time scale where it is (the rewind takes it from here).
func let_go() -> void:
	_slow = false
	_owning = false
	_scale = 1.0


## Back to normal pace at once (the level ends).
func reset() -> void:
	if _owning:
		Engine.time_scale = 1.0
	let_go()


func _process(delta: float) -> void:
	if not _owning:
		return
	var real_delta: float = delta / maxf(Engine.time_scale, 0.001)
	var target: float = stats.conjure_time_scale if _slow else 1.0
	var rate: float = 1.0 / maxf(stats.conjure_time_ease, 0.001)
	_scale = move_toward(_scale, target, rate * real_delta)
	Engine.time_scale = _scale
	if not _slow and is_equal_approx(_scale, 1.0):
		_owning = false


func _exit_tree() -> void:
	reset()
