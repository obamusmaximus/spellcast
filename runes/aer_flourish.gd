class_name AerFlourish
extends Node
## `aer`, a flourish: an updraft, then free flight. For `aer_rise_time` it drives the player straight up at a steady
## speed, the horizontal momentum kept; then the momentum carries them on to a peak `aer_height` above where it was
## cast (the rise speed is worked out from the player's gravity so the coast ends there). From the peak, as the fall
## begins, gravity drops to `aer_float_gravity`.
## Cast from the console, it also earns `aer_flight_time` of free flight, which starts the moment the console
## closes (cutting the rise short if it is still going). Cast from a bound key, the flight starts as the rise ends.
## Flight: no gravity, WASD steers toward the walking speed (faster momentum is kept and turned, not cut, and with no
## keys it carries on), Space rises at the walking speed, and without it the vertical speed settles to a hover. On
## the ground without Space the body walks as usual while the time runs. When it runs out, the float takes over
## until the player lands on any ground or starts a wall run.
## Casting it again restarts it. The loadout calls `move`, `begin_frame`, `stop_flight_guidance` and `release`.

enum Phase { NONE, RISE, COAST, FLOAT, FLIGHT }

var stats: RuneStats

var _body: Player
var _gravity: BodyGravity
var _phase: Phase = Phase.NONE
var _rise_speed: float = 0.0
var _rise_left: float = 0.0
var _flight_left: float = 0.0
## A flight is owed: it starts on `release` (cast from the console) or as the rise ends.
var _flight_pending: bool = false
## The owed flight waits for the console to close.
var _await_release: bool = false


func setup(rune_stats: RuneStats, body: Player, gravity: BodyGravity) -> void:
	stats = rune_stats
	_body = body
	_gravity = gravity


## Casts the updraft. `from_console`: the flight waits for the console to close; otherwise it follows the rise.
func cast(from_console: bool) -> void:
	_gravity.set_scale(1.0)
	_gravity.end_launch()
	_rise_speed = _speed_for_peak()
	_rise_left = stats.aer_rise_time
	_phase = Phase.RISE
	_flight_pending = true
	_await_release = from_console
	_body.stop_jump_rise()


## The console closed: an owed flight starts now.
func release() -> void:
	_await_release = false
	if _flight_pending:
		_start_flight()


func get_phase() -> Phase:
	return _phase


## Share of the flight time left, 0 outside a flight.
func get_flight_fraction() -> float:
	if _phase != Phase.FLIGHT:
		return 0.0
	return clampf(_flight_left / maxf(stats.aer_flight_time, 0.001), 0.0, 1.0)


## Start of the frame: the peak starts the float; ground ends it.
func begin_frame() -> void:
	match _phase:
		Phase.COAST:
			if _body.velocity.y <= 0.0:
				_start_float()
		Phase.FLOAT:
			if _body.is_on_floor():
				_phase = Phase.NONE
				_gravity.set_scale(1.0)


## The rise and the flight take the frame. Returns false otherwise (and on the ground in flight without Space).
func move(delta: float, direction: Vector3) -> bool:
	match _phase:
		Phase.RISE:
			return _rise(delta)
		Phase.FLIGHT:
			return _fly(delta, direction)
	return false


## A landing or a wall run: the float is over. The flight runs on its own time.
func stop_flight_guidance() -> void:
	if _phase == Phase.COAST or _phase == Phase.FLOAT:
		_phase = Phase.NONE
		_gravity.set_scale(1.0)


## Ends everything, an owed flight included (going down).
func end() -> void:
	_phase = Phase.NONE
	_flight_pending = false
	_await_release = false
	_gravity.set_scale(1.0)


func rewind_capture() -> Dictionary:
	return {&"phase": _phase, &"rise_speed": _rise_speed, &"rise_left": _rise_left, &"flight_left": _flight_left,
		&"flight_pending": _flight_pending, &"await_release": _await_release, &"gravity_scale": _gravity.get_scale()}


func rewind_restore(saved: Dictionary) -> void:
	_phase = saved.get(&"phase", Phase.NONE)
	_rise_speed = saved.get(&"rise_speed", 0.0)
	_rise_left = saved.get(&"rise_left", 0.0)
	_flight_left = saved.get(&"flight_left", 0.0)
	_flight_pending = saved.get(&"flight_pending", false)
	# The console is closed after a rewind, so nothing waits for it.
	_await_release = false
	_gravity.set_scale(saved.get(&"gravity_scale", 1.0))


func _rise(delta: float) -> bool:
	_body.velocity.y = _rise_speed
	_body.mark_force(&"aer")
	_body.move_and_slide()
	_body.mark_force(&"collision")
	_rise_left -= delta
	if _rise_left <= 0.0 or _body.is_on_ceiling():
		if _flight_pending and not _await_release:
			_start_flight()
		else:
			_phase = Phase.COAST
			_body.keep_momentum()
	_body.set_walking(false)
	return true


func _fly(delta: float, direction: Vector3) -> bool:
	_flight_left -= delta
	if _flight_left <= 0.0:
		_start_float()
		return false
	var rising: bool = _body.is_jump_held()
	if _body.is_on_floor() and not rising:
		return false
	var walk: float = _body.stats.move_speed
	var velocity: Vector3 = _body.velocity
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	if not direction.is_zero_approx():
		flat = flat.move_toward(direction * maxf(walk, flat.length()), stats.aer_flight_acceleration * delta)
	var up: float = velocity.y
	if rising:
		up = move_toward(up, walk, stats.aer_flight_acceleration * delta)
	else:
		up = move_toward(up, 0.0, stats.aer_flight_hover_brake * delta)
	_body.velocity = Vector3(flat.x, up, flat.z)
	_body.mark_force(&"aer_flight")
	_body.move_and_slide()
	_body.mark_force(&"collision")
	_body.set_walking(false)
	return true


func _start_flight() -> void:
	_flight_pending = false
	_await_release = false
	_flight_left = stats.aer_flight_time
	_phase = Phase.FLIGHT
	_gravity.set_scale(1.0)
	_body.keep_momentum()


func _start_float() -> void:
	_phase = Phase.FLOAT
	_gravity.set_scale(stats.aer_float_gravity)
	_body.keep_momentum()


## The steady rise speed v for which climbing at v for T seconds, then coasting up under rising gravity g, peaks at
## height H: v*T + v^2/(2g) = H, so v = g * (sqrt(T^2 + 2H/g) - T).
func _speed_for_peak() -> float:
	var height: float = stats.aer_height
	var time: float = maxf(stats.aer_rise_time, 0.01)
	var g: float = _gravity.air(1.0)
	if g <= 0.001:
		return height / time
	return g * (sqrt(time * time + 2.0 * height / g) - time)
