class_name BodyGravity
extends RefCounted
## The player's own gravity (PlayerStats "Gravity" group). Heavier than the project default so jumps are short and
## the player drops back into the streets quickly, heavier still while falling, and with its own share for a moment after a
## launch (so launches keep their reach). Enemies and thrown things keep the project gravity. Owned by Player.

var stats: PlayerStats

## Seconds of launch-flight gravity left (game time, so bullet time stretches it like the flight itself).
var _launch_left: float = 0.0
## A loadout's multiplier on the whole of it (a float after an updraft). 1 is off.
var _scale: float = 1.0


func _init(player_stats: PlayerStats) -> void:
	stats = player_stats


## A launch just fired: lighter gravity for `launch_gravity_time`, or for `at_least` seconds if longer
## (a launch at an enemy keeps it for its whole flight, which its aim assumes).
func start_launch(at_least: float = 0.0) -> void:
	_launch_left = maxf(stats.launch_gravity_time, at_least)


## Landing or a wall run ends the launch flight early.
func end_launch() -> void:
	_launch_left = 0.0


## Seconds of launch gravity left, for a rewind snapshot.
func get_launch_left() -> float:
	return _launch_left


## Puts the launch gravity back as a snapshot had it (a rewind).
func restore_launch(left: float) -> void:
	_launch_left = maxf(left, 0.0)


## Multiplies all of the player's gravity by `value` until set back to 1 (a loadout's float). The loadout restores it on a rewind.
func set_scale(value: float) -> void:
	_scale = maxf(value, 0.0)


func get_scale() -> float:
	return _scale


func tick(delta: float) -> void:
	_launch_left = maxf(_launch_left - delta, 0.0)


## Downward acceleration (m/s squared) in free flight with vertical speed `velocity_y`, `ahead` seconds from now.
func air(velocity_y: float, ahead: float = 0.0) -> float:
	if _launch_left - ahead > 0.0:
		return stats.gravity * stats.launch_gravity_scale * _scale
	if velocity_y < 0.0:
		return stats.gravity * stats.fall_gravity_scale * _scale
	return stats.gravity * _scale
